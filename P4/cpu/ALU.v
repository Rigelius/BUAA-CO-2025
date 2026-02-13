`timescale 1ns / 1ps
`include "macro.v"

module ALU(
    input [31:0] A,
    input [31:0] B,
    input [31:0] PC,
    input [2:0] ALUOp,
    output reg [31:0] C,
    output Zero,
    output newSign
    );

    // wire signed [31:0] As = $signed(A);
    // wire signed [31:0] Bs = $signed(B);

    always @(*) begin
        case(ALUOp)
            `ALU_add:C=A+B;
            `ALU_sub:C=A-B;
            `ALU_or:C=A|B;
            `ALU_lui:C=B<<16;
            default:C=0;
        endcase
    end
    
    assign Zero = (A==B);
    assign newSign = 0;

endmodule
