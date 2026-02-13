`include "macro.v"

module EXT (
    input [1:0] EXTOp,

    input [15:0] in,

    output [31:0] out
);

    assign out =
        (EXTOp == `EXT_0) ? {{16{1'b0}},in} :
        (EXTOp == `EXT_1) ? {{16{1'b1}},in} :
        (EXTOp == `EXT_sign) ? {{16{in[15]}},in} :
        32'd0;

endmodule