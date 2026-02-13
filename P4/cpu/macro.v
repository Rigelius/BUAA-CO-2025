//---------NPCOp---------
`define NPC_pc4 3'b000
`define NPC_beq 3'b001
`define NPC_jal 3'b010
`define NPC_jr 3'b011

//---------EXTOp---------
`define EXT_0 1'b0
`define EXT_sign 1'b1

//---------ALUOp---------
`define ALU_add 3'b000
`define ALU_sub 3'b001
`define ALU_or 3'b010
`define ALU_lui 3'b011

//---------WRA3Sel---------
`define A3_rd 2'b00
`define A3_rt 2'b01
`define A3_ra 2'b10

//---------WDSel---------
`define WD_aluc 2'b00
`define WD_dmrd 2'b01
`define WD_pc4 2'b10

//---------ALUBSel---------
//rt指GRF.RD2，即rt寄存器值
`define B_rt 1'b0 
`define B_ext 1'b1