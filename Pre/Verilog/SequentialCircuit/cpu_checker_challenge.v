`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    20:52:35 08/22/2025 
// Design Name: 
// Module Name:    cpu_checker 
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
`define s0 4'b0000
`define s1 4'b0001
`define s2 4'b0010
`define s3 4'b0011
`define s4 4'b0100
`define s5 4'b0101
`define s51 4'b0110
`define s6 4'b0111
`define s61 4'b1000
`define s7 4'b1001
`define s8 4'b1010
`define s9 4'b1011
`define s10 4'b1100
`define sInit 4'b1101

`define ERR 2'b00
`define ANS1 2'b01
`define ANS2 2'b10
`define NORM 2'b11
`define ONE 1'b1
`define ZERO 1'b0
module cpu_checker(
    input clk,
    input reset,
    input[7:0]char,
    input[15:0]freq,
    output[1:0]format_type,
    output[3:0]error_code
    );
    function reg isdigit(input [7:0] c);
        begin
            if("0"<=c&&c<="9")isdigit=1'b1;
            else isdigit=1'b0;
        end
    endfunction

    function reg ishex(input [7:0] c);
        begin
            if("0"<=c&&c<="9"||"a"<=c&&c<="f")ishex=1'b1;
            else ishex=1'b0;
        end
    endfunction

    function reg check(input [31:0] data);
        begin
            if(32'd1<=data&&data<=32'd4)check=1'b1;
            else check=1'b0;
        end
    endfunction

    function [31:0]addDec(input[31:0]num,input [7:0]a);
        begin
            addDec=(num<<3)+(num<<1)+a-"0";
        end
    endfunction

    function [31:0]addHex(input[31:0]num,input [7:0]a);
        begin
            if("0"<=a&&a<="9")
                addHex=(num<<4)+a-"0";
            else if("a"<=a&&a<="f")
                addHex=(num<<4)+a-"a"+10;
        end
    endfunction

    reg[3:0]s;
    reg[1:0]ans;//先将结果保存到ans中
    reg[31:0]bit1,bit3,bit6,bit61,bit9;
    reg[31:0]time0,pc,addr,grf;

    initial begin
        s<=`sInit;
        bit1<=0;
        bit3<=0;
        bit6<=0;
        bit61<=0;
        bit9<=0;
        ans<=`NORM;
        time0<=0;
        pc<=0;
        addr<=0;
        grf<=0;
    end
    always @(posedge clk) begin
        if(reset)begin
            s<=`sInit;
            bit1<=0;
            bit3<=0;
            bit6<=0;
            bit61<=0;
            bit9<=0;
            ans<=`NORM;
            time0<=0;
            pc<=0;
            addr<=0;
            grf<=0;
        end

        case(s)
        `sInit:begin
            if(char=="^")begin
                s<=`s0;
                bit1<=0;
                bit3<=0;
                bit6<=0;
                bit61<=0;
                bit9<=0;
                ans<=`NORM;
                time0<=0;
                pc<=0;
                addr<=0;
                grf<=0;
            end
            else s<=`sInit;
        end
        `s0 :begin//开始检测了
            if(isdigit(char))begin
                s<=`s1;
                bit1<=bit1+1;
                time0<=addDec(time0,char);
                // time0<=(time0<<3)+(time0<<1)+char;
            end
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s1 :begin
            if(isdigit(char))begin
                bit1<=bit1+1;
                time0<=addDec(time0,char);
                // time0<=(time0<<3)+(time0<<1)+char;
            end
            else if(char=="@")begin
                if(!check(bit1))begin
                    s<=`sInit;
                    ans<=`ERR;
                end
                else s<=`s2;
            end
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s2 :begin
            if(ishex(char))begin
                s<=`s3;
                bit3<=bit3+1;
                pc<=addHex(pc,char);
                // pc<=(pc<<3)+(pc<<1)+char;
            end
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s3 :begin
            if(ishex(char))begin
                bit3<=bit3+1;
                pc<=addHex(pc,char);
                // pc<=(pc<<3)+(pc<<1)+char;
            end
            else if(char==":")begin
                if(bit3!=8)begin
                    s<=`sInit;
                    ans<=`ERR;
                end
                else s<=`s4;
            end
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s4 :begin
            if(char==" ")s<=`s4;
            else if(char=="$")begin
                s<=`s5;
                ans<=`ANS1;
            end
            else if(char==8'd42)begin
                s<=`s51;
                ans<=`ANS2;
            end
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s5 :begin
            if(isdigit(char))begin
                s<=`s6;
                bit6<=bit6+1;
                grf<=addDec(grf,char);
                // grf<=(grf<<3)+(grf<<1)+char;
            end
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s51:begin
            if(ishex(char))begin
                s<=`s61;
                bit61<=bit61+1;
                addr<=addHex(addr,char);
                // addr<=(addr<<3)+(addr<<1)+char;
            end
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s6 :begin
            if(isdigit(char))begin
                bit6<=bit6+1;
                grf<=addDec(grf,char);
                // grf<=(grf<<3)+(grf<<1)+char;
            end
            else if(char=="<")begin
                if(!check(bit6))begin
                    s<=`sInit;
                    ans<=`ERR;
                end
                else s<=`s7;
            end
            else if(char==" ")s<=`s6;
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s61:begin
            if(ishex(char))begin
                bit61<=bit61+1;
                addr<=addHex(addr,char);
                // addr<=(addr<<3)+(addr<<1)+char;
            end
            else if(char=="<")begin
                if(bit61!=8)begin
                    s<=`sInit;
                    ans<=`ERR;
                end
                else s<=`s7;
            end
            else if(char==" ")s<=`s61;
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s7 :begin
            if(char=="=")s<=`s8;
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s8 :begin
            if(char==" ")s<=`s8;
            else if(ishex(char))begin
                s<=`s9;
                bit9<=bit9+1;
            end
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s9 :begin
            if(ishex(char))bit9<=bit9+1;
            else if(char=="#")begin
                if(bit9!=8)begin
                    s<=`sInit;
                    ans<=`ERR;
                end
                else s<=`s10;
            end
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
        `s10:begin
            if(char=="^")begin
                s<=`s0;
                bit1<=0;
                bit3<=0;
                bit6<=0;
                bit61<=0;
                bit9<=0;
                ans<=`NORM;
                time0<=0;
                pc<=0;
                addr<=0;
                grf<=0;
            end
            else begin
                s<=`sInit;
                ans<=`ERR;
            end
        end
    endcase
    end


    assign format_type=(ans==`ANS1&&s==`s10)?`ANS1:
                    (ans==`ANS2&&s==`s10)?`ANS2:
                    `ERR;
    assign error_code[0]=(format_type==`ERR)?`ZERO:
                        (time0&((freq>>1)-1))?`ONE:`ZERO;
    assign error_code[1]=(format_type==`ERR)?`ZERO:
                        ((32'h00003000<=pc) && (pc<=32'h00004fff )&& ((pc&3)==0))?`ZERO:`ONE;
    assign error_code[2]=(format_type==`ERR)?`ZERO:
                        (32'h00000000<=addr &&addr <=32'h00002fff && ((addr&3)==0))?`ZERO:`ONE;
    assign error_code[3]=(format_type==`ERR)?`ZERO:
                        (0<=grf&&grf<=31)?`ZERO:`ONE;

endmodule
