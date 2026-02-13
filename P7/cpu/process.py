import os
import re
import glob
import zipfile


def add_spaces_to_ops(text):
    """为逻辑运算符两侧添加空格"""
    text = re.sub(r'\s*\|\|\s*', ' || ', text)
    text = re.sub(r'\s*&&\s*', ' && ', text)
    text = re.sub(r'\s*==\s*', ' == ', text)
    text = re.sub(r'\s*!=\s*', ' != ', text)
    text = re.sub(r'\s*(?<!\|)\|\s*(?!\|)', ' | ', text)
    text = re.sub(r'\s*\?\s*', ' ? ', text)
    return text

def format_ternary_line(original_line):
    """格式化三元运算符，多层嵌套时首行换行对齐"""
    try:
        first_line_fragment = original_line.lstrip('\n').split('\n')[0]
        base_indent_len = len(first_line_fragment) - len(first_line_fragment.lstrip(' '))
        base_indent = ' ' * base_indent_len
        sub_indent = base_indent + '    '

        clean_line = re.sub(r'\s+', ' ', original_line).strip()

        match = re.search(r'\s+(?<!=)(<=|=)(?!=)\s+', clean_line)
        
        if not match:
            return original_line.rstrip()

        op_start, op_end = match.span()
        lhs = clean_line[:op_end].strip()
        rhs = clean_line[op_end:].strip()
        
        if '?' not in rhs or ':' not in rhs:
            return original_line.rstrip()

        rhs = add_spaces_to_ops(rhs)

        formatted_rhs = ""
        depth_paren = 0
        depth_bracket = 0
        depth_brace = 0
        current_buffer = ""
        
        for i, char in enumerate(rhs):
            if char == '(': depth_paren += 1
            elif char == ')': depth_paren -= 1
            elif char == '[': depth_bracket += 1
            elif char == ']': depth_bracket -= 1
            elif char == '{': depth_brace += 1
            elif char == '}': depth_brace -= 1

            current_buffer += char

            # 仅在顶层处理冒号
            if char == ':' and depth_paren == 0 and depth_bracket == 0 and depth_brace == 0:
                formatted_rhs += current_buffer.strip() + "\n" + sub_indent
                current_buffer = ""
            
        formatted_rhs += current_buffer.strip()

        if '\n' in formatted_rhs:
            final_output = f"{base_indent}{lhs}\n{sub_indent}{formatted_rhs}"
        else:
            final_output = f"{base_indent}{lhs} {formatted_rhs}"
            
        return final_output

    except Exception as e:
        print(f"  警告: 解析出错: {original_line.strip()[:50]}...")
        return original_line.rstrip()

def process_file(filepath):
    """读取 .v 文件，格式化 assign 中的三元运算符"""
    print(f"格式化: {filepath}")
    
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            lines = f.readlines()

        new_lines_output = [] 
        formatted_count = 0
        line_buffer = [] 
        
        standalone_keywords = [
            'end', 'endmodule', 'endcase', 'endfunction', 'endtask', 'begin',
            'else', 'fork', 'join', 'initial', 'always', 'module', 'task', 'function'
        ]

        for line in lines:
            stripped = line.strip()

            if stripped.startswith('//') or stripped == '':
                if line_buffer:
                    new_lines_output.extend(line_buffer)
                    line_buffer = []
                new_lines_output.append(line)
                continue

            is_standalone = False
            for kw in standalone_keywords:
                if (stripped == kw or 
                    stripped.startswith(kw + ' ') or 
                    stripped.startswith(kw + '@') or
                    stripped.startswith(kw + '(')):
                    is_standalone = True
                    break
            
            if is_standalone:
                if line_buffer: 
                    new_lines_output.extend(line_buffer)
                    line_buffer = []
                new_lines_output.append(line)
                continue

            line_buffer.append(line)

            if stripped.endswith(';'):
                clean_line_parts = []
                for l_in_buf in line_buffer:
                    content = l_in_buf.split('//')[0].strip()
                    if content:
                        clean_line_parts.append(content)
                
                full_logical_line = " ".join(clean_line_parts)
                
                if ('=' in full_logical_line and '?' in full_logical_line and ':' in full_logical_line):
                    first_raw_line = line_buffer[0]
                    formatted_block = format_ternary_line(first_raw_line.rstrip() + " " + " ".join(clean_line_parts[1:]))
                    
                    if formatted_block:
                        formatted_count += 1
                        new_lines_output.append(formatted_block + '\n')
                    else:
                        new_lines_output.extend(line_buffer)
                else:
                    new_lines_output.extend(line_buffer)
                line_buffer = []

        if line_buffer: 
            new_lines_output.extend(line_buffer)

        if formatted_count > 0:
            with open(filepath, 'w', encoding='utf-8') as f:
                f.writelines(new_lines_output)
            print(f"  格式化了 {formatted_count} 处三元运算符")
        else:
            print(f"  无需改动")

    except Exception as e:
        print(f"错误: 无法处理 {filepath}: {e}")



def main():
    FILE_PATTERN = "*.v"
    MERGED_FILENAME = "cpu.txt"
    ZIP_FILENAME = "cpu.zip"
    
    current_dir = os.getcwd()
    print(f"扫描目录: {current_dir}\n")

    verilog_files = glob.glob(os.path.join(current_dir, FILE_PATTERN))
    
    if not verilog_files:
        print(f"错误: 未找到 {FILE_PATTERN} 文件")
        return
    else:
        print(f"找到 {len(verilog_files)} 个 .v 文件\n")

    print("[1] 格式化")
    for filepath in verilog_files:
        process_file(filepath)
    print()

    print("[2] 合并")

    try:
        with open(MERGED_FILENAME, 'w', encoding='utf-8') as outfile:
            for filepath in verilog_files:
                filename = os.path.basename(filepath)
                outfile.write(f"// ========== {filename} ==========\n\n")
                with open(filepath, 'r', encoding='utf-8') as infile:
                    content = infile.read()
                    outfile.write(content)
                outfile.write("\n\n")
        print(f"合并完成\n")
    except Exception as e:
        print(f"合并失败: {e}\n")

    print("[3] 压缩")
    
    try:
        with zipfile.ZipFile(ZIP_FILENAME, 'w', compression=zipfile.ZIP_DEFLATED) as zf:
            for filepath in verilog_files:
                filename = os.path.basename(filepath)
                zf.write(filepath, arcname=filename)
                print(f"  添加: {filename}")
        print(f"\n完成，生成: {ZIP_FILENAME}")

    except Exception as e:
        print(f"压缩错误: {e}")

if __name__ == "__main__":
    main()