import os
import re
import subprocess
import sys
from subprocess import TimeoutExpired


class MipsSimulator:
    IM_BASE_ADDR = 0x00003000
    IM_SIZE_WORDS = 4096
    DM_BASE_ADDR = 0x00000000
    DM_SIZE_WORDS = 3072

    def __init__(self):
        self.pc = self.IM_BASE_ADDR
        self.regs = [0] * 32
        self.mem = {}
        self.im_top = self.IM_BASE_ADDR + self.IM_SIZE_WORDS * 4
        self.dm_top = self.DM_BASE_ADDR + self.DM_SIZE_WORDS * 4
        self.log_output = []

    def _write_reg(self, index, value):
        if index != 0: self.regs[index] = value & 0xFFFFFFFF
    def _read_reg(self, index): return self.regs[index]
    def _write_mem_word(self, address, value):
        if not (self.DM_BASE_ADDR <= address < self.dm_top and address % 4 == 0): return
        self.mem[address] = value & 0xFFFFFFFF
    def _read_mem_word(self, address):
        if not (self.DM_BASE_ADDR <= address < self.dm_top and address % 4 == 0): return 0
        return self.mem.get(address, 0)
    def _sign_extend(self, value, bits=16):
        sign_bit = 1 << (bits - 1)
        return (value & (sign_bit - 1)) - (value & sign_bit)

    def run(self, instructions, output_log_path):
        im_words = instructions[:self.IM_SIZE_WORDS]
        im_words += ['00000000'] * (self.IM_SIZE_WORDS - len(im_words))
        inst_dict = {self.IM_BASE_ADDR + i * 4: inst for i, inst in enumerate(im_words)}
        
        cycle_count = 0
        max_cycles = 50000

        while self.IM_BASE_ADDR <= self.pc < self.im_top and cycle_count < max_cycles:
            cycle_count += 1
            current_pc = self.pc
            instr_hex = inst_dict.get(current_pc)
            
            if instr_hex is None: break
            try:
                instr = int(instr_hex, 16)
            except ValueError:
                self.pc += 4
                continue
            
            if instr == 0x00000000: # NOP
                self.pc += 4
                continue

            opcode = (instr >> 26) & 0x3F
            rs = (instr >> 21) & 0x1F
            rt = (instr >> 16) & 0x1F
            rd = (instr >> 11) & 0x1F
            imm = instr & 0xFFFF
            funct = instr & 0x3F
            jump_target = instr & 0x03FFFFFF

            next_pc = current_pc + 4
            log_line_parts = []

            if opcode == 0x00: # R-Type
                if funct in [0x20, 0x21]: # add, addu
                    val = self._read_reg(rs) + self._read_reg(rt)
                    self._write_reg(rd, val)
                elif funct in [0x22, 0x23]: # sub, subu
                    val = self._read_reg(rs) - self._read_reg(rt)
                    self._write_reg(rd, val)
                elif funct == 0x08: # jr
                    next_pc = self._read_reg(rs)
                
                if rd != 0 and funct in [0x20, 0x21, 0x22, 0x23]:
                    log_line_parts.append(f"${rd:2d} <= {self._read_reg(rd):08x}")
            
            elif opcode in [0x0d, 0x0f, 0x23]: # I-Type (ori, lui, lw)
                if opcode == 0x0d: # ori
                    val = self._read_reg(rs) | imm
                    self._write_reg(rt, val)
                elif opcode == 0x0f: # lui
                    val = imm << 16
                    self._write_reg(rt, val)
                elif opcode == 0x23: # lw
                    addr = self._read_reg(rs) + self._sign_extend(imm)
                    data = self._read_mem_word(addr)
                    self._write_reg(rt, data)
                
                if rt != 0:
                    log_line_parts.append(f"${rt:2d} <= {self._read_reg(rt):08x}")

            elif opcode == 0x2b: # sw
                addr = self._read_reg(rs) + self._sign_extend(imm)
                data = self._read_reg(rt)
                self._write_mem_word(addr, data)
                log_line_parts.append(f"#{addr:08x} <= {data:08x}")

            elif opcode == 0x04: # beq
                if self._read_reg(rs) == self._read_reg(rt):
                    next_pc = next_pc + (self._sign_extend(imm) << 2)
            
            elif opcode == 0x02: # j
                high_bits = next_pc & 0xF0000000
                low_addr = jump_target << 2
                next_pc = high_bits | low_addr
            
            elif opcode == 0x03: # jal
                self._write_reg(31, next_pc) 
                log_line_parts.append(f"$31 <= {self._read_reg(31):08x}")
                high_bits = next_pc & 0xF0000000
                low_addr = jump_target << 2
                next_pc = high_bits | low_addr

            self.pc = next_pc
            if log_line_parts: 
                self.log_output.append(f"@{current_pc:08x}:\t" + "\t".join(log_line_parts))
            
        with open(output_log_path, 'w', encoding='utf-8') as f:
            f.write("\n".join(self.log_output) + "\n")
        print(f"Python模拟器完成, 共模拟 {cycle_count} 个周期, 标准日志已生成到: {output_log_path}")

