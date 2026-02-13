# P3 - 单周期 CPU (Logisim)

用 Logisim 实现的单周期 MIPS CPU，支持 `add, sub, ori, lw, sw, beq, lui, nop, j, jal, jr` 等指令。

- `cpu.circ`：CPU 电路文件
- `设计文档.md`：设计文档，包含各模块端口说明、数据通路、控制信号表和思考题
- `CPU_Judger/`：自动化测试工具
  - `auto_judger.py`：随机生成 MIPS 指令 → MARS 汇编 → Python 模拟标准答案 → 注入 Logisim ROM → 运行比对，支持多轮测试
  - `test_with_Python.py`：手动提供机器码文件，用 Python 模拟器作为标准答案来测试你的 Logisim 电路
  - 使用方法见 `CPU_Judger/使用说明.md`
