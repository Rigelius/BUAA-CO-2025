`include "macro.v"

module ALU (
    input [3:0] ALUOp,
    input ALUDMOv,
    input ALUAriOv,

    input [31:0] A,
    input [31:0] B,
    input [31:0] PC,

    output reg [31:0] C,
    output EXC_DMOv,
    output EXC_AriOv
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

    wire [32:0] ext_A = {A[31],A};
    wire [32:0] ext_B = {B[31],B};
    wire [32:0] ext_add = ext_A + ext_B;
    wire [32:0] ext_sub = ext_A - ext_B;
    
    assign EXC_DMOv = (ALUDMOv) && ((ALUOp == `ALU_add && ext_add[32] != ext_add[31]) || (ALUOp == `ALU_sub && ext_sub[32] != ext_sub[31]));
    assign EXC_AriOv = (ALUAriOv) && ((ALUOp == `ALU_add && ext_add[32] != ext_add[31]) || (ALUOp == `ALU_sub && ext_sub[32] != ext_sub[31]));

endmodule