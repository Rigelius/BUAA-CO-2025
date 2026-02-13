`include "macro.v"

module REG_D (
    input clk,
    input rst,
    input flush,
    input We,
    input Req,

    input [31:0] F_PC,
    input [31:0] F_Instr,
    input F_delay,
    input [4:0] F_ExcCode,

    output reg [31:0] D_PC,
    output reg [31:0] D_Instr,
    output reg D_delay,
    output reg [4:0] D_ExcCode
);

    always @(posedge clk) begin
        if (rst) begin
            D_PC <= 32'd0;
            D_Instr <= 32'd0;
            D_delay <= 1'b0;
            D_ExcCode <= 5'd0;
        end else if (flush || Req) begin
            D_PC <=
                Req ? 32'h0000_4180 :
                F_PC;
            D_Instr <= 32'd0;
            D_delay <=
                Req ? 1'b0 :
                F_delay;
            D_ExcCode <= 5'd0;
        end else if (We) begin
            D_PC <= F_PC;
            D_Instr <= F_Instr;
            D_delay <= F_delay;
            D_ExcCode <= F_ExcCode;
        end
    end

endmodule
