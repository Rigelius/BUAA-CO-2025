import os
import subprocess
import sys
import shutil

# 配置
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

def cleanup(success):
    print("\nCleaning up...")
    if os.path.exists(SIM_EXECUTABLE):
        os.remove(SIM_EXECUTABLE)
    if os.path.exists(VERILOG_INPUT_FILE):
        os.remove(VERILOG_INPUT_FILE)
    
    if success:
        if os.path.exists(MY_CPU_OUT):
            os.remove(MY_CPU_OUT)
        if os.path.exists(MARS_OUT):
            os.remove(MARS_OUT)
    else:
        print(f"Kept {MY_CPU_OUT} and {MARS_OUT} for your review.")

def compare_files_ignore_whitespace(file1, file2):
    try:
        with open(file1, 'r') as f1, open(file2, 'r') as f2:
            raw_lines1 = f1.readlines()
            raw_lines2 = f2.readlines()

            # 跳过 iverilog 警告
            if raw_lines1 and ('WARNING:' in raw_lines1[0].upper() or 'ERROR:' in raw_lines1[0].upper()):
                print(f"   -> Ignored iverilog warning/error in {file1}: {raw_lines1[0].strip()}")
                raw_lines1 = raw_lines1[1:]

            lines1 = [line.strip() for line in raw_lines1 if line.strip()]
            lines2 = [line.strip() for line in raw_lines2 if line.strip()]
            
        if lines1 == lines2:
            return True, "Files are identical (ignoring whitespace, blank lines, and iverilog warning)."
        
        diff_msg = "Files are different.\n"
        len1, len2 = len(lines1), len(lines2)
        for i in range(min(len1, len2)):
            if lines1[i] != lines2[i]:
                diff_msg += f"{bcolors.BOLD}First difference at content line {i+1} (after warning):{bcolors.ENDC}\n"
                diff_msg += f"< (My CPU): {lines1[i]}\n"
                diff_msg += f"> (MARS)  : {lines2[i]}"
                return False, diff_msg
        
        diff_msg += f"Files have different lengths ({len1} vs {len2} non-blank lines)."
        return False, diff_msg
            
    except FileNotFoundError as e:
        return False, f"Error: Could not find file {e.filename}"
    except Exception as e:
        return False, f"An error occurred during file comparison: {e}"

def main():
    print_header("Starting Autocheck...")

    print_header("Checking files...")
    if not os.path.exists(MIPS_ASSEMBLY_FILE):
        print_fail(f"FAILED: MIPS assembly file '{MIPS_ASSEMBLY_FILE}' not found!")
        print_fail(f"Please name your assembly file as {MIPS_ASSEMBLY_FILE}.")
        sys.exit(1)
    if not os.path.exists(MARS_JAR_FILE):
        print_fail(f"FAILED: MARS jar file '{MARS_JAR_FILE}' not found!")
        sys.exit(1)
    if not os.path.isdir(VERILOG_SRC_DIR):
        print_fail(f"FAILED: Verilog source dir '{VERILOG_SRC_DIR}' not found!")
        sys.exit(1)
        
    print(f"   -> 找到 MARS: {MARS_JAR_FILE}")
    print(f"   -> 找到汇编文件: {MIPS_ASSEMBLY_FILE}")
    print(f"   -> 找到 Verilog 目录: {VERILOG_SRC_DIR}")

    print_header(f"Assembling {MIPS_ASSEMBLY_FILE} -> {VERILOG_INPUT_FILE}...")
    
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
        sys.exit(1)


    print_header(f"Compiling Verilog ({VERILOG_SRC_DIR}/)...")
    
    compile_cmd = f"iverilog -o {SIM_EXECUTABLE} -Wall -g2012 -I {VERILOG_SRC_DIR} {VERILOG_SRC_DIR}/*.v"
    
    try:
        result = subprocess.run(compile_cmd, shell=True, check=True, capture_output=True, text=True, encoding='utf-8')
    except subprocess.CalledProcessError as e:
        print_fail("Verilog compilation FAILED!")
        print_fail("--- iverilog STDERR (检查你的 Verilog 语法): ---")
        print(e.stderr)
        cleanup(False)
        sys.exit(1)

    print_header(f"Running Verilog simulation (loading {VERILOG_INPUT_FILE})...")
    sim_cmd = f"vvp {SIM_EXECUTABLE}"
    
    try:
        with open(MY_CPU_OUT, 'w', encoding='utf-8') as f_out:
            subprocess.run(sim_cmd, shell=True, check=True, text=True, stdout=f_out, stderr=subprocess.PIPE, encoding='utf-8')
        print(f"   -> 你的 CPU 输出已保存到 {MY_CPU_OUT}")
    except subprocess.CalledProcessError as e:
        print_fail("Verilog simulation (vvp) FAILED!")
        print_fail("--- vvp STDERR: ---")
        print(e.stderr)
        cleanup(False)
        sys.exit(1)

    print_header(f"Running MARS simulation on {MIPS_ASSEMBLY_FILE}...")
    mars_sim_cmd = f"java -jar {MARS_JAR_FILE} {MIPS_ASSEMBLY_FILE} nc mc CompactLargeText coL1 ig"
    
    try:
        with open(MARS_OUT, 'w', encoding='utf-8') as f_out:
            subprocess.run(mars_sim_cmd, shell=True, check=True, text=True, stdout=f_out, stderr=subprocess.PIPE, encoding='utf-8')
        print(f"   -> MARS 标准输出已保存到 {MARS_OUT}")
    except subprocess.CalledProcessError as e:
        print_fail("MARS simulation FAILED!")
        print_fail("--- MARS STDERR (检查你的汇编代码运行时): ---")
        print(e.stderr)
        cleanup(False)
        sys.exit(1)

    print_header("Comparing outputs...")
    are_same, message = compare_files_ignore_whitespace(MY_CPU_OUT, MARS_OUT)

    if are_same:
        print_success("\n=======================")
        print_success(f"  {bcolors.BOLD}Accepted (Passed){bcolors.ENDC}")
        print_success("=======================")
        cleanup(True)
    else:
        print_fail("\n=======================")
        print_fail(f"  {bcolors.BOLD}Wrong Answer (Failed){bcolors.ENDC}")
        print_fail("=======================")
        print_fail(message)
        cleanup(False)

if __name__ == "__main__":
    main()