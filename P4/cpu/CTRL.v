`timescale 1ns / 1ps
`include "macro.v"

module CTRL(
    input [5:0] op,
    input [5:0] fun,
    output reg [2:0] NPCOp,
    output reg RFWr,
    output reg EXTOp,
    output reg [2:0] ALUOp,
    output reg DMWr,
    output reg [1:0] WRA3Sel,
    output reg [1:0] WDSel,
    output reg ALUBSel,
    output reg newSign
    );

    wire special,add,sub,ori,lui,lw,sw,beq,j,jal,jr,new0;
    
    assign special = (op==6'b000000);
    assign add = (fun==6'b100000) && special;
    assign sub = (fun==6'b100010) && special;
    assign ori = (op==6'b001101);
    assign lui = (op==6'b001111);
    assign lw = (op==6'b100011);
    assign sw = (op==6'b101011);
    assign beq = (op==6'b000100);
    assign j = (op==6'b000010);
    assign jal = (op==6'b000011);
    assign jr = (fun==6'b001000) && special;
    assign new0 = (op==6'b111111);
    
    always @(*)begin
        newSign = 1'b0;
        //add
        if(add)begin
            NPCOp = `NPC_pc4;
            RFWr = 1'b1;
            EXTOp = `EXT_0;
            ALUOp = `ALU_add;
            DMWr = 1'b0;
            WRA3Sel = `A3_rd;
            WDSel = `WD_aluc;
            ALUBSel = `B_rt;
        end 
        //sub
        else if(sub)begin
            NPCOp = `NPC_pc4;
            RFWr = 1'b1;
            EXTOp = `EXT_0;
            ALUOp = `ALU_sub;
            DMWr = 1'b0;
            WRA3Sel = `A3_rd;
            WDSel = `WD_aluc;
            ALUBSel = `B_rt;
        end 
        //ori
        else if(ori)begin
            NPCOp = `NPC_pc4;
            RFWr = 1'b1;
            EXTOp = `EXT_0;
            ALUOp = `ALU_or;
            DMWr = 1'b0;
            WRA3Sel = `A3_rt;
            WDSel = `WD_aluc;
            ALUBSel = `B_ext;
        end 
        //lui
        else if(lui)begin
            NPCOp = `NPC_pc4;
            RFWr = 1'b1;
            EXTOp = `EXT_0;
            ALUOp = `ALU_lui;
            DMWr = 1'b0;
            WRA3Sel = `A3_rt;
            WDSel = `WD_aluc;
            ALUBSel = `B_ext;
        end 
        //lw
        else if(lw)begin
            NPCOp = `NPC_pc4;
            RFWr = 1'b1;
            EXTOp = `EXT_sign;
            ALUOp = `ALU_add;
            DMWr = 1'b0;
            WRA3Sel = `A3_rt;
            WDSel = `WD_dmrd;
            ALUBSel = `B_ext;
        end 
        //sw
        else if(sw)begin
            NPCOp = `NPC_pc4;
            RFWr = 1'b0;
            EXTOp = `EXT_sign;
            ALUOp = `ALU_add;
            DMWr = 1'b1;
            WRA3Sel = `A3_rt;
            WDSel = `WD_aluc;
            ALUBSel = `B_ext;
        end 
        //beq
        else if(beq)begin
            NPCOp = `NPC_beq;
            RFWr = 1'b0;
            EXTOp = `EXT_0;
            ALUOp = `ALU_add;
            DMWr = 1'b0;
            WRA3Sel = `A3_rt;
            WDSel = `WD_aluc;
            ALUBSel = `B_rt;
        end 
        //j
        else if(j)begin
            NPCOp = `NPC_jal;
            RFWr = 1'b0;
            EXTOp = `EXT_0;
            ALUOp = `ALU_add;
            DMWr = 1'b0;
            WRA3Sel = `A3_ra;
            WDSel = `WD_pc4;
            ALUBSel = `B_ext;
        end
        //jal
        else if(jal)begin
            NPCOp = `NPC_jal;
            RFWr = 1'b1;
            EXTOp = `EXT_0;
            ALUOp = `ALU_add;
            DMWr = 1'b0;
            WRA3Sel = `A3_ra;
            WDSel = `WD_pc4;
            ALUBSel = `B_ext;
        end
        //jr
        else if(jr)begin
            NPCOp = `NPC_jr;
            RFWr = 1'b0;
            EXTOp = `EXT_0;
            ALUOp = `ALU_add;
            DMWr = 1'b0;
            WRA3Sel = `A3_rt;
            WDSel = `WD_aluc;
            ALUBSel = `B_ext;
        end 
        //new
        else if(new0)begin
            NPCOp = `NPC_pc4;
            RFWr = 1'b0;
            EXTOp = `EXT_0;
            ALUOp = `ALU_add;
            DMWr = 1'b0;
            WRA3Sel = `A3_rd;
            WDSel = `WD_aluc;
            ALUBSel = `B_rt;
        end
        //nop
        else begin
            NPCOp = `NPC_pc4;
            RFWr = 1'b0;
            EXTOp = `EXT_0;
            ALUOp = `ALU_add;
            DMWr = 1'b0;
            WRA3Sel = `A3_rd;
            WDSel = `WD_aluc;
            ALUBSel = `B_rt;
        end
    end

endmodule
