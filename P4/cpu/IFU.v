`timescale 1ns / 1ps
`include "macro.v"
`define PC0 32'h0000_3000

module IFU(
    input [31:0] NPC,
    input clk,
    input rst,
    output reg [31:0] PC,
    output [31:0] Instr
    );

    reg [31:0] ROM [0:4095];

    initial begin
        $readmemh("code.txt",ROM);
        PC <= `PC0;
    end

    always @(posedge clk)begin
        if(rst)PC <= `PC0;
        else PC <= NPC;
    end

    assign Instr = ROM[(PC - `PC0)>>2];

endmodule
