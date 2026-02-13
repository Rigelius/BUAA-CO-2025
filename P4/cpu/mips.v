`timescale 1ns / 1ps
`include "macro.v"

module mips(
    input clk,
    input reset
    );
    
    //IFU
    wire [31:0] PC,NPC,Instr;

    //Splitter
    wire [4:0] rs,rt,rd;
    wire [5:0] opcode,shamt,funct;
    wire [15:0] imm16;
    wire [25:0] imm26;

    //CTRL
    wire [2:0] NPCOp;
    wire RFWr,EXTOp;
    wire [2:0] ALUOp;
    wire DMWr;
    wire [1:0] WRA3Sel,WDSel;
    wire ALUBSel;
    
    //NPC
    wire [31:0] PC4;

    //GRF
    wire [31:0] RegData,GRF_RD1,GRF_RD2,RA;
    wire [4:0] RegAddr;

    //EXT
    wire [31:0] Ext;

    //ALU
    wire [31:0] ALU_C;
    wire Zero;

    //DM
    wire [31:0] DM_RD;

    //newSign : ALU or CTRL?
    wire newSign;

    IFU ifu(
        .NPC(NPC),
        .clk(clk),
        .rst(reset),
        .PC(PC),
        .Instr(Instr)
    );

    NPC npc(
        .PC(PC),
        .imm(imm26),
        .RA(RA),
        .newSign(newSign),
        .Zero(Zero),
        .NPCOp(NPCOp),
        .PC4(PC4),
        .NPC(NPC)
    );

    GRF grf(
        .A1(rs),
        .A2(rt),
        .A3(RegAddr),
        .WD(RegData),
        .PC(PC),
        .newSign(newSign),
        .RFWr(RFWr),
        .clk(clk),
        .rst(reset),
        .RD1(GRF_RD1),
        .RD2(GRF_RD2)
    );
    assign RA = GRF_RD1;
    assign RegAddr = (WRA3Sel==`A3_ra)?5'd31:
                     (WRA3Sel==`A3_rd)?rd:
                     (WRA3Sel==`A3_rt)?rt:
                     rd;
    assign RegData = (WDSel==`WD_aluc)?ALU_C:
                     (WDSel==`WD_dmrd)?DM_RD:
                     (WDSel==`WD_pc4)?PC4:
                     ALU_C;
    ALU alu(
        .A(GRF_RD1),
        .B((ALUBSel==`B_rt)?GRF_RD2:
           (ALUBSel==`B_ext)?Ext:
           GRF_RD2),
        .PC(PC),
        .ALUOp(ALUOp),
        .C(ALU_C),
        .Zero(Zero),
        .newSign(newSign)
    );

    DM dm(
        .Addr(ALU_C),
        .WD(GRF_RD2),
        .PC(PC),
        .DMWr(DMWr),
        .clk(clk),
        .rst(reset),
        .RD(DM_RD)
    );

    EXT ext(
        .in(imm16),
        .EXTOp(EXTOp),
        .out(Ext)
    );

    assign opcode = Instr[31:26];
    assign rs = Instr[25:21];
    assign rt = Instr[20:16];
    assign rd = Instr[15:11];
    assign shamt = Instr[10:6];
    assign funct = Instr[5:0];
    assign imm16 = Instr[15:0];
    assign imm26 = Instr[25:0];

    CTRL ctrl(
        .op(opcode),
        .fun(funct),
        .NPCOp(NPCOp),
        .RFWr(RFWr),
        .EXTOp(EXTOp),
        .ALUOp(ALUOp),
        .DMWr(DMWr),
        .WRA3Sel(WRA3Sel),
        .WDSel(WDSel),
        .ALUBSel(ALUBSel),
        .newSign(newSign)
    );

endmodule
