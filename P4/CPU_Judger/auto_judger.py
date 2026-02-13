import os
import subprocess
import sys
import shutil
import random
import time 

# 配置
NUM_TEST_RUNS = 10
MIPS_ASSEMBLY_FILE = "code.asm"
VERILOG_INPUT_FILE = "code.txt"
MARS_JAR_FILE = "Mars_CO.jar"
VERILOG_SRC_DIR = "cpu"

SIM_EXECUTABLE = "mips_sim"
MY_CPU_OUT = "my_cpu_output.txt"
MARS_OUT = "mars_output.txt"

if os.name == 'nt':
    SIM_EXECUTABLE += ".exe"

class bcolors:
    OKGREEN = '\033[92m'
    FAIL = '\033[91m'
    WARNING = '\033[93m'
    ENDC = '\033[0m'
    BOLD = '\033[1m'

if os.name == 'nt':
    os.system('color')

def print_header(message):
    print(f"\n{bcolors.WARNING}--- {message} ---{bcolors.ENDC}")

def print_success(message):
    print(f"{bcolors.OKGREEN}{message}{bcolors.ENDC}")

def print_fail(message):
    print(f"{bcolors.FAIL}{message}{bcolors.ENDC}")

class MipsGenerator:
    def __init__(self, im_size=1000, dm_size=3072, safe_zone=10):
        self.IM_SIZE_INSTR = im_size
        self.DM_SIZE_WORDS = dm_size
        self.SAFE_EXIT_ZONE_SIZE = safe_zone
        self.BASE_ADDR_REGS_COUNT = 8 

        self.instructions = {}
        self.labels = {i: [] for i in range(1, self.IM_SIZE_INSTR + 2)}
        self.base_regs = {}
        self.label_counter = 1

        self.reg_pool_general = list(range(2, 26)) 
        self.reg_pool_s = list(range(16, 24))
        self.reg_pool_t_base = list(range(8, 16))

    def r(self, a, b):
        return random.randint(a, b)

    def get_label(self):
        label = f"label_{self.label_counter}"
        self.label_counter += 1
        return label

    def get_reg(self, pool=None, exclude=None):
        if pool is None:
            pool = self.reg_pool_general
        if exclude is None:
            exclude = set()
        
        available_pool = [r for r in pool if r not in exclude]
        if not available_pool:
            available_pool = [r for r in self.reg_pool_general if r not in exclude]
            if not available_pool:
                return 24 
                
        reg = random.choice(available_pool)
        return reg

    def _generate_arith_block(self, start_idx, num_instr, exclude_regs=None):
        if exclude_regs is None:
            exclude_regs = set()
        
        safe_exclude_regs = exclude_regs.copy()
        safe_exclude_regs.update(self.base_regs.keys())
        safe_exclude_regs.add(31)

        idx = start_idx
        op_pool = ['add', 'sub', 'ori', 'lui']
        for _ in range(num_instr):
            if idx >= self.rand_end_idx: break
            op = random.choice(op_pool)
            
            rs = self.get_reg()
            rt = self.get_reg()
            
            if op == 'add' or op == 'sub':
                rd = self.get_reg(exclude=safe_exclude_regs) 
                self.instructions[idx] = f"{op} ${rd}, ${rs}, ${rt}"
            elif op == 'lui':
                rt_dest = self.get_reg(exclude=safe_exclude_regs) 
                imm = self.r(0, 65535)
                self.instructions[idx] = f"{op} ${rt_dest}, {imm}"
            elif op == 'ori':
                rt_dest = self.get_reg(exclude=safe_exclude_regs) 
                imm = self.r(0, 65535)
                self.instructions[idx] = f"{op} ${rt_dest}, ${rs}, {imm}"
            idx += 1
        return idx

    def _generate_mem_block(self, start_idx, num_instr, exclude_regs=None):
        if exclude_regs is None:
            exclude_regs = set()
        
        exclude_lw_regs = exclude_regs.copy()
        exclude_lw_regs.update(self.base_regs.keys())
        exclude_lw_regs.add(31)

        idx = start_idx
        op_pool = ['lw', 'sw']
        for _ in range(num_instr):
            if idx >= self.rand_end_idx: break
            op = random.choice(op_pool)
            base_reg = random.choice(list(self.base_regs.keys()))
            base_addr = self.base_regs[base_reg]
            
            rand_offset = self.r(-10, 10) * 4 
            target_addr = base_addr + rand_offset

            if not (0 <= target_addr < (self.DM_SIZE_WORDS * 4)):
                 rand_offset = 0 

            if not (-32768 <= rand_offset <= 32767):
                rand_offset = 0
                
            offset = rand_offset
            
            if op == 'lw':
                rt_dest = self.get_reg(exclude=exclude_lw_regs)
                self.instructions[idx] = f"{op} ${rt_dest}, {offset}(${base_reg})"
            else:
                rt_src = self.get_reg()
                self.instructions[idx] = f"{op} ${rt_src}, {offset}(${base_reg})"
            idx += 1
        return idx
        
    def _generate_beq_loop_block(self, start_idx):
        if start_idx + 10 > self.rand_end_idx:
             return self._generate_arith_block(start_idx, 1)

        idx = start_idx
        loop_label = self.get_label()
        end_label = self.get_label()

        loop_var_r = self.get_reg(pool=self.reg_pool_s) 
        loop_end_r = self.get_reg(pool=self.reg_pool_s, exclude={loop_var_r})
        temp_r = self.get_reg(pool=self.reg_pool_s, exclude={loop_var_r, loop_end_r}) 

        protected_regs = {loop_var_r, loop_end_r, temp_r}
        start_val = self.r(0, 2)
        end_val = self.r(start_val + 1, start_val + 3)

        self.instructions[idx] = f"ori ${loop_var_r}, $0, {start_val}"
        idx += 1
        self.instructions[idx] = f"ori ${loop_end_r}, $0, {end_val}"
        idx += 1
        self.instructions[idx] = f"ori ${temp_r}, $0, 1"
        idx += 1

        self.labels[idx].append(loop_label + ":")
        self.instructions[idx] = f"beq ${loop_var_r}, ${loop_end_r}, {end_label}"
        idx += 1

        idx = self._generate_arith_block(idx, 3, exclude_regs=protected_regs) 
        if idx >= self.rand_end_idx:
            return idx

        self.instructions[idx] = f"add ${loop_var_r}, ${loop_var_r}, ${temp_r}"
        idx += 1

        self.instructions[idx] = f"beq $0, $0, {loop_label}"
        idx += 1

        self.labels[idx].append(end_label + ":")
        
        return idx

    def _generate_jal_proc_block(self, start_idx):
        if start_idx + 10 > self.rand_end_idx:
             return self._generate_arith_block(start_idx, 1)
             
        idx = start_idx
        proc_label = self.get_label()
        end_label = self.get_label()

        self.instructions[idx] = f"beq $0, $0, {end_label}"
        idx += 1

        self.labels[idx].append(proc_label + ":")
        protected_regs = self.base_regs.keys() | {31}
        idx = self._generate_arith_block(idx, 3, exclude_regs=protected_regs) 
        if idx >= self.rand_end_idx: return idx
        
        self.instructions[idx] = f"jr $31"
        idx += 1

        self.labels[idx].append(end_label + ":")
        self.instructions[idx] = f"jal {proc_label}"
        idx += 1
        
        return idx


    def generate(self, output_filename):
        current_instr_idx = 1
        
        # 初始化基址寄存器
        reg_pool = self.reg_pool_t_base
        random.shuffle(reg_pool)
        self.base_regs = {reg_pool[i]: 0 for i in range(self.BASE_ADDR_REGS_COUNT)}
        
        for reg_idx in self.base_regs.keys():
            val = self.r(0, self.DM_SIZE_WORDS // 4) * 4
            self.base_regs[reg_idx] = val
            self.instructions[current_instr_idx] = f"ori ${reg_idx}, $0, {val}"
            current_instr_idx += 1

        # 初始化 $ra
        self.rand_end_idx = self.IM_SIZE_INSTR - self.SAFE_EXIT_ZONE_SIZE
        safe_exit_addr = 0x3000 + self.rand_end_idx * 4
        self.instructions[current_instr_idx] = f"ori $31, $0, {safe_exit_addr}"
        current_instr_idx += 1

        # 随机生成代码块
        self.instructions[current_instr_idx] = "nop"
        current_instr_idx += 1
        
        while current_instr_idx < self.rand_end_idx:
            block_pool = ['arith', 'mem', 'beq_loop', 'jal_proc']
            weights = [70, 20, 5, 5]
            
            choice = random.choices(block_pool, weights=weights)[0]

            if choice == 'arith':
                new_idx = self._generate_arith_block(current_instr_idx, self.r(5, 10))
            elif choice == 'mem':
                new_idx = self._generate_mem_block(current_instr_idx, self.r(2, 4))
            elif choice == 'beq_loop':
                new_idx = self._generate_beq_loop_block(current_instr_idx)
            elif choice == 'jal_proc':
                new_idx = self._generate_jal_proc_block(current_instr_idx)
                
            if new_idx <= current_instr_idx:
                self.instructions[current_instr_idx] = "nop"
                current_instr_idx += 1
            else:
                current_instr_idx = new_idx
        
        for i in range(self.rand_end_idx + 1, self.IM_SIZE_INSTR + 1):
            self.instructions[i] = "nop"

        with open(output_filename, "w", encoding='utf-8') as f:
            f.write(".text\n")
            for i in range(1, self.IM_SIZE_INSTR + 1):
                if self.labels[i]:
                    f.write("\n".join(self.labels[i]) + "\n")
                f.write(self.instructions.get(i, "nop") + "\n")

def generate_mips_code(output_filename):
    generator = MipsGenerator()
    generator.generate(output_filename)


def cleanup(success):
    if os.path.exists(VERILOG_INPUT_FILE):
        os.remove(VERILOG_INPUT_FILE)
    
    if not success:
        print(f"Kept {MY_CPU_OUT} and {MARS_OUT} for your review.")


def compare_files_ignore_whitespace(file1, file2):
    try:
        with open(file1, 'r', encoding='utf-8') as f1, open(file2, 'r', encoding='utf-8') as f2:
            raw_lines1 = f1.readlines()
            raw_lines2 = f2.readlines()

            # 跳过 iverilog 警告
            if raw_lines1 and ('WARNING:' in raw_lines1[0].upper() or 'ERROR:' in raw_lines1[0].upper()):
                print(f"   -> Ignored iverilog warning/error in {file1}: {raw_lines1[0].strip()}")
                raw_lines1 = raw_lines1[1:] 

            # 跳过 $finish 消息
            if raw_lines1 and ('$finish' in raw_lines1[-1] or 'mips_tb.v' in raw_lines1[-1]):
                raw_lines1 = raw_lines1[:-1] 

            lines1 = [line.strip() for line in raw_lines1 if line.strip()]
            lines2 = [line.strip() for line in raw_lines2 if line.strip()]
            
        if lines1 == lines2:
            return True, "Files are identical (ignoring whitespace, blank lines, and iverilog warning/finish)."
        
        diff_msg = "Files are different.\n"
        len1, len2 = len(lines1), len(lines2)
        
        for i in range(min(len1, len2)):
            if lines1[i] != lines2[i]:
                diff_msg += f"{bcolors.BOLD}First difference at content line {i+1} (after warning):{bcolors.ENDC}\n"
                diff_msg += f"< (My CPU): {lines1[i]}\n"
                diff_msg += f"> (Std MARS): {lines2[i]}"
                return False, diff_msg
        
        if len1 != len2:
            diff_msg += f"Files have different lengths ({len1} vs {len2} non-blank lines)."
            if len1 > len2:
                diff_msg += f"\n< (My CPU) has extra line: {lines1[len2]}"
            else:
                diff_msg += f"\n> (Std MARS) has extra line: {lines2[len1]}"
            return False, diff_msg
        
        return False, "Unknown comparison error."
            
    except FileNotFoundError as e:
        return False, f"Error: Could not find file {e.filename}"
    except Exception as e:
        return False, f"An error occurred during file comparison: {e}"

def main():
    print_header(f"Starting Python Autocheck ({NUM_TEST_RUNS} runs loop)...")

    print_header("Checking files...")
    if not os.path.exists(MARS_JAR_FILE):
        print_fail(f"FAILED: MARS jar file '{MARS_JAR_FILE}' not found!")
        sys.exit(1)
    if not os.path.isdir(VERILOG_SRC_DIR):
        print_fail(f"FAILED: Verilog 源代码目录 '{VERILOG_SRC_DIR}' 不存在!")
        sys.exit(1)
        
    print(f"   -> 找到 MARS: {MARS_JAR_FILE}")
    print(f"   -> 找到 Verilog 目录: {VERILOG_SRC_DIR}")

    print_header(f"Compiling Verilog ({VERILOG_SRC_DIR}/)...")
    
    compile_cmd = f"iverilog -o {SIM_EXECUTABLE} -Wall -g2012 -I {VERILOG_SRC_DIR} {VERILOG_SRC_DIR}/*.v"
    
    try:
        result = subprocess.run(compile_cmd, shell=True, check=True, capture_output=True, text=True, encoding='utf-8')
    except subprocess.CalledProcessError as e:
        print_fail("Verilog compilation FAILED!")
        print_fail("--- iverilog STDERR (检查你的 Verilog 语法): ---")
        print(e.stderr)
        if os.path.exists(SIM_EXECUTABLE):
             os.remove(SIM_EXECUTABLE) 
        sys.exit(1)
    
    print(f"   -> 编译成功: {SIM_EXECUTABLE}")

    for i in range(1, NUM_TEST_RUNS + 1):
        print_header(f"Round {i} / {NUM_TEST_RUNS}")
        try:
            generate_mips_code(MIPS_ASSEMBLY_FILE)
            print(f"   -> 成功生成随机汇编文件: {MIPS_ASSEMBLY_FILE}")
        except Exception as e:
            print_fail(f"FAILED: 随机代码生成失败: {e}")
            import traceback
            traceback.print_exc()
            break 

        if not os.path.exists(MIPS_ASSEMBLY_FILE):
            print_fail(f"FAILED: MIPS assembly file '{MIPS_ASSEMBLY_FILE}' not found")
            break 

        mars_dump_cmd = (
            f"java -jar {MARS_JAR_FILE} a dump .text HexText {VERILOG_INPUT_FILE} {MIPS_ASSEMBLY_FILE} "
            f"mc CompactLargeText ig"
        )
        
        try:
            result = subprocess.run(mars_dump_cmd, shell=True, check=True, capture_output=True, text=True, encoding='utf-8')
            if result.stderr:
                 print(f"{bcolors.WARNING}MARS (dump) STDOUT/STDERR:{bcolors.ENDC}\n{result.stdout}\n{result.stderr}")
            print(f"   -> 成功生成 {VERILOG_INPUT_FILE} 供 Verilog 读取。")
        except subprocess.CalledProcessError as e:
            print_fail("MARS (dump) FAILED!")
            print_fail(f"无法将 {MIPS_ASSEMBLY_FILE} 汇编为 {VERILOG_INPUT_FILE}。")
            print_fail("--- MARS STDERR (检查你的汇编语法): ---")
            print(e.stderr)
            cleanup(False)
            break 

        sim_cmd = f"vvp {SIM_EXECUTABLE}"
        
        try:
            start_time = time.time()
            result = subprocess.run(sim_cmd, shell=True, check=True, text=True, capture_output=True, encoding='utf-8', timeout=45) # 45秒超时
            with open(MY_CPU_OUT, 'w', encoding='utf-8') as f_out:
                f_out.write(result.stdout)
            if result.stderr:
                 print(f"{bcolors.WARNING}vvp STDERR:{bcolors.ENDC}\n{result.stderr}")
            print(f"   -> 你的 CPU 输出已保存到 {MY_CPU_OUT} (用时 {time.time() - start_time:.2f}s)")
        except subprocess.TimeoutExpired as e:
            print_fail(f"Verilog simulation (vvp) TIMED OUT (45s)!")
            with open(MY_CPU_OUT, 'w', encoding='utf-8') as f_out:
                f_out.write(e.stdout) 
            if e.stderr:
                 print(f"{bcolors.WARNING}vvp STDERR (before timeout):{bcolors.ENDC}\n{e.stderr}")
            print(f"   -> {MY_CPU_OUT} 中保存了超时前的部分日志。")
        except subprocess.CalledProcessError as e:
            print_fail("Verilog simulation (vvp) FAILED!")
            print_fail("--- vvp STDERR: ---")
            print(e.stderr)
            cleanup(False)
            break 

        mars_sim_cmd = f"java -jar {MARS_JAR_FILE} {MIPS_ASSEMBLY_FILE} nc mc CompactLargeText coL1 ig"
        
        try:
            start_time = time.time()
            result = subprocess.run(mars_sim_cmd, shell=True, check=True, text=True, capture_output=True, encoding='utf-8', timeout=20) # 20秒超时
            with open(MARS_OUT, 'w', encoding='utf-8') as f_out:
                f_out.write(result.stdout)
            if result.stderr:
                 print(f"{bcolors.WARNING}MARS STDERR:{bcolors.ENDC}\n{result.stdout}\n{result.stderr}")
            print(f"   -> MARS 标准输出已保存到 {MARS_OUT} (用时 {time.time() - start_time:.2f}s)")
        except subprocess.TimeoutExpired as e:
            print_fail("MARS simulation TIMED OUT (20s)!")
            with open(MARS_OUT, 'w', encoding='utf-8') as f_out:
                f_out.write(e.stdout) 
            if e.stderr:
                 print(f"{bcolors.WARNING}MARS STDERR (before timeout):{bcolors.ENDC}\n{e.stderr}")
        except subprocess.CalledProcessError as e:
            print_fail("MARS simulation FAILED (Runtime Error)!")
            print_fail("--- MARS STDERR: ---")
            print(e.stderr)
            with open(MARS_OUT, 'w', encoding='utf-8') as f_out:
                f_out.write(e.stdout) 
                f_out.write(e.stderr) 
            print(f"   -> MARS 错误日志已保存到 {MARS_OUT}。")


        are_same, message = compare_files_ignore_whitespace(MY_CPU_OUT, MARS_OUT)
        if are_same:
            print_success(f"   -> 第 {i} 轮测试通过。")
            cleanup(True)
        else:
            print_fail("\n=======================")
            print_fail(f"  {bcolors.BOLD}Wrong Answer (在第 {i} 轮测试失败!){bcolors.ENDC}")
            print_fail("=======================")
            print_fail(message)
            cleanup(False) 
            print_fail(f"\n脚本已在第 {i} 轮测试失败后停止。")
            break 
    
    else:
        print_success(f"\nAll {NUM_TEST_RUNS} rounds passed.")

    print("\nCleaning up...")
    if os.path.exists(SIM_EXECUTABLE):
        os.remove(SIM_EXECUTABLE)
    
    print(f"Kept {MY_CPU_OUT} and {MARS_OUT} from last run.")


if __name__ == "__main__":
    main()