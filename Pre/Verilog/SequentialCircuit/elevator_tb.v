`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer:
//
// Create Date:   19:19:51 08/20/2025
// Design Name:   elevator
// Module Name:   elevator_tb
// Project Name:  SequentialCircuit
// Target Device:  
// Tool versions:  
// Description: 
//
// Verilog Test Fixture created by ISE for module: elevator
//
// Dependencies:
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
////////////////////////////////////////////////////////////////////////////////

module elevator_tb;

    // Inputs
    reg [2:0] from;
    reg clk;
    reg reset;

    // Outputs
    wire out;

    // Instantiate the Unit Under Test (UUT)
    elevator uut (
        .from(from), 
        .clk(clk), 
        .reset(reset), 
        .out(out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        from = 0;
        reset = 1;

        #10;
        reset = 0;

        #20;
        from = 1;

        #10;
        from = 0;

        #60;
        from = 5;

        #10;
        from = 0;
        
        #40;
        
        $finish;
    end
      
endmodule