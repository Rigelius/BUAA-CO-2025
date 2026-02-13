`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    00:20:52 10/02/2025 
// Design Name: 
// Module Name:    roll 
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
module roll(
    input[31:0]a,
    output reg [31:0] out
    );
    reg[3:0]b[0:7];
    // reg[3:0]t;
    // reg[3:0]mod;
    integer i,j,t,mod;
    always @(*) begin
        mod=16;
        for(i=0;i<=7;i=i+1)begin
            b[i]=a[4*i+:4];
        end
        for(i=7;i>=0;i=i-1)begin
            t=0;
            for(j=0;j<=i;j=j+1)begin
                t=t+b[j];
            end
            b[i]=t%mod;
        end
        out={b[7],b[6],b[5],b[4],b[3],b[2],b[1],b[0]};
    end


endmodule
