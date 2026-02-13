`include "macro.v"

module mips (
    input         clk,            // 时钟信号
    input         reset,          // 同步复位信号
    input         interrupt,      // 外部中断信号
    output [31:0] macroscopic_pc, // 宏观 PC

    output [31:0] i_inst_addr,  // IM 读取地址（取指 PC）
    input  [31:0] i_inst_rdata, // IM 读取数据

    output [31:0] m_data_addr,   // DM 读写地址
    input  [31:0] m_data_rdata,  // DM 读取数据
    output [31:0] m_data_wdata,  // DM 待写入数据
    output [ 3:0] m_data_byteen, // DM 字节使能信号

    output [31:0] m_int_addr,   // 中断发生器待写入地址
    output [ 3:0] m_int_byteen, // 中断发生器字节使能信号

    output [31:0] m_inst_addr,  // M 级 PC

    output        w_grf_we,    // GRF 写使能信号
    output [ 4:0] w_grf_addr,  // GRF 待写入寄存器编号
    output [31:0] w_grf_wdata, // GRF 待写入数据

    output [31:0] w_inst_addr  // W 级 PC
);

    wire [31:0] tmp_m_data_wdata, tmp_m_data_addr;
    wire [ 3:0] tmp_m_data_byteen;
    wire [31:0] tmp_m_data_rdata;

    wire [31:0] bridge_m_data_addr;
    wire [ 3:0] bridge_m_data_byteen;

    wire TC0_IRQ, TC1_IRQ;
    wire TC0_We, TC1_We;
    wire [ 5:0] HWInt = {3'b0, interrupt, TC1_IRQ, TC0_IRQ};

    wire [31:0] TC0_Addr, TC0_Din, TC0_Dout;
    wire TC0_WD;

    wire [31:0] TC1_Addr, TC1_Din, TC1_Dout;
    wire TC1_WD;

    CPU CPU (
        .clk  (clk),
        .rst  (reset),
        .HWInt(HWInt),

        .i_inst_rdata(i_inst_rdata),
        .i_inst_addr (i_inst_addr),

        .m_data_rdata (tmp_m_data_rdata),
        .m_data_addr  (tmp_m_data_addr),
        .m_data_wdata (tmp_m_data_wdata),
        .m_data_byteen(tmp_m_data_byteen),
        .m_inst_addr  (m_inst_addr),

        .w_grf_we   (w_grf_we),
        .w_grf_addr (w_grf_addr),
        .w_grf_wdata(w_grf_wdata),
        .w_inst_addr(w_inst_addr),

        .macroscopic_pc(macroscopic_pc)
    );

    assign m_data_addr = bridge_m_data_addr;
    assign m_data_byteen = bridge_m_data_byteen;

    Bridge Bridge (
        .p_addr  (tmp_m_data_addr),
        .p_wdata (tmp_m_data_wdata),
        .p_byteen(tmp_m_data_byteen),
        .p_rdata (tmp_m_data_rdata),

        .m_data_rdata (m_data_rdata),
        .m_data_addr  (bridge_m_data_addr),
        .m_data_wdata (m_data_wdata),
        .m_data_byteen(bridge_m_data_byteen),

        .TC0_Dout(TC0_Dout),
        .TC0_Addr(TC0_Addr),
        .TC0_Din (TC0_Din),
        .TC0_We  (TC0_We),

        .TC1_Dout(TC1_Dout),
        .TC1_Addr(TC1_Addr),
        .TC1_Din (TC1_Din),
        .TC1_We  (TC1_We),

        .m_int_addr  (m_int_addr),
        .m_int_byteen(m_int_byteen)
    );

    TC TC0 (
        .clk(clk),
        .reset(reset),
        .Addr(TC0_Addr[31:2]),
        .WE(TC0_We),
        .Din(TC0_Din),
        .Dout(TC0_Dout),
        .IRQ(TC0_IRQ)
    );

    TC TC1 (
        .clk(clk),
        .reset(reset),
        .Addr(TC1_Addr[31:2]),
        .WE(TC1_We),
        .Din(TC1_Din),
        .Dout(TC1_Dout),
        .IRQ(TC1_IRQ)
    );

endmodule
