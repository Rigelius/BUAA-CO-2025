`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    16:55:26 08/24/2025 
// Design Name: 
// Module Name:    timer 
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
`define s00 3'b000
`define s001 3'b001
`define s002 3'b010
`define s01 3'b011
`define s011 3'b100
`define s10 3'b101

`define OFF 8'b11111111
`define ZERO 8'b0
//教训：同步复位和异步复位一定要区分清楚
module timer(
    input clk,
    input reset,
    input on,           //开机信号
    input off,          //关机信号
    input ok,           //确定信号
    input mode,         //模式信号
    input [7:0] value,  //初值信号
    output [7:0] out
    );
    reg[2:0]s;
    reg m;
    reg[7:0]n;
    reg[7:0]cnt;

    initial begin
        s<=`s00;
        cnt<=`OFF;
        m<=0;
        n<=`ZERO;
    end

    always @(posedge clk or posedge reset) begin
        if(reset)begin
            s<=`s00;
            cnt<=`OFF;
            m<=0;
            n<=`ZERO;
        end
        else begin
            case(s)
            `s00:begin
                cnt<=`OFF;
                if(on)begin
                    s<=`s001;
                end
            end
            `s001:begin
                cnt<=`OFF;
                s<=`s002;
            end
            `s002:begin
                if(off)begin
                    s<=`s00;
                    cnt<=`OFF;
                end
                else begin
                    s<=`s01;
                    cnt<=`ZERO;
                end
            end
            `s01:begin
                if(off)begin
                    s<=`s00;
                    cnt<=`OFF;
                end
                else if(ok)begin
                    m<=mode;
                    n<=value;
                    s<=`s011;
                    cnt<=`ZERO;
                end
                else begin
                    cnt<=`ZERO;
                end
            end
            `s011:begin
                if(off)begin
                    s<=`s00;
                    cnt<=`OFF;
                end
                else begin
                    s<=`s10;
                    cnt<=n;
                end
            end
            `s10: begin
                if(off)begin
                    s<=`s00;
                    cnt<=`OFF;
                end
                else if(cnt > 0)begin
                    cnt<=cnt - 1;
                end
                else begin
                    if(m == 1)begin
                        cnt<=n;
                    end
                    else begin
                        s<=`s00;
                        cnt<=`OFF;
                    end
                end
            end
            default:begin
                s<=`s00;
                cnt<=`OFF;
            end
            endcase
        end
    end
    assign out=(s==`s10)?cnt:(s==`s01||s==`s011)?`ZERO:`OFF;

endmodule