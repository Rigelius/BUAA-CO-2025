`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:44:51 10/14/2025 
// Design Name: 
// Module Name:    gray 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module gray(
    input Clk,
    input Reset,
    input En,
    output reg[2:0]Output,
    output reg Overflow
    );
    reg[2:0]s;

    initial begin
        s<=3'b0;
        Overflow<=1'b0;
    end


    always @(posedge Clk)begin
        if(Reset)begin
            s<=3'b0;
            Overflow<=1'b0;
        end
        else if(En)begin
            s=s+3'b1;
            if(s==3'b0)Overflow<=1'b1;
        end
    end
    always @(*)begin
        Output=s^(s>>1);
    end


endmodule
