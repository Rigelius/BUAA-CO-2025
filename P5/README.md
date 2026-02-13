# P5 - 流水线 CPU (Verilog)

五级流水线 MIPS CPU，支持 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 及额外的 `j, jalr, bltzal, lb, lh, lbu, lhu, sb, sh` 等指令。实现了转发和阻塞机制来处理数据冲突。

- `cpu/`：CPU 源码，包含流水线寄存器 (REG_D/E/M/W)、各级控制器、冲突检测模块 (Stall) 等
- `设计文档.md`：设计文档，含流水线结构、冲突处理策略和思考题

## process.py 使用说明

`cpu/process.py` 是一个辅助工具脚本，在 `cpu/` 目录下直接运行即可，它会自动执行以下三步操作：

1. **格式化**：扫描当前目录下所有 `.v` 文件，将 `assign` 语句中嵌套的三元运算符 `? :` 自动换行对齐，提升可读性
2. **合并**：将所有 `.v` 文件合并为一个 `cpu.txt`，~~方便发给 AI~~
3. **压缩**：将所有 `.v` 文件打包为 `cpu.zip`，方便提交到课程网站

> P6、P7 中的 `process.py` 功能相同，可通用。
