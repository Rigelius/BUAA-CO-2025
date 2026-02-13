`timescale 1ns / 1ps
`include "macro.v"

module DM(
    input [31:0] Addr,
    input [31:0] WD,
    input [31:0] PC,
    input DMWr,
    input clk,
    input rst,
    output [31:0] RD
    );

    reg [31:0] mem[0:3071];
    integer i;
    initial begin
        for(i=0;i<1024;i=i+1)begin
            mem[i]<=32'd0;
        end
    end

    always @(posedge clk)begin
        if(rst)begin
            for(i=0;i<3072;i=i+1)begin
                mem[i]<=32'd0;
            end
        end else if(DMWr)begin
            mem[Addr[13:2]]<=WD;
            $display("@%h: *%h <= %h", PC, Addr, WD);
        end
    end

    assign RD = mem[Addr[13:2]];

endmodule
