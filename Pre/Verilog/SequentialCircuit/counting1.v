`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    19:31:43 08/19/2025 
// Design Name: 
// Module Name:    counting 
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
`define S0 2'b00
`define S1 2'b01
`define S2 2'b10
`define S3 2'b11
module counting(
    input [1:0]num,
    input clk,
    output ans
    );
    reg [1:0]state ;
    initial begin
        state<=`S0;
    end

    always @(posedge clk) begin
        case(state)
        `S0:begin
            if(num==2'b01)state<=`S1;
            else state<=`S0;
        end
        `S1:begin
            if(num==2'b01)state<=`S1;
            else if(num==2'b10)state<=`S2;
            else state<=`S0;
        end
        `S2:begin
            if(num==2'b01)state<=`S1;
            else if(num==2'b10)state<=`S2;
            else if(num==2'b11)state<=`S3;
            else state<=`S0;
        end
        `S3:begin
            if(num==2'b01)state<=`S1;
            else if(num==2'b10)state<=`S0;
            else state<=`S3;
        end
        endcase
    end
    assign ans=(state==`S3)?1:0;

endmodule
