`include "macro.v"

module REG_W (
    input clk,
    input rst,
    input flush,
    input Wr,

    input [31:0] M_PC,
    input [31:0] M_Instr,
    input [4:0] M_RFA3,
    input [31:0] M_RFWD,
    input M_PipeCTRL,

    output reg [31:0] W_PC,
    output reg [31:0] W_Instr,
    output reg [4:0] W_RFA3,
    output reg [31:0] W_RFWD,
    output reg W_PipeCTRL
);

    always @(posedge clk) begin
        if (rst || flush) begin
            W_PC <= 32'd0;
            W_Instr <= 32'd0;
            W_RFA3 <= 5'd0;
            W_RFWD <= 32'd0;
            W_PipeCTRL <= 1'b0;
        end else if (Wr) begin
            W_PC <= M_PC;
            W_Instr <= M_Instr;
            W_RFA3 <= M_RFA3;
            W_RFWD <= M_RFWD;
            W_PipeCTRL <= M_PipeCTRL;
        end
    end

endmodule