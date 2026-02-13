`include "macro.v"
`define PC0 32'h0000_3000

module PC (
    input clk,
    input rst,
    input PCWe,
    input Req,

    input [31:0] NPC,

    output reg [31:0] PC
);

    always @(posedge clk) begin
        if (rst) PC <= `PC0;
        else if (PCWe || Req) PC <= NPC;
    end

endmodule
