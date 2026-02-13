`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:19:07 08/22/2025 
// Design Name: 
// Module Name:    id_fsm 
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
`define s0 2'b00
`define s1 2'b01
`define s2 2'b10
module id_fsm(
    input[7:0]char,
    input clk,
    output out
    );
    reg[1:0]s;
    reg[1:0]c;
    initial begin
        s<=`s0;
        c<=`s0;
    end
    always @(posedge clk) begin
        if("a"<=char&&char<="z"||"A"<=char&&char<="Z")c=`s0;
        else if("0"<=char&&char<="9")c=`s1;
        else c=`s2;
        case(s)
            `s0:begin
                if(c==`s0)s<=`s1;
                else s<=`s0;
            end
            `s1:begin
                if(c==`s0)s<=`s1;
                else if(c==`s1)s<=`s2;
                else s<=`s0;
            end
            `s2:begin
                if(c==`s0)s<=`s1;
                else if(c==`s1)s<=`s2;
                else s<=`s0;
            end
        endcase
    end
    assign out=(s==`s2)?1:0;


endmodule
