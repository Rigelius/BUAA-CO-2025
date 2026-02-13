`timescale 1ns / 1ps
// `default_nettype none 

//---------CMPOp---------
`define CMP_eq 3'b000
`define CMP_ltz 3'b001
`define CMP_nop 3'b010

//---------NPCOp---------
`define NPC_pc4 3'b000
`define NPC_b 3'b001
`define NPC_j_jal 3'b010
`define NPC_jr_jalr 3'b011

//---------EXTOp---------
`define EXT_0 1'b0
`define EXT_sign 1'b1

//---------ALUOp---------
`define ALU_add 3'b000
`define ALU_sub 3'b001
`define ALU_or 3'b010
`define ALU_lui 3'b011

//---------ALUASel---------
`define A_rs 2'b00 
`define A_rt 2'b01

//---------ALUBSel---------
//rt指GRF.RD2，即rt寄存器值
`define B_rt 2'b00 
`define B_ext 2'b01

// //---------RFA3Sel---------
// `define A3_rd 2'b00
// `define A3_rt 2'b01
// `define A3_ra 2'b10

//---------DMOp---------
`define DM_w  3'b000
`define DM_b  3'b001
`define DM_h  3'b010
`define DM_bu 3'b011
`define DM_hu 3'b100

//---------WDSel---------
`define WD_aluc 2'b00
`define WD_dmrd 2'b01
`define WD_pc8 2'b10


