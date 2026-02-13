`include "macro.v"

module REG_W (
    input clk,
    input rst,
    input flush,
    input We,
    input Req,

    input [31:0] M_PC,
    input [31:0] M_Instr,
    input [4:0] M_RFA3,
    input [31:0] M_RFWD,
    input [31:0] M_CP0Out,
    input M_PipeCTRL,

    output reg [31:0] W_PC,
    output reg [31:0] W_Instr,
    output reg [4:0] W_RFA3,
    output reg [31:0] W_RFWD,
    output reg [31:0] W_CP0Out,
    output reg W_PipeCTRL
);

    always @(posedge clk) begin
        if (rst) begin
            W_PC <= 32'd0;
            W_Instr <= 32'd0;
            W_RFA3 <= 5'd0;
            W_RFWD <= 32'd0;
            W_CP0Out <= 32'd0;
            W_PipeCTRL <= 1'b0;
        end
        else if (flush || Req) begin
            W_PC <=
                Req ? 32'h0000_4180 :
                32'd0;
            W_Instr <= 32'd0;
            W_RFA3 <= 5'd0;
            W_RFWD <= 32'd0;
            W_CP0Out <= 32'd0;
            W_PipeCTRL <= 1'b0;
        end else if (We) begin
            W_PC <= M_PC;
            W_Instr <= M_Instr;
            W_RFA3 <= M_RFA3;
            W_RFWD <= M_RFWD;
            W_CP0Out <= M_CP0Out;
            W_PipeCTRL <= M_PipeCTRL;
        end
    end

endmodule
