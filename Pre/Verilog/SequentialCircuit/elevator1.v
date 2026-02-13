`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    18:02:18 08/20/2025 
// Design Name: 
// Module Name:    elevator 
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
module elevator(
    input [2:0]from,
    input clk,
    input reset,
    output out
);
    reg [2:0]floor;//电梯楼层
    reg dir;//运行方向,0为向上,1为向下
    reg [2:0]yu;//未完成的乘客请求
    always @(posedge clk)begin
        if(reset)begin
            floor<=1;
            dir<=0;
            yu<=0;
        end
        else begin
            if(!from&&!yu)begin//没有乘客请求
                if(floor==3'b001&&dir)dir=0;
                else if(floor==3'b111&&!dir)dir=1;

                if(dir)floor<=floor-1;
                else floor<=floor+1;
            end
            else begin//有乘客请求
                if(from)yu=from;//有新到来的乘客请求
                if(floor!=yu)begin
                    if(yu>floor)dir=0;
                    else dir=1;

                    if(dir)floor<=floor-1;
                    else floor<=floor+1;
                end
                else begin
                    yu<=0;
                end
            end
        end
    end
    assign out=(floor==yu||floor==from)?1:0;
    
endmodule
