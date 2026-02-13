`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer:
//
// Create Date:   16:33:47 08/22/2025
// Design Name:   id_fsm
// Module Name:   id_fsm_tb
// Project Name:  SequentialCircuit
// Target Device:  
// Tool versions:  
// Description: 
//
// Verilog Test Fixture created by ISE for module: id_fsm
//
// Dependencies:
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
////////////////////////////////////////////////////////////////////////////////

module id_fsm_tb;

	// Inputs
	reg [7:0] char;
	reg clk;

	// Outputs
	wire out;

	// Instantiate the Unit Under Test (UUT)
	id_fsm uut (
		.char(char), 
		.clk(clk), 
		.out(out)
	);
	always #5 clk=~clk;
	initial begin
		// Initialize Inputs
		char = "_";
		clk = 0;

		// Wait 100 ns for global reset to finish
		#100;
		
		char="a";
		#10;
		char="b";
		#10;

		char="c";
		#10;

		char="d";
		#10;

		char="1";
		#10;
		char="2";
		#10;

		char="3";
		#10;
		char="4";
		#10;
		char="/";
		#30;
		$finish;
        
		// Add stimulus here

	end
      
endmodule

