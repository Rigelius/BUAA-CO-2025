# P4 - 单周期 CPU (Verilog)

用 Verilog 实现的单周期 MIPS CPU，支持 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop, j` 等指令。

- `cpu/`：CPU 源码，包含 ALU、GRF、IFU、NPC、DM、EXT、CTRL 等模块以及顶层 `mips.v` 和测试平台 `mips_tb.v`
- `设计文档.md`：设计文档，包含架构图、模块端口说明、数据通路表和思考题
- `CPU_Judger/`：自动化测试工具
  - `auto_judger.py`：随机生成 MIPS 指令 → MARS 汇编 + 仿真标准答案 → iVerilog 编译运行你的 CPU → 比对输出，支持多轮自动对拍
  - `test_with_MARS.py`：手动提供一个 `.asm` 文件，用 MARS 仿真作为标准答案来测试你的 Verilog CPU
  - `test_with_CPU.py`：用两个不同的 Verilog CPU 互相对拍
  - 使用方法见 `CPU_Judger/使用说明.md`
