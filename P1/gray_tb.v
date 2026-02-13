`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer:
//
// Create Date:   13:41:31 10/14/2025
// Design Name:   gray
// Module Name:   gray_tb
// Project Name:  P1
// Target Device:  
// Tool versions:  
// Description: 
//
// Verilog Test Fixture created by ISE for module: gray
//
// Dependencies:
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
////////////////////////////////////////////////////////////////////////////////

module tb_P1_L0_gray();

    reg Clk;
    reg Reset;
    reg En;

    wire [2:0] Output;
    wire       Overflow;

    gray uut (
        .Clk(Clk),
        .Reset(Reset),
        .En(En),
        .Output(Output),
        .Overflow(Overflow)
    );

    initial Clk = 0;
    always #5 Clk = ~Clk;

    initial begin
        Reset = 1;
        En    = 0;

        #100;
        En = 1;

        #20;
        Reset = 1;
        #10;
        Reset = 0;

        #100;
        Reset = 1;
        #30;
        $finish;
    end

endmodule

