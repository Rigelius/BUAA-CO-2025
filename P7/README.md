# P7 - 微系统 CPU + 异常中断 (Verilog)

在 P6 基础上增加异常/中断处理的完整 MIPS 微系统，支持 30+ 条指令，含 `mfc0, mtc0, eret, syscall` 等系统级指令。

- `cpu/`：CPU 源码，新增了 CP0 协处理器、Bridge 系统桥、TC 定时器等模块
- `cpu/handler.asm`：异常处理程序
- `cpu/process.py`：辅助工具脚本（同 P5/P6）
- `设计文档.md`：设计文档，含微系统架构图、CP0 设计、中断处理流程和思考题
