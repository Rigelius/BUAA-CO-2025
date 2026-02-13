`timescale 1ns / 1ps

module tb_fatal_error;
    // Inputs & Outputs
    reg clk, reset;
    reg [7:0] in;
    wire result;

    // UUT
    BlockChecker uut ( .clk(clk), .reset(reset), .in(in), .result(result) );

    // Clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Stimulus
    initial begin
        $display("--- Test 1: Fatal Error Latching with 'end begin' ---");
        // 1. Reset
        in = 0; reset = 1; #15; reset = 0;
        @(posedge clk);

        // 2. Send "end "
        in = "e"; @(posedge clk); 
        in = "n"; @(posedge clk); 
        in = "d"; @(posedge clk);
        in = " "; @(posedge clk);
        $display("At time %t, after 'end', d=%0d, result=%b (Expected: 0 and should stay 0)", $time, uut.d, result);

        // 3. Send "begin "
        in = "b"; @(posedge clk); 
        in = "e"; @(posedge clk); 
        in = "g"; @(posedge clk);
        in = "i"; @(posedge clk); 
        in = "n"; @(posedge clk);
        in = " "; @(posedge clk);
        
        #1;
        $display("At time %t, after 'begin', d=%0d, result=%b (BUG! Should be 0!)", $time, uut.d, result);
        
        #50;
        $finish;
    end
endmodule