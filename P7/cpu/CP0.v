`include "macro.v"
// verilog_format: off
`define IM SR[15:10] //6位中断屏蔽位，置1为允许中断
`define EXL SR[1]     //异常级，置0为允许中断
`define IE SR[0]     //全局中断使能，置1为允许中断

`define BD Cause[31]   //延迟槽标志
`define IP Cause[15:10]//6位待决中断位，置1为有中断
`define ExcCode Cause[6:2]  //异常码

module CP0 (
    input clk,              //时钟信号    
    input rst,              //复位信号
    input We,               //写使能信号 
    input EXLClr,           //EXL的清空信号
    input delay,            //是否处于延迟槽

    input [ 4:0] A1,        //CP0读地址    
    input [ 4:0] A2,        //CP0写地址     
    input [31:0] Din,       //CP0写数据 
    input [31:0] PC,        //受害PC        
    input [ 4:0] ExcCodeIn, //中断/异常类型
    input [ 5:0] HWInt,     //6个外部中断          

    output        Req,      //中断/异常请求  
    output        IntResp,  //中断应答   
    output [31:0] EPCOut,   //EPC输出             
    output [31:0] DOut      //CP0读数据           
);
// verilog_format: on
    reg [31:0] SR, Cause, EPC, PRId;

    // 关键修复：在EXLClr（eret执行）的周期内屏蔽新的请求
    wire ExcReq = !`EXL && (|ExcCodeIn) && !EXLClr;
    wire IntReq = !`EXL && `IE && (|(HWInt & `IM)) && !EXLClr;
    assign Req = ExcReq || IntReq;
    assign IntResp = !`EXL && `IE && (HWInt[2] & SR[12]);

    wire [31:0] tmp_EPC =
        (Req) ? (delay ? (PC - 4) : PC) :
        EPC;

    always @(posedge clk) begin
        if (rst) begin
            SR <= 32'd0;
            Cause <= 32'd0;
            EPC <= 32'd0;
            PRId <= 32'h2006_0220;
        end else begin
            if (EXLClr) `EXL <= 1'b0;
            if (Req) begin `ExcCode <=
                IntReq ? 5'd0 :
                ExcCodeIn; `EXL <= 1'b1;
                EPC <= tmp_EPC;
                `BD <= delay;
            end else if (We) begin
                if (A2 == 5'd12) SR <= Din;
                else if (A2 == 5'd14) EPC <= Din;
            end
            `IP <= HWInt;
        end
    end

    assign EPCOut = EPC;//之前是tmp_EPC

    assign DOut =
        (A1 == 5'd12) ? SR:
        (A1 == 5'd13) ? Cause:
        (A1 == 5'd14) ? EPCOut:
        (A1 == 5'd15) ? PRId:
        32'd0;

endmodule
