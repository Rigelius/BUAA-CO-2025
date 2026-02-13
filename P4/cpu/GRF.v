`timescale 1ns / 1ps
`include "macro.v"

module GRF(
    input [4:0] A1,
    input [4:0] A2,
    input [4:0] A3,
    input [31:0] WD,
    input [31:0] PC,
    input newSign,
    input RFWr,
    input clk,
    input rst,
    output [31:0] RD1,
    output [31:0] RD2
    );

    reg [31:0] GPR [0:31];
    reg [31:0] WData;
    integer i;

    initial begin
        for(i=0;i<32;i=i+1)begin
            GPR[i] <= 32'd0;
        end
    end

    always @(posedge clk)begin
        if(rst)begin
            for(i=0;i<32;i=i+1)begin
                GPR[i] <= 32'd0;
            end
        end else if(RFWr)begin
            WData = (A3!=5'd0) ? WD : 32'd0;
            GPR[A3] <= WData;
            $display("@%h: $%d <= %h", PC, A3, WData);
        end
    end

    assign RD1 = GPR[A1];
    assign RD2 = GPR[A2];

endmodule
