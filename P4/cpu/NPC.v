`timescale 1ns / 1ps
`include "macro.v"

module NPC(
    input [31:0] PC,
    input [25:0] imm,
    input [31:0] RA,
    input newSign,
    input Zero,
    input [2:0] NPCOp,
    output [31:0] PC4,
    output [31:0] NPC
    );

    wire [25:0] imm26;
    wire [15:0] imm16;

    assign imm26 = imm;
    assign imm16 = imm[15:0];

    assign NPC = (NPCOp==`NPC_pc4) ? (PC + 4):
                 (NPCOp==`NPC_jal) ? {PC[31:28], imm26, 2'b00}:
                 (NPCOp==`NPC_jr) ? RA:
                 (NPCOp==`NPC_beq && Zero) ? (PC + 4 + {{14{imm16[15]}}, imm16, 2'b00}):
                 (PC + 4);
    
    assign PC4 = PC + 4;
    

endmodule
