import os
import subprocess
import sys
import shutil

# 配置
MIPS_ASSEMBLY_FILE = "code.asm"
MARS_JAR_FILE = "Mars_CO.jar"
VERILOG_INPUT_FILE = "code.txt"
CPU1_DIR = "cpu1"
CPU2_DIR = "cpu2"

CPU1_SIM = "cpu1_sim"
CPU2_SIM = "cpu2_sim"
CPU1_OUT = "cpu1_output.txt"
CPU2_OUT = "cpu2_output.txt"


if os.name == 'nt':
    CPU1_SIM += ".exe"
    CPU2_SIM += ".exe"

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

def cleanup(success):
    print("\nCleaning up...")
    if os.path.exists(CPU1_SIM):
        os.remove(CPU1_SIM)
    if os.path.exists(CPU2_SIM):
        os.remove(CPU2_SIM)
    if os.path.exists(VERILOG_INPUT_FILE):
        os.remove(VERILOG_INPUT_FILE)
    
    if success:
        if os.path.exists(CPU1_OUT):
            os.remove(CPU1_OUT)
        if os.path.exists(CPU2_OUT):
            os.remove(CPU2_OUT)
    else:
        print(f"Kept {CPU1_OUT} and {CPU2_OUT} for your review.")

def compare_files_ignore_whitespace(file1, file2, cpu1_name="CPU1", cpu2_name="CPU2"):
    try:
        with open(file1, 'r') as f1, open(file2, 'r') as f2:
            raw_lines1 = f1.readlines()
            raw_lines2 = f2.readlines()

            # 跳过 iverilog 警告
            if raw_lines1 and ('WARNING:' in raw_lines1[0].upper() or 'ERROR:' in raw_lines1[0].upper()):
                print(f"   -> Ignored iverilog warning/error in {file1}: {raw_lines1[0].strip()}")
                raw_lines1 = raw_lines1[1:]

            if raw_lines2 and ('WARNING:' in raw_lines2[0].upper() or 'ERROR:' in raw_lines2[0].upper()):
                print(f"   -> Ignored iverilog warning/error in {file2}: {raw_lines2[0].strip()}")
                raw_lines2 = raw_lines2[1:]

            lines1 = [line.strip() for line in raw_lines1 if line.strip()]
            lines2 = [line.strip() for line in raw_lines2 if line.strip()]
            
        if lines1 == lines2:
            return True, "Files are identical (ignoring whitespace, blank lines, and iverilog warning)."
        
        diff_msg = "Files are different.\n"
        len1, len2 = len(lines1), len(lines2)
        for i in range(min(len1, len2)):
            if lines1[i] != lines2[i]:
                diff_msg += f"{bcolors.BOLD}First difference at content line {i+1} (after warnings):{bcolors.ENDC}\n"
                diff_msg += f"< ({cpu1_name}): {lines1[i]}\n"
                diff_msg += f"> ({cpu2_name})  : {lines2[i]}"
                return False, diff_msg
        
        diff_msg += f"Files have different lengths ({len1} vs {len2} non-blank lines)."
        return False, diff_msg
            
    except FileNotFoundError as e:
        return False, f"Error: Could not find file {e.filename}"
    except Exception as e:
        return False, f"An error occurred during file comparison: {e}"

