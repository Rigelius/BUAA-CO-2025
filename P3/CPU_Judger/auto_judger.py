import os
import re
import subprocess
import sys
import time
import random
from subprocess import TimeoutExpired


def generate_mips_code():
    IM_SIZE_INSTR = 4096
    DM_SIZE_WORDS = 3072
    BASE_ADDR_REGS_COUNT = 8
    SAFE_EXIT_ZONE_SIZE = 4

    instructions = {}
    labels = {i: [] for i in range(1, IM_SIZE_INSTR + 2)}

    def r(a, b):
        return random.randint(a, b)

    def get_reg(exclude_regs=None):
        if exclude_regs is None:
            exclude_regs = set()
        reg = r(0, 31)
        while reg in {0, 1} or reg in exclude_regs:
            reg = r(0, 31)
        return reg

    # 初始化基址寄存器
    reg_pool = list(range(2, 28))
    random.shuffle(reg_pool)
    base_regs = {reg_pool[i]: 0 for i in range(BASE_ADDR_REGS_COUNT)}
    current_instr_idx = 1
    for reg_idx in base_regs.keys():
        val = r(0, DM_SIZE_WORDS // 4) * 16
        base_regs[reg_idx] = val
        instructions[current_instr_idx] = f"ori ${reg_idx}, $0, {val}"
        current_instr_idx += 1

    # 初始化 $ra
    safe_exit_addr = 0x3000 + (IM_SIZE_INSTR - SAFE_EXIT_ZONE_SIZE) * 4
    instructions[current_instr_idx] = f"ori $31, $0, {safe_exit_addr}"
    current_instr_idx += 1

    # 生成随机指令
    rand_start_idx = current_instr_idx
    rand_end_idx = IM_SIZE_INSTR - SAFE_EXIT_ZONE_SIZE
    op_pool = ['add', 'sub', 'lui', 'ori', 'lw', 'sw', 'beq', 'nop']
    branch_counter = 1

    for i in range(rand_start_idx, rand_end_idx + 1):
        op = random.choice(op_pool)
        if op == 'add' or op == 'sub':
            rd, rs, rt = get_reg(base_regs.keys()), r(0, 31), r(0, 31)
            instructions[i] = f"{op} ${rd}, ${rs}, ${rt}"
        elif op == 'lui':
            rt, imm = get_reg(base_regs.keys()), r(0, 65535)
            instructions[i] = f"{op} ${rt}, {imm}"
        elif op == 'ori':
            rt, rs, imm = get_reg(base_regs.keys()), r(0, 31), r(0, 65535)
            instructions[i] = f"{op} ${rt}, ${rs}, {imm}"
        elif op == 'lw' or op == 'sw':
            base_reg = random.choice(list(base_regs.keys()))
            offset = r(0, DM_SIZE_WORDS - 1) * 4 - base_regs[base_reg]
            if -32768 <= offset <= 32767:
                rt = get_reg(base_regs.keys()) if op == 'lw' else r(0, 31)
                instructions[i] = f"{op} ${rt}, {offset}(${base_reg})"
            else:
                instructions[i] = "nop"
        elif op == 'beq':
            if i < rand_end_idx:
                rs, rt = r(0, 31), r(0, 31)
                target_idx = r(i + 1, rand_end_idx)
                label = f"branch{branch_counter}"
                labels[target_idx].append(label + ":")
                branch_counter += 1
                instructions[i] = f"{op} ${rs}, ${rt}, {label}"
            else:
                instructions[i] = "nop"
        else:
            instructions[i] = "nop"

    for i in range(rand_end_idx + 1, IM_SIZE_INSTR + 1):
        instructions[i] = "nop"

    with open("mips_code.txt", "w") as f:
        for i in range(1, IM_SIZE_INSTR + 1):
            if labels[i]:
                f.write("\n".join(labels[i]) + "\n")
            f.write(instructions.get(i, "nop") + "\n")

class MipsSimulator:
    IM_BASE_ADDR = 0x00003000
    IM_SIZE_WORDS = 4096
    DM_BASE_ADDR = 0x00000000
    DM_SIZE_WORDS = 3072

    def __init__(self):
        self.pc = self.IM_BASE_ADDR; self.regs = [0] * 32; self.mem = {}
        self.im_top = self.IM_BASE_ADDR + self.IM_SIZE_WORDS * 4
        self.dm_top = self.DM_BASE_ADDR + self.DM_SIZE_WORDS * 4; self.log_output = []

    def _write_reg(self, i, v):
        if i != 0: self.regs[i] = v & 0xFFFFFFFF
    def _read_reg(self, i): return self.regs[i]
    def _write_mem_word(self, a, v):
        if self.DM_BASE_ADDR <= a < self.dm_top and a % 4 == 0: self.mem[a] = v & 0xFFFFFFFF
    def _read_mem_word(self, a):
        if not (self.DM_BASE_ADDR <= a < self.dm_top and a % 4 == 0): return 0
        return self.mem.get(a, 0)
    def _sign_extend(self, v, b=16):
        s = 1 << (b - 1); return (v & (s - 1)) - (v & s)

    def run(self, instructions, output_log_path):
        im = instructions[:self.IM_SIZE_WORDS] + ['00000000'] * (self.IM_SIZE_WORDS - len(instructions))
        inst_dict = {self.IM_BASE_ADDR + i * 4: inst for i, inst in enumerate(im)}
        cycles = 0; max_cycles = 500000
        while self.IM_BASE_ADDR <= self.pc < self.im_top and cycles < max_cycles:
            cycles += 1; current_pc = self.pc; instr_hex = inst_dict.get(current_pc)
            if instr_hex is None: break
            try: instr = int(instr_hex, 16)
            except ValueError: break
            if instr == 0: self.pc += 4; continue

            op = (instr >> 26)&0x3F; rs = (instr >> 21)&0x1F; rt = (instr >> 16)&0x1F
            rd = (instr >> 11)&0x1F; imm = instr&0xFFFF; funct = instr&0x3F
            next_pc = current_pc + 4; logs = []
            if op == 0x00:
                if funct in (0x20, 0x21): self._write_reg(rd, self._read_reg(rs) + self._read_reg(rt))
                elif funct in (0x22, 0x23): self._write_reg(rd, self._read_reg(rs) - self._read_reg(rt))
                if rd != 0 and funct in (0x20,0x21,0x22,0x23): logs.append(f"${rd:2d} <= {self._read_reg(rd):08x}")
            elif op in (0x0d, 0x0f, 0x23):
                if op == 0x0d: self._write_reg(rt, self._read_reg(rs) | imm)
                elif op == 0x0f: self._write_reg(rt, imm << 16)
                elif op == 0x23: self._write_reg(rt, self._read_mem_word(self._read_reg(rs) + self._sign_extend(imm)))
                if rt != 0: logs.append(f"${rt:2d} <= {self._read_reg(rt):08x}")
            elif op == 0x2b:
                addr = self._read_reg(rs) + self._sign_extend(imm); data = self._read_reg(rt)
                self._write_mem_word(addr, data); logs.append(f"#{addr:08x} <= {data:08x}")
            elif op == 0x04:
                if self._read_reg(rs) == self._read_reg(rt): next_pc += (self._sign_extend(imm) << 2)
            
            self.pc = next_pc
            if logs: self.log_output.append(f"@{current_pc:08x}:\t" + "\t".join(logs))
        with open(output_log_path, 'w') as f: f.write("\n".join(self.log_output) + "\n")
        print(f"Python模拟器完成, 共 {cycles} 周期, 日志: {output_log_path}")
        if cycles >= max_cycles:
            print(f"警告: 达到最大周期数 {max_cycles}，可能死循环")


def process_logisim_output(log_file_in, log_file_out):
    try:
        lines_processed = 0
        with open(log_file_in, 'r', encoding='utf-8', errors='ignore') as log, open(log_file_out, 'w', encoding='utf-8') as dest:
            for line in log:
                try:
                    binary_string = re.sub(r'\s+', '', line.strip())
                    if len(binary_string) < 167: continue
                    pc_bin = binary_string[32:64]; reg_write_bin = binary_string[64:65]; reg_addr_bin = binary_string[65:70]; reg_data_bin = binary_string[70:102]
                    mem_write_bin = binary_string[102:103]; mem_addr_bin = binary_string[103:135]; mem_data_bin = binary_string[135:167]
                    pc_val = int(pc_bin, 2); log_line_parts = []
                    if reg_write_bin == '1':
                        reg_addr_val = int(reg_addr_bin, 2)
                        if reg_addr_val != 0: log_line_parts.append(f"${reg_addr_val:2d} <= {int(reg_data_bin, 2):08x}")
                    if mem_write_bin == '1': log_line_parts.append(f"#{int(mem_addr_bin, 2):08x} <= {int(mem_data_bin, 2):08x}")
                    if log_line_parts: dest.write(f"@{pc_val:08x}:\t" + "\t".join(log_line_parts) + "\n"); lines_processed += 1
                except (ValueError, IndexError): continue
        print(f"Logisim输出处理完成, {lines_processed} 条有效日志")
        if lines_processed == 0: print("警告: 未解析到有效数据")
    except Exception as e: print(f"处理Logisim输出出错: {e}", file=sys.stderr)

def compare_files(file1, file2):
    print("\n" + "="*20 + " 对比结果 " + "="*20)
    try:
        with open(file1, 'r', encoding='utf-8') as f1, open(file2, 'r', encoding='utf-8') as f2: content1, content2 = f1.readlines(), f2.readlines()
        if not content1 and content2: print(f"错误: '{os.path.basename(file1)}' 为空"); return False
        if content1 == content2: print("通过！输出与标准答案一致"); return True
        else:
            print("不一致！差异如下："); import difflib
            diff = difflib.unified_diff(content1, content2, fromfile=os.path.basename(file1), tofile=os.path.basename(file2), lineterm=''); print('\n'.join(diff)); return False
    except FileNotFoundError as e: print(f"错误：找不到文件 '{e.filename}'", file=sys.stderr); return False

if __name__ == '__main__':
    TEST_ROUNDS = 10
    LOGISIM_TIMEOUT = 5
    MARS_JAR_PATH = ".\\mars.jar"
    LOGISIM_JAR_PATH = ".\\logisim.jar"
    SRC_CIRC_PATH = ".\\src.circ"
    
    for path in [MARS_JAR_PATH, LOGISIM_JAR_PATH, SRC_CIRC_PATH]:
        if not os.path.exists(path): print(f"文件不存在: '{path}'", file=sys.stderr); sys.exit(1)

    passed_rounds = 0
    for i in range(TEST_ROUNDS):
        print(f"\n{'='*30} ROUND {i + 1}/{TEST_ROUNDS} {'='*30}")
        try:
            generate_mips_code()
            
            mars_command = ["java", "-jar", MARS_JAR_PATH, "dump", ".text", "HexText", "mips_hex_code.txt", "0x3000", "mips_code.txt"]
            result = subprocess.run(mars_command, capture_output=True, text=True)
            if result.returncode != 0:
                print("MARS汇编失败:", result.stderr); raise Exception("MARS汇编失败")
            print("已生成并汇编随机MIPS代码")

            with open("mips_hex_code.txt", "r", encoding='utf-8') as f:
                all_lines = [line.strip() for line in f if line.strip()]
                hex_instructions = [line for line in all_lines if line != 'v2.0 raw']
            simulator = MipsSimulator(); simulator.run(hex_instructions, "std_info.txt")

            formatted_hex_code = ' '.join(hex_instructions)
            with open(SRC_CIRC_PATH, "r", encoding='utf-8', errors='ignore') as f: src_content = f.read()
            rom_pattern = re.compile(r'(<comp lib="4".*?name="ROM".*?>.*?<a name="addrWidth" val="12"/>.*?<a name="dataWidth" val="32"/>.*?<a name="contents">)(.*?)(</a>.*?</comp>)', re.DOTALL)
            if not rom_pattern.search(src_content): raise Exception(f"在 '{SRC_CIRC_PATH}' 中找不到目标12x32 ROM组件。")

            new_rom_content = f'addr/data: 12 32\n{formatted_hex_code}'
            src_replaced = rom_pattern.sub(r'\1' + new_rom_content + r'\3', src_content, count=1)
            with open("src_test.circ", "w", encoding='utf-8') as f: f.write(src_replaced)
            time.sleep(0.5)
            logisim_command = ["java", "-jar", LOGISIM_JAR_PATH, ".\\src_test.circ", "-tty", "table"]
            print(f"运行Logisim仿真 (超时: {LOGISIM_TIMEOUT}s)...")
            result_stdout = ""
            try:
                result = subprocess.run(logisim_command, capture_output=True, text=True, encoding='utf-8', errors='ignore', timeout=LOGISIM_TIMEOUT)
                result_stdout = result.stdout
                if result.stderr: print("Logisim stderr:\n" + result.stderr)
                print("Logisim仿真完成")
            except TimeoutExpired as e:
                print(f"Logisim 运行达到 {LOGISIM_TIMEOUT} 秒超时上限，继续进行结果比对..."); result_stdout = e.stdout or ""

            with open("src_running_res.txt", "w", encoding='utf-8') as out_f: out_f.write(result_stdout)
            process_logisim_output("src_running_res.txt", "src_info.txt")

            if compare_files("src_info.txt", "std_info.txt"):
                passed_rounds += 1
            else:
                print(f"Round {i + 1} FAILED"); break

        except Exception as e:
            print(f"Round {i + 1} 出错: {e}", file=sys.stderr); break
    print("\n" + "="*30 + " FINAL SUMMARY " + "="*30)
    if passed_rounds == TEST_ROUNDS:
        print(f"全部 {TEST_ROUNDS} 轮测试通过！")
    else:
        print(f"在第 {passed_rounds + 1} 轮失败，共通过 {passed_rounds} 轮")