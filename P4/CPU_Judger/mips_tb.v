`timescale 1ns / 1ps

module mips_tb;

    reg clk;
    reg reset;

    mips uut (
        .clk(clk), 
        .reset(reset)
    );

    initial clk = 0;
    always #0.15 clk = ~clk;

    initial begin
        reset = 1;
        #1;
        reset = 0;
        #3000;
        $finish;
    end
    
endmodule