`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    17:09:01 10/14/2025 
// Design Name: 
// Module Name:    expr 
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
module expr(
    input clk,
    input clr,
    input[7:0]in,
    output reg out
    );


    function isdigit(input[7:0]char);
        begin
        isdigit=(8'h30<=char&&char<=8'h39);
        end
    endfunction
    reg[1:0]s;
    parameter s0 = 0,s1=1,s2=2;
    initial begin
        s<=s0;
    end
    always @(posedge clk or posedge clr) begin
        if(clr)begin
            s<=s0;
            out<=1'b0;
        end
        else begin
            case(s)
                s0:begin
                    s<=isdigit(in)?s1:s0;
                    out<=isdigit(in)?1'b1:1'b0;
                end
                s1:begin
                    s<=isdigit(in)?s1:s2;
                    out<=1'b0;
                end
                s2:begin
                    s<=isdigit(in)?s1:s0;
                    out<=isdigit(in)?1'b1:1'b0;
                end
                default:begin
                    s<=s0;
                    out<=1'b0;
                end
            endcase
        end
        
    end

endmodule
