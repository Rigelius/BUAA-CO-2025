# P6 - 流水线 CPU + 乘除法 (Verilog)

在 P5 基础上新增乘除法指令支持的五级流水线 MIPS CPU，共 28 条指令，包含 `mult, multu, div, divu, mfhi, mflo, mthi, mtlo` 等。

- `cpu/`：CPU 源码，新增了 MDU (乘除法单元)、`utils.v` 工具模块等
- `cpu/process.py`：辅助工具脚本（同 P5）
- `设计文档.md`：设计文档，含 MDU 端口说明、乘除法冲突处理和思考题
