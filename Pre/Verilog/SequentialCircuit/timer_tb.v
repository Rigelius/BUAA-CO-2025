`timescale 1ns / 1ps
////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date:   17:37:04 08/24/2025
// Design Name:   timer
// Module Name:   timer_tb
// Project Name:  SequentialCircuit
// Target Device:
// Tool versions:
// Description:
//
// Verilog Test Fixture created by ISE for module: timer
//
// Dependencies:
//
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
//
////////////////////////////////////////////////////////////////////////////////

module timer_tb;

    // Inputs
    reg clk;
    reg reset;
    reg on;
    reg off;
    reg ok;
    reg mode;
    reg [7:0] value;

    // Outputs
    wire [7:0] out;

    // Instantiate the Unit Under Test (UUT)
    timer uut (
        .clk(clk),
        .reset(reset),
        .on(on),
        .off(off),
        .ok(ok),
        .mode(mode),
        .value(value),
        .out(out)
    );

    // Clock generation (100MHz)
    always #5 clk = ~clk;

    initial begin
        // Initialize Inputs
        clk   = 0;
        reset = 1;
        on    = 0;
        off   = 0;
        ok    = 0;
        mode  = 0;
        value = 0;

        // Wait 10 ns for global reset to finish, then release reset
        #10;
        reset = 0;

        // Stimulus sequence
        #10;
        on = 1;

        #10;
        on = 0;

        #20;
        mode  = 0;
        ok    = 1;
        value = 2;

        #10;
        mode  = 0;
        ok    = 0;
        value = 0;

        #30;

        #105;
        // Add stimulus here

        $finish; // End the simulation
    end

endmodule