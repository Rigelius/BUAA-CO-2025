`include "macro.v"

module NPC (
    input Req,
    input eret,
    input b_jump,
    input [2:0] NPCOp,
    input newSign,

    input [31:0] EPC,
    input [31:0] F_PC,
    input [31:0] D_PC,
    input [25:0] imm,
    input [31:0] rsData,
    input [31:0] rtData,

    output [31:0] NPC
);

    wire [25:0] imm26;
    wire [15:0] imm16;

    assign imm26 = imm;
    assign imm16 = imm[15:0];
    assign NPC =
        (Req) ? 32'h0000_4180:
        (eret) ? EPC :
        (NPCOp == `NPC_pc4) ? (F_PC + 4) :
        (NPCOp == `NPC_j_jal) ? {D_PC[31 : 28], imm26, 2'b00} :
        (NPCOp == `NPC_jr_jalr) ? rsData :
        (NPCOp == `NPC_b && b_jump) ? (D_PC + 4 + {{14{imm16[15]}}, imm16, 2'b00}) :
        (F_PC + 4);

endmodule