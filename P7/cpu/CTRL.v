`include "macro.v"

module CTRL (
    input [31:0] Instr,
    input b_jump,

    output [ 4:0] rs,
    output [ 4:0] rt,
    output [ 4:0] rd,
    output [ 4:0] shamt,
    output [15:0] imm16,
    output [25:0] imm26,
    //D
    output [2:0] CMPOp,  
    output [2:0] NPCOp,
    output [1:0] EXTOp,
    //E
    output [3:0] ALUOp,  
    output [1:0] ALUASel,
    output [1:0] ALUBSel,
    output ALUDMOv,
    output ALUAriOv,
    output [3:0] MDUOp,
    output MDUStart,
    //M
    output       DMWe,   
    output [2:0] DMOp, 
    //W
    output [4:0] RFA3,   
    output [2:0] WDSel,

    output PipeCTRL,
    output E_Dynamic_A3,
    output M_Dynamic_A3,

    output load,
    output store,
    output calcR,
    output calcI,
    output md,
    output mt,
    output mf,
    output branch,
    output jumpR,
    output jumpI,
    output jumpLink,
    output branchLink,

    output EXC_RI,
    output mfc0,
    output mtc0,
    output eret,
    output syscall,
    output CP0We
);

    //译码
    wire [5:0] op  = Instr[31:26];
    wire [5:0] fun = Instr[5:0];
    assign rs      = Instr[25:21];
    assign rt      = Instr[20:16];
    assign rd      = Instr[15:11];
    assign shamt   = Instr[10:6];
    assign imm16   = Instr[15:0];
    assign imm26   = Instr[25:0];

    //指令生成
    wire special = (op == 6'b000000);

    wire nop  = special && (fun == 6'b000000);
    wire add  = special && (fun == 6'b100000);
    wire addu = special && (fun == 6'b100001);
    wire sub  = special && (fun == 6'b100010);
    wire And  = special && (fun == 6'b100100);
    wire Or   = special && (fun == 6'b100101);
    wire slt  = special && (fun == 6'b101010);
    wire sltu = special && (fun == 6'b101011);

    wire addi = (op == 6'b001000);
    wire addiu= (op == 6'b001001);
    wire andi = (op == 6'b001100);
    wire ori  = (op == 6'b001101);
    wire lui  = (op == 6'b001111);

    wire lb  = (op == 6'b100000);
    wire lbu = (op == 6'b100100);
    wire lh  = (op == 6'b100001);
    wire lhu = (op == 6'b100101);
    wire lw  = (op == 6'b100011);
    wire sb  = (op == 6'b101000);
    wire sh  = (op == 6'b101001);
    wire sw  = (op == 6'b101011);

    wire mult  = special && (fun == 6'b011000);
    wire multu = special && (fun == 6'b011001);
    wire div   = special && (fun == 6'b011010);
    wire divu  = special && (fun == 6'b011011);
    wire mfhi  = special && (fun == 6'b010000);
    wire mflo  = special && (fun == 6'b010010);
    wire mthi  = special && (fun == 6'b010001);
    wire mtlo  = special && (fun == 6'b010011);

    wire beq    = (op == 6'b000100);
    wire bne    = (op == 6'b000101);
    wire j      = (op == 6'b000010);
    wire jal    = (op == 6'b000011);
    wire jr     = special && (fun == 6'b001000);
    wire jalr   = special && (fun == 6'b001001);
    wire bltzal = (op == 6'b000001) && (rt == 5'b10000);

    assign mfc0 = (op == 6'b010000) && (rs == 5'b00000);
    assign mtc0 = (op == 6'b010000) && (rs == 5'b00100);
    assign eret = (Instr == 32'b010000_1000_0000_0000_0000_0000_011000);
    assign syscall = special && (fun == 6'b001100);

    wire new0 = (op == 6'b111111);

    //指令分类
    assign calcR = add || addu || sub || And || Or || slt || sltu;
    assign calcI = addi || addiu || andi || ori || lui;

    assign load = lb || lbu || lh || lhu || lw;
    assign store = sb || sh || sw;

    assign md = mult || multu || div || divu;
    assign mf = mfhi || mflo;
    assign mt = mthi || mtlo;
    
    assign branch = beq || bne || bltzal;
    assign jumpR = jr || jalr;
    assign jumpI = j || jal;
    assign jumpLink = jal || jalr;
    assign branchLink = bltzal;

    //控制信号生成
    assign CMPOp =
        (beq) ? `CMP_eq :
        (bne) ? `CMP_ne:
        (bltzal) ? `CMP_ltz :
        `CMP_0;

    assign NPCOp =
        (branch) ? `NPC_b :
        (jumpI) ? `NPC_j_jal :
        (jumpR) ? `NPC_jr_jalr :
        `NPC_pc4;

    assign EXTOp =
        (load || store || (calcI && !andi && !ori)) ? `EXT_sign :
        `EXT_0;

    assign ALUOp =
        (add || addi || addu || addiu) ? `ALU_add :
        (sub) ? `ALU_sub :
        (And || andi) ? `ALU_and:
        (Or || ori) ? `ALU_or :
        (lui) ? `ALU_lui :
        (slt) ? `ALU_slt:
        (sltu) ? `ALU_sltu:
        `ALU_add;

    assign ALUASel =
        (0) ? `A_rt :
        `A_rs;

    assign ALUBSel =
        (calcR) ? `B_rt :
        (calcI || load || store) ? `B_ext :
        (0) ? `B_shamt:
        (0) ? `B_rs:
        `B_rt;

    assign ALUDMOv=(store || load);
    assign ALUAriOv=(add || sub || addi);

    assign MDUOp =
        (mult) ? `MDU_mult:
        (multu) ? `MDU_multu:
        (div) ? `MDU_div:
        (divu) ? `MDU_divu:
        (mfhi) ? `MDU_mfhi:
        (mflo) ? `MDU_mflo:
        (mthi) ? `MDU_mthi:
        (mtlo) ? `MDU_mtlo:
        `MDU_mult;

    assign MDUStart = (md);

    assign DMWe = (store);

    assign DMOp =
        (lw || sw) ? `DM_w :
        (lb || sb) ? `DM_b :
        (lh || sh) ? `DM_h :
        (lbu) ? `DM_bu :
        (lhu) ? `DM_hu :
        `DM_w;

    assign CP0We=(mtc0);

    assign RFA3 =
        (calcR || jalr || mf) ? rd :
        (calcI || load || mfc0) ? rt :
        (jal || (branchLink && b_jump)) ? 5'd31 :
        5'd0;

    assign WDSel =
        (jumpLink || branchLink) ? `WD_pc8 :
        (load) ? `WD_dmrd :
        (mf) ? `WD_mduc :
        (mfc0) ? `WD_cp0out :
        `WD_aluc;

    assign EXC_RI=!(nop||add||sub||And||Or||slt||sltu||lui||
                    addi||andi||ori||
                    lb||lh||lw||sb||sh||sw||
                    mult||multu||div||divu||mfhi||mflo||mthi||mtlo||
                    beq||bne||jal||jr||
                    mfc0||mtc0||eret||syscall);

    assign PipeCTRL = 0;
    assign E_Dynamic_A3 = 0;
    assign M_Dynamic_A3 = 0;

endmodule

//bltzal
// I:
//     target_offset ← sign_extend(offset||00)
//     Condition ← GPR[rs] < 0
//     If condition then
//         GPR[31] ← PC + 8
//     endif

// I+1:
//     If condition then
//         PC ← PC + target_offset
//     endif