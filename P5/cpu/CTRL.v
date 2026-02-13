`include "macro.v"

module CTRL (
    input b_jump,
    input [31:0] Instr,

    output [ 4:0] rs,
    output [ 4:0] rt,
    output [ 4:0] rd,
    output [ 4:0] shamt,
    output [15:0] imm16,
    output [25:0] imm26,

    output [2:0] CMPOp,  //D
    output [2:0] NPCOp,
    output EXTOp,

    output [2:0] ALUOp,    //E
    output [1:0] ALUASel,
    output [1:0] ALUBSel,

    output DMWr,  //M
    output [2:0] DMOp,

    output [4:0] RFA3,  //W
    output [1:0] WDSel,

    output PipeCTRL,
    output Use_Dynamic_A3,

    output load,
    output store,
    output calcR,
    output calcI,
    output branch,
    output jumpR,
    output jumpI,
    output jumpLink,
    output branchLink
);

    //译码
    wire [5:0] op = Instr[31:26];
    wire [5:0] fun = Instr[5:0];
    wire [4:0] Rs = Instr[25:21];
    wire [4:0] Rt = Instr[20:16];
    wire [4:0] Rd = Instr[15:11];
    assign shamt = Instr[10:6];
    assign imm16 = Instr[15:0];
    assign imm26 = Instr[25:0];

    assign rs = Rs;
    assign rt = Rt;
    assign rd = Rd;

    //指令生成
    wire special = (op == 6'b000000);
    wire add = special & (fun == 6'b100000);
    wire sub = special & (fun == 6'b100010);
    wire ori = (op == 6'b001101);
    wire lui = (op == 6'b001111);

    wire lw = (op == 6'b100011);
    wire sw = (op == 6'b101011);
    wire lb = (op == 6'b100000);
    wire lh = (op == 6'b100001);
    wire lbu = (op == 6'b100100);
    wire lhu = (op == 6'b100101);
    wire sb = (op == 6'b101000);
    wire sh = (op == 6'b101001);

    wire beq = (op == 6'b000100);
    wire j = (op == 6'b000010);
    wire jal = (op == 6'b000011);
    wire jr = special & (fun == 6'b001000);
    wire jalr = special & (fun == 6'b001001);
    wire bltzal = (op == 6'b000001) & (Rt == 5'b10000);

    wire new0 = (op == 6'b111111);

    //指令分类
    wire Load = lw || lb || lh || lbu || lhu;
    wire Store = sw || sb || sh;
    wire CalcR = add || sub;
    wire CalcI = ori || lui;
    wire Branch = beq || bltzal;
    wire JumpR = jr || jalr;
    wire JumpI = j || jal;
    wire JumpLink = jal || jalr;
    wire BranchLink = bltzal;

    assign load = Load;
    assign store = Store;
    assign calcR = CalcR;
    assign calcI = CalcI;
    assign branch = Branch;
    assign jumpR = JumpR;
    assign jumpI = JumpI;
    assign jumpLink = JumpLink;
    assign branchLink = BranchLink;

    //控制信号生成
    assign CMPOp =
        (beq) ? `CMP_eq :
        (bltzal) ? `CMP_ltz :
        `CMP_nop;

    assign NPCOp =
        (Branch) ? `NPC_b :
        (JumpI) ? `NPC_j_jal :
        (JumpR) ? `NPC_jr_jalr :
        `NPC_pc4;

    assign EXTOp =
        (Load || Store) ? `EXT_sign :
        `EXT_0;

    assign ALUOp =
        (add) ? `ALU_add :
        (sub) ? `ALU_sub :
        (ori) ? `ALU_or :
        (lui) ? `ALU_lui :
        `ALU_add;

    assign ALUASel =
        (0) ? `A_rt :
        `A_rs;

    assign ALUBSel =
        (CalcR) ? `B_rt :
        (CalcI || Load || Store) ? `B_ext :
        `B_rt;

    assign DMWr =
        (Store) ? 1'b1 :
        1'b0;

    assign DMOp =
        (lw || sw) ? `DM_w :
        (lb || sb) ? `DM_b :
        (lh || sh) ? `DM_h :
        (lbu) ? `DM_bu :
        (lhu) ? `DM_hu :
        `DM_w;

    assign RFA3 =
        (CalcR || jalr) ? Rd :
        (CalcI || Load) ? Rt :
        (jal || (BranchLink && b_jump)) ? 5'd31 :
        5'd0;

    assign WDSel =
        (JumpLink || BranchLink) ? `WD_pc8 :
        (Load) ? `WD_dmrd :
        `WD_aluc;

    assign PipeCTRL = 0;
    assign Use_Dynamic_A3 = 0;
endmodule
