`include "macro.v"

module GRF (
    input clk,
    input rst,
    input newSign,

    input [ 4:0] A1,
    input [ 4:0] A2,
    input [ 4:0] A3,
    input [31:0] WD,
    input [31:0] PC,

    output [31:0] RD1,
    output [31:0] RD2
);

    reg [31:0] GPR[0:31];
    reg [31:0] WData;
    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            GPR[i] <= 32'd0;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1) begin
                GPR[i] <= 32'd0;
            end
        end else begin
            WData =
                (A3 != 5'd0) ? WD :
                32'd0;
            GPR[A3] <= WData;
            if (A3 != 5'd0) $display("%d@%h: $%d <= %h", $time, PC, A3, WData);
        end
    end

    assign RD1 =
        (A1 == 5'd0) ? 32'd0 :
        (A1 == A3 && A1 != 5'd0) ? WD :
        GPR[A1];

    assign RD2 =
        (A2 == 5'd0) ? 32'd0 :
        (A2 == A3 && A2 != 5'd0) ? WD :
        GPR[A2];
endmodule
