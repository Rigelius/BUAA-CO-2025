`include "macro.v"

module MDU (
    input clk,
    input rst,
    input Req,
    input [3:0] MDUOp,
    input start,

    input [31:0] A,
    input [31:0] B,

    output reg busy,
    output reg [31:0] HI,
    output reg [31:0] LO
);

    wire signed [31:0] sA = $signed(A);
    wire signed [31:0] sB = $signed(B);
    wire [63:0] A64 = {32'b0, A};
    wire [63:0] B64 = {32'b0, B};
    wire signed [63:0] sA64 = $signed({{32{A[31]}}, A});
    wire signed [63:0] sB64 = $signed({{32{B[31]}}, B});
    reg [31:0] tmp_HI, tmp_LO, cycle;

    always @(posedge clk) begin
        if (rst) begin
            HI <= 32'd0;
            LO <= 32'd0;
            cycle <= 0;
            busy <= 1'b0;
        end else begin
            if (cycle == 0) begin
                if (start && !Req) begin
                    busy <= 1'b1;
                    case (MDUOp)
                        `MDU_mult: begin
                            {tmp_HI, tmp_LO} <= sA64 * sB64;
                            cycle <= 5;
                        end
                        `MDU_multu: begin
                            {tmp_HI, tmp_LO} <= A64 * B64;
                            cycle <= 5;
                        end
                        `MDU_div: begin
                            tmp_LO <= sA / sB;
                            tmp_HI <= sA % sB;
                            cycle  <= 10;
                        end
                        `MDU_divu: begin
                            tmp_LO <= A / B;
                            tmp_HI <= A % B;
                            cycle  <= 10;
                        end
                    endcase
                end else if(!Req) begin
                    if (MDUOp == `MDU_mthi && !Req) HI <= A;
                    else if (MDUOp == `MDU_mtlo && !Req) LO <= A;
                end
            end else if (cycle == 1) begin
                HI <= tmp_HI;
                LO <= tmp_LO;
                cycle <= 0;
                busy <= 1'b0;
            end else begin
                cycle <= cycle - 1;
            end
        end
    end

endmodule