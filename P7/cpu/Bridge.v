`include "macro.v"
// verilog_format: off
`define DM_start  32'h0000_0000
`define DM_end    32'h0000_2fff
`define TC0_start 32'h0000_7f00
`define TC0_end   32'h0000_7f0b
`define TC1_start 32'h0000_7f10
`define TC1_end   32'h0000_7f1b
`define Int_start 32'h0000_7f20
`define Int_end   32'h0000_7f23
// verilog_format: on
module Bridge (
    //CPU
    input  [31:0] p_addr,
    input  [31:0] p_wdata,
    input  [ 3:0] p_byteen,
    output [31:0] p_rdata,

    //DM
    input  [31:0] m_data_rdata,
    output [31:0] m_data_addr,
    output [31:0] m_data_wdata,
    output [ 3:0] m_data_byteen,

    //Timer 0
    input  [31:0] TC0_Dout,
    output [31:0] TC0_Addr,
    output [31:0] TC0_Din,
    output TC0_We,

    //Timer 1
    input  [31:0] TC1_Dout,
    output [31:0] TC1_Addr,
    output [31:0] TC1_Din,
    output TC1_We,

    //中断发生器
    output [31:0] m_int_addr,
    output [ 3:0] m_int_byteen
);

    //地址译码
    wire Hit_DM  = (`DM_start  <= p_addr) && (p_addr <= `DM_end );
    wire Hit_TC0 = (`TC0_start <= p_addr) && (p_addr <= `TC0_end);
    wire Hit_TC1 = (`TC1_start <= p_addr) && (p_addr <= `TC1_end);
    wire Hit_Int = (`Int_start <= p_addr) && (p_addr <= `Int_end);

    //数据分发
    assign m_data_addr = p_addr;
    assign m_data_wdata = p_wdata;

    assign TC0_Addr = p_addr;
    assign TC0_Din = p_wdata;
    assign TC1_Addr = p_addr;
    assign TC1_Din = p_wdata;

    assign m_int_addr = p_addr;

    //写使能
    assign m_data_byteen =
        (Hit_TC0 || Hit_TC1 || Hit_Int) ? 4'd0 :
        p_byteen;
    assign TC0_We = Hit_TC0 && (|p_byteen);
    assign TC1_We = Hit_TC1 && (|p_byteen);
    assign m_int_byteen =
        (Hit_Int) ? p_byteen :
        4'd0;

    //读数据
    assign p_rdata =
        (Hit_DM) ? m_data_rdata :
        (Hit_TC0) ? TC0_Dout :
        (Hit_TC1) ? TC1_Dout :
        (Hit_Int) ? 32'd0 :
        32'd0;

endmodule
