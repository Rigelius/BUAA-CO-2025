# P5 - 流水线 CPU (Verilog)

五级流水线 MIPS CPU，支持 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 及额外的 `j, jalr, bltzal, lb, lh, lbu, lhu, sb, sh` 等指令。实现了转发和阻塞机制来处理数据冲突。

- `cpu/`：CPU 源码，包含流水线寄存器 (REG_D/E/M/W)、各级控制器、冲突检测模块 (Stall) 等
- `cpu/process.py`：辅助工具脚本，用于格式化 Verilog 中的三元运算符、合并所有 `.v` 文件到 `cpu.txt`、打包为 `cpu.zip`
- `设计文档.md`：设计文档，含流水线结构、冲突处理策略和思考题
