`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    12:52:35 08/22/2025 
// Design Name: 
// Module Name:    counter 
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
module code(
    input Clk,
    input Reset,
    input Slt,
    input En,
    output reg[63:0]Output0,
    output reg[63:0]Output1
    );
    reg[63:0]t0,t1;
    
    initial begin
        t0<=0;
        t1<=0;
        Output0<=0;
        Output1<=0;
    end

    always @(posedge Clk) begin
        if(Reset)begin
            t0<=0;
            t1<=0;
            Output0<=0;
            Output1<=0;
        end
        else if(En) begin
            if(Slt)begin
                t1=t1+1;
                if(t1==4)begin
                    Output1<=Output1+1;
                    t1<=0;
                end
            end
            else begin
                t0=t0+1;
                if(t0==1)begin
                    Output0<=Output0+1;
                    t0<=0;
                end
            end
        end
    end

endmodule
