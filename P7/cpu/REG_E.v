`include "macro.v"

module REG_E (
    input clk,
    input rst,
    input flush,
    input We,
    input Req,
    input stall,

    input [31:0] D_PC,
    input [31:0] D_Instr,
    input [31:0] D_ext,
    input [31:0] D_rsData,
    input [31:0] D_rtData,
    input D_b_jump,
    input D_delay,
    input [4:0] D_ExcCode,
    input D_PipeCTRL,

    output reg [31:0] E_PC,
    output reg [31:0] E_Instr,
    output reg [31:0] E_ext,
    output reg [31:0] E_rsData,
    output reg [31:0] E_rtData,
    output reg E_b_jump,
    output reg E_delay,
    output reg [4:0] E_ExcCode,
    output reg E_PipeCTRL
);

    always @(posedge clk) begin
        if (rst) begin
            E_PC <= 32'd0;
            E_Instr <= 32'd0;
            E_ext <= 32'd0;
            E_rsData <= 32'd0;
            E_rtData <= 32'd0;
            E_b_jump <= 1'b0;
            E_delay <= 1'b0;
            E_ExcCode <= 5'd0;
            E_PipeCTRL <= 1'b0;
        end else if (Req) begin
            E_PC <= 32'h0000_4180;
            E_Instr <= 32'd0;
            E_ext <= 32'd0;
            E_rsData <= 32'd0;
            E_rtData <= 32'd0;
            E_b_jump <= 1'b0;
            E_delay <= 1'b0;
            E_ExcCode <= 5'd0;
            E_PipeCTRL <= 1'b0;
        end else if (flush || stall) begin
            E_PC <= D_PC;
            E_Instr <= 32'd0;
            E_ext <= 32'd0;
            E_rsData <= 32'd0;
            E_rtData <= 32'd0;
            E_b_jump <= 1'b0;
            E_delay <= D_delay;
            E_ExcCode <= 5'd0;
            E_PipeCTRL <= 1'b0;
        end else if (We) begin
            E_PC <= D_PC;
            E_Instr <= D_Instr;
            E_ext <= D_ext;
            E_rsData <= D_rsData;
            E_rtData <= D_rtData;
            E_b_jump <= D_b_jump;
            E_delay <= D_delay;
            E_ExcCode <= D_ExcCode;
            E_PipeCTRL <= D_PipeCTRL;
        end
    end

endmodule