def process_logisim_output(log_file_in, log_file_out):
    try:
        lines_processed = 0
        with open(log_file_in, 'r', encoding='utf-8', errors='ignore') as log, open(log_file_out, 'w', encoding='utf-8') as dest:
            for line in log:
                try:
                    binary_string = re.sub(r'\s+', '', line.strip())
                    if len(binary_string) < 167: continue
                    pc_bin = binary_string[32:64]
                    reg_write_bin = binary_string[64:65]
                    reg_addr_bin = binary_string[65:70]
                    reg_data_bin = binary_string[70:102]
                    mem_write_bin = binary_string[102:103]
                    mem_addr_bin = binary_string[103:135]
                    mem_data_bin = binary_string[135:167]
                    
                    pc_val = int(pc_bin, 2)
                    log_line_parts = []
                    
                    if reg_write_bin == '1':
                        reg_addr_val = int(reg_addr_bin, 2)
                        if reg_addr_val != 0:
                            log_line_parts.append(f"${reg_addr_val:2d} <= {int(reg_data_bin, 2):08x}")
                    
                    if mem_write_bin == '1':
                        log_line_parts.append(f"#{int(mem_addr_bin, 2):08x} <= {int(mem_data_bin, 2):08x}")

                    if log_line_parts:
                        dest.write(f"@{pc_val:08x}:\t" + "\t".join(log_line_parts) + "\n")
                        lines_processed += 1
                except (ValueError, IndexError): continue
        
        print(f"Logisim输出处理完成, 共处理 {lines_processed} 条有效日志行, 结果保存到: src_info.txt")
        if lines_processed == 0: print("警告: Logisim的输出日志中没有解析到任何有效数据。")
    except Exception as e: print(f"处理Logisim输出时出错: {e}", file=sys.stderr)

def compare_files(file1, file2):
    print("\n--- 对比结果 ---")
    try:
        with open(file1, 'r', encoding='utf-8') as f1, open(file2, 'r', encoding='utf-8') as f2:
            content1, content2 = f1.readlines(), f2.readlines()
        if not content1 and content2: 
            print(f"错误: 您的电路没有产生任何可解析的日志输出 ('{os.path.basename(file1)}' 为空)，但标准答案不为空。"); 
            return False
        if content1 == content2: 
            print("通过! 您的电路输出与标准答案完全一致。"); 
            return True
        else:
            print("不一致! 请检查下面的差异。"); 
            import difflib
            diff = difflib.unified_diff(content1, content2, fromfile=f"{os.path.basename(file1)} (您的电路)", tofile=f"{os.path.basename(file2)} (标准答案)", lineterm='')
            print('\n'.join(diff)); 
            return False
    except FileNotFoundError as e: 
        print(f"错误: 找不到对比文件 '{e.filename}'。", file=sys.stderr); 
        return False

