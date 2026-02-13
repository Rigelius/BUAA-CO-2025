`include "macro.v"

module ALU (
    input [2:0] ALUOp,

    input [31:0] A,
    input [31:0] B,
    input [31:0] PC,

    output reg [31:0] C
);

    // wire signed [31:0] As = $signed(A);
    // wire signed [31:0] Bs = $signed(B);

    always @(*) begin
        case (ALUOp)
            `ALU_add: C = A + B;
            `ALU_sub: C = A - B;
            `ALU_or:  C = A | B;
            `ALU_lui: C = B << 16;

            default: C = 32'd0;
        endcase
    end

endmodule
