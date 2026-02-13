`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer:
//
// Create Date:   00:50:39 10/02/2025
// Design Name:   roll
// Module Name:   roll_tb
// Project Name:  SequentialCircuit
// Target Device:  
// Tool versions:  
// Description: 
//
// Verilog Test Fixture created by ISE for module: roll
//
// Dependencies:
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
////////////////////////////////////////////////////////////////////////////////

module roll_tb;

	// Inputs
	reg [31:0] a;

	// Outputs
	wire [31:0] out;

	// Instantiate the Unit Under Test (UUT)
	roll uut (
		.a(a), 
		.out(out)
	);

	initial begin
		// Initialize Inputs
		a = 32'h11111111;

		// Wait 100 ns for global reset to finish
		#100;
        a = 32'h87654321;
		// Add stimulus here
		$finish;

	end
      
endmodule