if __name__ == '__main__':
    MACHINE_CODE_FILE = "testHexCode.txt" 
    LOGISIM_JAR_PATH = ".\\logisim.jar"
    SRC_CIRC_PATH = ".\\src.circ"
    LOGISIM_TIMEOUT = 5

    for path in [MACHINE_CODE_FILE, LOGISIM_JAR_PATH, SRC_CIRC_PATH]:
        if not os.path.exists(path):
            print(f"致命错误: 文件不存在 '{path}'", file=sys.stderr)
            sys.exit(1)

    print(f"\n准备测试: {MACHINE_CODE_FILE}")

    try:
        hex_instructions = []
        with open(MACHINE_CODE_FILE, "r", encoding='utf-8') as f:
            for line in f:
                stripped_line = line.strip()
                if not stripped_line or stripped_line.startswith('#') or "v2.0 raw" in stripped_line:
                    continue
                hex_instructions.extend(stripped_line.split())
        print(f"已从 '{MACHINE_CODE_FILE}' 读取 {len(hex_instructions)} 条指令。")
    except Exception as e:
        print(f"读取测试文件 '{MACHINE_CODE_FILE}' 时出错: {e}", file=sys.stderr)
        sys.exit(1)

    try:
        simulator = MipsSimulator()
        simulator.run(hex_instructions, "std_info.txt")
    except Exception as e:
        print(f"Python模拟器运行时出错: {e}", file=sys.stderr)
        sys.exit(1)

    try:
        formatted_hex_code = ' '.join(hex_instructions)
        with open(SRC_CIRC_PATH, "r", encoding='utf-8', errors='ignore') as f: src_content = f.read()
        
        rom_pattern = re.compile(r'(<comp lib="4".*?name="ROM".*?>.*?<a name="addrWidth" val="12"/>.*?<a name="dataWidth" val="32"/>.*?<a name="contents">)(.*?)(</a>.*?</comp>)', re.DOTALL)
        if not rom_pattern.search(src_content):
            print(f"致命错误: 在 '{SRC_CIRC_PATH}' 中找不到目标12x32 ROM组件。", file=sys.stderr)
            sys.exit(1)

        new_rom_content = f'addr/data: 12 32\n{formatted_hex_code}'
        src_replaced = rom_pattern.sub(r'\1' + new_rom_content + r'\3', src_content, count=1)

        with open("src_test.circ", "w", encoding='utf-8') as f: f.write(src_replaced)
        print("机器码已注入到 'src_test.circ'")
        
        logisim_command = ["java", "-jar", LOGISIM_JAR_PATH, ".\\src_test.circ", "-tty", "table"]
        print(f"正在运行Logisim仿真... (超时: {LOGISIM_TIMEOUT}秒)")

        try:
            result = subprocess.run(logisim_command, capture_output=True, text=True, encoding='utf-8', errors='ignore', timeout=LOGISIM_TIMEOUT)
        except TimeoutExpired as e:
            print(f"Logisim仿真超时! (超过{LOGISIM_TIMEOUT}秒)")
            print("可能是CPU设计中存在无限循环。")
            with open("src_running_res.txt", "w", encoding='utf-8') as out_f: out_f.write(e.stdout or "")
            if e.stdout: print("已将超时前的部分输出保存到 src_running_res.txt。")
            process_logisim_output("src_running_res.txt", "src_info.txt")
            compare_files("src_info.txt", "std_info.txt")
            sys.exit(1)

        print("Logisim仿真完成。")
        if result.stderr: print(f"Logisim报告错误:\n{result.stderr}")
        
        with open("src_running_res.txt", "w", encoding='utf-8') as out_f: out_f.write(result.stdout)
        if not result.stdout.strip():
             print("警告: Logisim仿真成功结束，但没有产生任何日志输出。")
        else:
            print(f"Logisim原始输出已保存到: src_running_res.txt")

        process_logisim_output("src_running_res.txt", "src_info.txt")
    except Exception as e:
        print(f"运行Logisim时出错: {e}", file=sys.stderr)
        sys.exit(1)
        
    compare_files("src_info.txt", "std_info.txt")