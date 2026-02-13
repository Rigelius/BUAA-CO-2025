`include "macro.v"

module REG_D (
    input clk,
    input rst,
    input flush,
    input Wr,

    input [31:0] F_PC,
    input [31:0] F_Instr,

    output reg [31:0] D_PC,
    output reg [31:0] D_Instr
);

    always @(posedge clk) begin
        if (rst || flush) begin
            D_PC <= 32'd0;
            D_Instr <= 32'd0;
        end else if (Wr) begin
            D_PC <= F_PC;
            D_Instr <= F_Instr;
        end
    end

endmodule