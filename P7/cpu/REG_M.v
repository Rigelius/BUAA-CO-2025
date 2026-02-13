`include "macro.v"

module REG_M (
    input clk,
    input rst,
    input flush,
    input We,
    input Req,

    input [31:0] E_PC,
    input [31:0] E_Instr,
    input [31:0] E_ext,
    input [31:0] E_ALUC,
    input [31:0] E_MDUC,
    input [4:0] E_RFA3,
    input [31:0] E_rsData,
    input [31:0] E_rtData,
    input E_b_jump,
    input E_delay,
    input [4:0] E_ExcCode,
    input E_EXC_DMOv,
    input E_PipeCTRL,

    output reg [31:0] M_PC,
    output reg [31:0] M_Instr,
    output reg [31:0] M_ext,
    output reg [31:0] M_ALUC,
    output reg [31:0] M_MDUC,
    output reg [4:0] M_RFA3,
    output reg [31:0] M_rsData,
    output reg [31:0] M_rtData,
    output reg M_b_jump,
    output reg M_delay,
    output reg [4:0] M_ExcCode,
    output reg M_EXC_DMOv,
    output reg M_PipeCTRL
);

    always @(posedge clk) begin
        if (rst) begin
            M_PC <= 32'd0;
            M_Instr <= 32'd0;
            M_ext <= 32'd0;
            M_ALUC <= 32'd0;
            M_MDUC <= 32'd0;
            M_RFA3 <= 5'd0;
            M_rsData <= 32'd0;
            M_rtData <= 32'd0;
            M_b_jump <= 1'b0;
            M_delay <= 1'b0;
            M_ExcCode <= 5'd0;
            M_EXC_DMOv <= 1'b0;
            M_PipeCTRL <= 1'b0;
        end else if (flush || Req) begin
            M_PC <=
                Req ? 32'h0000_4180 :
                E_PC;
            M_Instr <= 32'd0;
            M_ext <= 32'd0;
            M_ALUC <= 32'd0;
            M_MDUC <= 32'd0;
            M_RFA3 <= 5'd0;
            M_rsData <= 32'd0;
            M_rtData <= 32'd0;
            M_b_jump <= 1'b0;
            M_delay <=
                Req ? 1'b0 :
                E_delay;
            M_ExcCode <= 5'd0;
            M_EXC_DMOv <= 1'b0;
            M_PipeCTRL <= 1'b0;
        end else if (We) begin
            M_PC <= E_PC;
            M_Instr <= E_Instr;
            M_ext <= E_ext;
            M_ALUC <= E_ALUC;
            M_MDUC <= E_MDUC;
            M_RFA3 <= E_RFA3;
            M_rsData <= E_rsData;
            M_rtData <= E_rtData;
            M_b_jump <= E_b_jump;
            M_delay <= E_delay;
            M_ExcCode <= E_ExcCode;
            M_EXC_DMOv <= E_EXC_DMOv;
            M_PipeCTRL <= E_PipeCTRL;
        end
    end

endmodule
