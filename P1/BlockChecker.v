`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    19:55:36 10/17/2025 
// Design Name: 
// Module Name:    BlockChecker 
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
module BlockChecker(
    input clk,
    input reset,
    input[7:0]in,
    output result
    );
    function[7:0]tolower(input [7:0]c);
        begin
            tolower=("A"<=c&&c<="Z")?c-"A"+"a":c;
        end
    endfunction

    function isalpha(input[7:0]c);
        begin
            isalpha=("a"<=c&&c<="z"||"A"<=c&&c<="Z")?1'b1:1'b0;
        end
    endfunction

    reg signed [31:0] d;//深度
    reg[7:0]c;
    reg[3:0]s;
    reg e;//表示是否为end
    reg valid_state;
    parameter s0=4'd0,s1=4'd1,s2=4'd2,s3=4'd3,s4=4'd4,s5=4'd5,s6=4'd6,s7=4'd7,s8=4'd8,sInit=4'd9;
    //总结：s0是读取到空白符（空格等）之后进入的初始状态，而sInit是读取到错误单词（不是begin或end）后进入的错误状态
    initial begin
        d<=0;
        s<=s0;
        e<=1'b1;
        valid_state <= 1'b1;
    end

    always @(posedge clk or posedge reset) begin
        if(reset)begin
            d<=0;
            s<=s0;
            e<=1'b1;
            valid_state <= 1'b1;
        end
        else begin
            c=tolower(in);
            case(s)
                sInit:s<=(!isalpha(c))?s0:sInit;
                s0:s<=(c=="b")?s1:
                    (c=="e")?s6:
                    (isalpha(c))?sInit:s0;
                s1:s<=(c=="e")?s2:(isalpha(c)) ? sInit : s0;
                s2:s<=(c=="g")?s3:(isalpha(c)) ? sInit : s0;
                s3:s<=(c=="i")?s4:(isalpha(c)) ? sInit : s0;
                s4:begin
                    if(c=="n")begin
                        d<=d+1;
                        s<=s5;
                        e<=1'b0;
                    end else begin
                        s<=(isalpha(c)) ? sInit : s0;
                    end
                end
                s5:begin
                    if(isalpha(c))begin
                        d<=d-1;
                        e<=1'b1;
                        s<=sInit;
                    end else begin
                        s<=s0;
                    end
                    
                end
                s6:s<=(c=="n")?s7:(isalpha(c)) ? sInit : s0;
                s7:begin
                    if(c=="d")begin
                        d<=d-1;
                        s<=s8;
                        e<=1'b1;
                    end else begin
                        s<=(isalpha(c)) ? sInit : s0;
                    end
                end
                s8:begin
                    if(isalpha(c))begin
                        d<=d+1;
                        e<=1'b0;
                        s<=sInit;
                    end else begin
                        if (d < 0) begin
                            valid_state <= 1'b0;
                        end
                        s<=s0;
                    end
                    
                end
                default:s<=s0;
            endcase
        end
    end
    
    assign result=(valid_state&&d==0)?1'b1:1'b0;

endmodule