def main():
    print_header("Starting CPU-vs-CPU Autocheck...")

    print_header("Checking files...")
    # 检查父目录文件
    for f in [MIPS_ASSEMBLY_FILE, MARS_JAR_FILE]:
        if not os.path.exists(f):
            print_fail(f"FAILED: 关键文件 '{f}' 在父目录中不存在!")
            sys.exit(1)
            
    for cpu_dir in [CPU1_DIR, CPU2_DIR]:
        if not os.path.isdir(cpu_dir):
            print_fail(f"FAILED: CPU 目录 '{cpu_dir}' 不存在!")
            sys.exit(1)
        tb_path = os.path.join(cpu_dir, "mips_tb.v")
        if not os.path.exists(tb_path):
             print_fail(f"FAILED: 在 '{cpu_dir}' 目录中未找到 'mips_tb.v'!")
             sys.exit(1)
             
    print(f"   -> 找到 MARS: {MARS_JAR_FILE}")
    print(f"   -> 找到汇编文件: {MIPS_ASSEMBLY_FILE}")
    print(f"   -> 找到 CPU1 目录: {CPU1_DIR} (包含 mips_tb.v)")
    print(f"   -> 找到 CPU2 目录: {CPU2_DIR} (包含 mips_tb.v)")


    print_header(f"Assembling {MIPS_ASSEMBLY_FILE} -> {VERILOG_INPUT_FILE}...")
    
    mars_dump_cmd = (
        f"java -jar {MARS_JAR_FILE} a dump .text HexText {VERILOG_INPUT_FILE} {MIPS_ASSEMBLY_FILE} "
        f"mc CompactLargeText ig"
    )
    
    try:
        result = subprocess.run(mars_dump_cmd, shell=True, check=True, capture_output=True, text=True, encoding='utf-8')
        if result.stderr:
             print(f"{bcolors.WARNING}MARS (dump) STDOUT/STDERR:{bcolors.ENDC}\n{result.stdout}\n{result.stderr}")
        print(f"   -> 成功生成 {VERILOG_INPUT_FILE} 供两个 CPU 读取。")
    except subprocess.CalledProcessError as e:
        print_fail("MARS (dump) FAILED!")
        print_fail(f"无法将 {MIPS_ASSEMBLY_FILE} 汇编为 {VERILOG_INPUT_FILE}。")
        print_fail("--- MARS STDERR (检查你的汇编语法): ---")
        print(e.stderr)
        cleanup(False)
        sys.exit(1)


    print_header(f"Compiling {CPU1_DIR}...")
    compile_cmd_1 = f"iverilog -o {CPU1_SIM} -Wall -g2012 -I {CPU1_DIR} {CPU1_DIR}/*.v"
    
    try:
        result = subprocess.run(compile_cmd_1, shell=True, check=True, capture_output=True, text=True, encoding='utf-8')
    except subprocess.CalledProcessError as e:
        print_fail(f"Verilog compilation FAILED for {CPU1_DIR}!")
        print_fail("--- iverilog STDERR: ---")
        print(e.stderr)
        cleanup(False)
        sys.exit(1)

    print_header(f"Running {CPU1_DIR} (loading {VERILOG_INPUT_FILE})...")
    sim_cmd_1 = f"vvp {CPU1_SIM}"
    
    try:
        with open(CPU1_OUT, 'w', encoding='utf-8') as f_out:
            subprocess.run(sim_cmd_1, shell=True, check=True, text=True, stdout=f_out, stderr=subprocess.PIPE, encoding='utf-8')
        print(f"   -> {CPU1_DIR} 的输出已保存到 {CPU1_OUT}")
    except subprocess.CalledProcessError as e:
        print_fail(f"Verilog simulation (vvp) FAILED for {CPU1_DIR}!")
        print_fail("--- vvp STDERR: ---")
        print(e.stderr)
        cleanup(False)
        sys.exit(1)

    print_header(f"Compiling {CPU2_DIR}...")
    compile_cmd_2 = f"iverilog -o {CPU2_SIM} -Wall -g2012 {CPU2_DIR}/*.v"
    
    try:
        result = subprocess.run(compile_cmd_2, shell=True, check=True, capture_output=True, text=True, encoding='utf-8')
    except subprocess.CalledProcessError as e:
        print_fail(f"Verilog compilation FAILED for {CPU2_DIR}!")
        print_fail("--- iverilog STDERR: ---")
        print(e.stderr)
        cleanup(False)
        sys.exit(1)

    print_header(f"Running {CPU2_DIR} (loading {VERILOG_INPUT_FILE})...")
    sim_cmd_2 = f"vvp {CPU2_SIM}"
    
    try:
        with open(CPU2_OUT, 'w', encoding='utf-8') as f_out:
            subprocess.run(sim_cmd_2, shell=True, check=True, text=True, stdout=f_out, stderr=subprocess.PIPE, encoding='utf-8')
        print(f"   -> {CPU2_DIR} 的输出已保存到 {CPU2_OUT}")
    except subprocess.CalledProcessError as e:
        print_fail(f"Verilog simulation (vvp) FAILED for {CPU2_DIR}!")
        print_fail("--- vvp STDERR: ---")
        print(e.stderr)
        cleanup(False)
        sys.exit(1)


    print_header(f"Comparing {CPU1_DIR} vs {CPU2_DIR}...")
    are_same, message = compare_files_ignore_whitespace(CPU1_OUT, CPU2_OUT, CPU1_DIR, CPU2_DIR)

    if are_same:
        print_success("\n=======================")
        print_success(f"  {bcolors.BOLD}Accepted (一致){bcolors.ENDC}")
        print_success("=======================")
        print_success(f"{CPU1_DIR} 和 {CPU2_DIR} 的输出完全相同。")
        cleanup(True)
    else:
        print_fail("\n=======================")
        print_fail(f"  {bcolors.BOLD}Wrong Answer (不一致){bcolors.ENDC}")
        print_fail("=======================")
        print_fail(message)
        cleanup(False)

if __name__ == "__main__":
    main()