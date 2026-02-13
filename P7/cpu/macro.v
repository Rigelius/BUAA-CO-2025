`timescale 1ns / 1ps
// `default_nettype none 

//---------CMPOp---------
`define CMP_0    3'b000
`define CMP_1    3'b001
`define CMP_eq   3'b010
`define CMP_ne   3'b011
`define CMP_ltz  3'b100
`define CMP_new  3'b101

//---------NPCOp---------
`define NPC_pc4     3'b000
`define NPC_b       3'b001
`define NPC_j_jal   3'b010
`define NPC_jr_jalr 3'b011
`define NPC_new     3'b100

//---------EXTOp---------
`define EXT_0    2'b00
`define EXT_1    2'b01
`define EXT_sign 2'b10

//---------ALUOp---------
`define ALU_add  4'b0000
`define ALU_sub  4'b0001
`define ALU_and  4'b0010
`define ALU_or   4'b0011
`define ALU_lui  4'b0100
`define ALU_slt  4'b0101
`define ALU_sltu 4'b0110
`define ALU_new  4'b0111

//---------ALUASel---------
`define A_rs  2'b00 
`define A_rt  2'b01

//---------ALUBSel---------
//rt指rtData
`define B_rt    2'b00 
`define B_ext   2'b01
`define B_shamt 2'b10
`define B_rs    2'b11

//---------MDUOp---------
`define MDU_mult  4'b0000
`define MDU_div   4'b0001
`define MDU_multu 4'b0010
`define MDU_divu  4'b0011
`define MDU_mfhi  4'b0100
`define MDU_mflo  4'b0101
`define MDU_mthi  4'b0110
`define MDU_mtlo  4'b0111
`define MDU_new   4'b1000

//---------DMOp---------
`define DM_w   3'b000
`define DM_b   3'b001
`define DM_h   3'b010
`define DM_bu  3'b011
`define DM_hu  3'b100
`define DM_new 3'b101

//---------WDSel---------
`define WD_aluc   3'b000
`define WD_dmrd   3'b001
`define WD_pc8    3'b010
`define WD_mduc   3'b011
`define WD_cp0out 3'b100  //一开始这里也写成3'b011了！

//---------ExcCode---------
`define EXC_Int  5'd0
`define EXC_AdEL 5'd4
`define EXC_AdES 5'd5
`define EXC_Sys  5'd8
`define EXC_RI   5'd10
`define EXC_Ov   5'd12
`define EXC_Nop  5'd0