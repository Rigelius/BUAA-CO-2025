`include "macro.v"

module CMP (
    input [2:0] CMPOp,

    input [31:0] A,
    input [31:0] B,
    input [15:0] imm,

    output jump
);

    wire eq = (A == B);
    wire ne = (A != B);
    wire lez = ($signed(A) <= 0);
    wire gez = ($signed(A) >= 0);
    wire ltz = ($signed(A) < 0);
    wire gtz = ($signed(A) > 0);
    wire eqz = (A == 0);
    wire nez = (A != 0);

    assign jump =
        (CMPOp == `CMP_eq && eq) ? 1'b1 :
        (CMPOp == `CMP_ne && ne) ? 1'b1:
        (CMPOp == `CMP_ltz && ltz) ? 1'b1 :
        (CMPOp == `CMP_0) ? 1'b0:
        (CMPOp == `CMP_1) ? 1'b1:
        1'b0;

endmodule