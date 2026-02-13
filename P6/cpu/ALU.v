`include "macro.v"

module ALU (
    input [3:0] ALUOp,

    input [31:0] A,
    input [31:0] B,
    input [31:0] PC,

    output reg [31:0] C
);

    wire signed [31:0] sA = $signed(A);
    wire signed [31:0] sB = $signed(B);

    always @(*) begin
        case (ALUOp)
            `ALU_add:  C = A + B;
            `ALU_sub:  C = A - B;
            `ALU_or:   C = A | B;
            `ALU_lui:  C = B << 16;
            `ALU_and:  C = A & B;
            `ALU_slt:  C = (sA < sB);
            `ALU_sltu: C = (A < B);

            default: C = 32'd0;
        endcase
    end

endmodule