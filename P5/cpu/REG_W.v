`include "macro.v"

module REG_W (
    input clk,
    input rst,
    input flush,
    input Wr,

    input [31:0] M_PC,
    input [31:0] M_Instr,
    input [31:0] M_ALUC,
    input [31:0] M_DMRD,
    input [31:0] M_rsData,
    input [31:0] M_rtData,
    input M_b_jump,
    input M_PipeCTRL,

    output reg [31:0] W_PC,
    output reg [31:0] W_Instr,
    output reg [31:0] W_ALUC,
    output reg [31:0] W_DMRD,
    output reg [31:0] W_rsData,
    output reg [31:0] W_rtData,
    output reg W_b_jump,
    output reg W_PipeCTRL
);

    always @(posedge clk) begin
        if (rst || flush) begin
            W_PC <= 32'd0;
            W_Instr <= 32'd0;
            W_ALUC <= 32'd0;
            W_DMRD <= 32'd0;
            W_rsData <= 32'd0;
            W_rtData <= 32'd0;
            W_b_jump <= 1'd0;
            W_PipeCTRL <= 1'b0;
        end else if (Wr) begin
            W_PC <= M_PC;
            W_Instr <= M_Instr;
            W_ALUC <= M_ALUC;
            W_DMRD <= M_DMRD;
            W_rsData <= M_rsData;
            W_rtData <= M_rtData;
            W_b_jump <= M_b_jump;
            W_PipeCTRL <= M_PipeCTRL;
        end
    end

endmodule
