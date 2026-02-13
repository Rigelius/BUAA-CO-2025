`timescale 1ns / 1ps

module mips_tb;

    reg clk;
    reg reset;

    mips uut (
        .clk(clk), 
        .reset(reset)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        reset = 1; 
        #20; 
        reset = 0; 
        #100000;
        $finish;
    end
    
endmodule