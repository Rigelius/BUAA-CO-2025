`include "macro.v"

module mips (
    input clk,
    input reset,

    //PC
	input [31:0] i_inst_rdata,
	output [31:0] i_inst_addr,
	
	//DM
	input [31:0] m_data_rdata,
	output [31:0] m_data_addr,
	output [31:0] m_data_wdata,
	output [3:0] m_data_byteen,
	output [31:0] m_inst_addr,
	
	//GRF
	output w_grf_we,
	output [4:0] w_grf_addr,
	output [31:0] w_grf_wdata,
	output [31:0] w_inst_addr
);

    //流水线各级PC和指令Instr
    wire [31:0] NPC;
    wire [31:0] F_PC, F_Instr;
    wire [31:0] D_PC, D_Instr;
    wire [31:0] E_PC, E_Instr;
    wire [31:0] M_PC, M_Instr;
    wire [31:0] W_PC, W_Instr;

    //流水线各级写入寄存器的地址和值
    wire [4:0] F_RFA3, D_RFA3, E_RFA3, M_RFA3, W_RFA3;
    wire [31:0] F_RFWD, D_RFWD, E_RFWD, M_RFWD, W_RFWD;

    //b类指令是否跳转
    wire D_b_jump, E_b_jump, M_b_jump, W_b_jump;

    wire stall,E_MDU_busy,E_MDU_start;
    wire REG_D_Wr, REG_E_Wr, REG_M_Wr, REG_W_Wr, PCWr;
    wire REG_D_flush, REG_E_flush, REG_M_flush, REG_W_flush;
    wire D_PipeCTRL, E_PipeCTRL, M_PipeCTRL, W_PipeCTRL;

    Stall Stall (
        .E_b_jump(E_b_jump),
        .M_b_jump(M_b_jump),
        .E_MDU_busy(E_MDU_busy),
        .E_MDU_start(E_MDU_start && !E_MDU_busy),

        .D_Instr(D_Instr),
        .E_Instr(E_Instr),
        .M_Instr(M_Instr),
        .E_RFA3(E_RFA3),
        .M_RFA3(M_RFA3),
        
        .stall(stall)
    );

    assign REG_D_Wr = !stall;
    assign REG_E_Wr = 1'b1;
    assign REG_M_Wr = 1'b1;
    assign REG_W_Wr = 1'b1;
    assign PCWr = !stall;

    //new && !D_b_jump && !stall
    assign REG_D_flush = 1'b0;
    assign REG_E_flush = stall;
    assign REG_M_flush = 1'b0;
    assign REG_W_flush = 1'b0;

    //需要转发的数据
    wire [31:0] D_FWD_rsData, D_FWD_rtData;
    wire [31:0] E_FWD_rsData, E_FWD_rtData;
    wire [31:0] M_FWD_rtData;

    //---------F级---------
    PC F_PC_Reg (
        .clk (clk),
        .rst (reset),
        .PCWr(PCWr),

        .NPC(NPC),

        .PC(F_PC)
    );

    assign i_inst_addr = F_PC;
    assign F_Instr = i_inst_rdata;

    //FD级寄存器
    REG_D REG_D (
        .clk(clk),
        .rst(reset),
        .flush(REG_D_flush),
        .Wr(REG_D_Wr),

        .F_PC(F_PC),
        .F_Instr(F_Instr),

        .D_PC(D_PC),
        .D_Instr(D_Instr)
    );

    //---------D级---------
    wire [4:0] D_rs, D_rt;
    wire [15:0] D_imm16;
    wire [25:0] D_imm26;

    wire [2:0] D_CMPOp, D_NPCOp;
    wire [1:0] D_EXTOp;

    wire [31:0] D_rsData, D_rtData;
    wire [31:0] D_ext32;

    CTRL D_CTRL (
        .Instr (D_Instr),
        .b_jump(D_b_jump),

        .rs(D_rs),
        .rt(D_rt),
        .imm16(D_imm16),
        .imm26(D_imm26),

        .CMPOp(D_CMPOp),
        .NPCOp(D_NPCOp),
        .EXTOp(D_EXTOp),
        .PipeCTRL(D_PipeCTRL)
    );

    GRF D_GRF (
        .clk(clk),
        .rst(reset),

        .A1(D_rs),
        .A2(D_rt),
        .A3(W_RFA3),
        .WD(W_RFWD),
        .PC(W_PC),

        .RD1(D_rsData),
        .RD2(D_rtData)
    );

    assign w_grf_addr = W_RFA3;
    assign w_grf_wdata = W_RFWD;
    assign w_grf_we = 1'b1;//此处利用了mips_tb的机制
    assign w_inst_addr = W_PC;

    EXT D_EXT (
        .EXTOp(D_EXTOp),

        .in(D_imm16),

        .out(D_ext32)
    );

    assign D_FWD_rsData =
        (D_rs == 5'd0) ? 32'd0 :
        (D_rs == E_RFA3) ? E_RFWD :
        (D_rs == M_RFA3) ? M_RFWD :
        D_rsData;

    assign D_FWD_rtData =
        (D_rt == 5'd0) ? 32'd0 :
        (D_rt == E_RFA3) ? E_RFWD :
        (D_rt == M_RFA3) ? M_RFWD :
        D_rtData;

    CMP D_CMP (
        .CMPOp(D_CMPOp),

        .A(D_FWD_rsData),
        .B(D_FWD_rtData),
        .imm(D_imm16),

        .jump(D_b_jump)
    );

    NPC D_NPC (
        .b_jump(D_b_jump),
        .NPCOp (D_NPCOp),

        .F_PC(F_PC),
        .D_PC(D_PC),
        .imm(D_imm26),
        .rsData(D_FWD_rsData),
        .rtData(D_FWD_rtData),

        .NPC(NPC)
    );

    //DE级寄存器
    REG_E REG_E (
        .clk(clk),
        .rst(reset),
        .flush(REG_E_flush),
        .Wr(REG_E_Wr),

        .D_PC(D_PC),
        .D_Instr(D_Instr),
        .D_ext(D_ext32),
        .D_rsData(D_FWD_rsData),
        .D_rtData(D_FWD_rtData),
        .D_b_jump(D_b_jump),
        .D_PipeCTRL(D_PipeCTRL),

        .E_PC(E_PC),
        .E_Instr(E_Instr),
        .E_ext(E_ext32),
        .E_rsData(E_rsData),
        .E_rtData(E_rtData),
        .E_b_jump(E_b_jump),
        .E_PipeCTRL(E_PipeCTRL)
    );

    //---------E级---------
    wire [4:0] E_rs, E_rt, E_shamt, E_RFA3_raw;

    wire E_Dynamic_A3;
    wire [3:0] E_ALUOp;
    wire [3:0] E_MDUOp;
    wire [1:0] E_ALUASel, E_ALUBSel, E_WDSel;

    wire [31:0] E_rsData, E_rtData;
    wire [31:0] E_ext32;

    CTRL E_CTRL (
        .Instr (E_Instr),
        .b_jump(E_b_jump),

        .rs(E_rs),
        .rt(E_rt),
        .shamt(E_shamt),

        .ALUOp(E_ALUOp),
        
        .ALUASel(E_ALUASel),
        .ALUBSel(E_ALUBSel),
        .MDUOp(E_MDUOp),
        .MDUStart(E_MDU_start),
        .RFA3(E_RFA3_raw),
        .WDSel(E_WDSel),
        .E_Dynamic_A3(E_Dynamic_A3)
    );

    assign E_FWD_rsData =
        (E_rs == 5'd0) ? 32'd0 :
        (E_rs == M_RFA3) ? M_RFWD :
        (E_rs == W_RFA3) ? W_RFWD :
        E_rsData;

    assign E_FWD_rtData =
        (E_rt == 5'd0) ? 32'd0 :
        (E_rt == M_RFA3) ? M_RFWD :
        (E_rt == W_RFA3) ? W_RFWD :
        E_rtData;

    assign E_RFA3 =
        (E_Dynamic_A3) ? E_RFA3_raw :
        E_RFA3_raw;

    assign E_RFWD =
        (E_Dynamic_A3) ? E_ALUC:
        (E_WDSel == `WD_pc8) ? E_PC + 8 :
        (E_WDSel == `WD_aluc) ? E_ALUC:
        (E_WDSel == `WD_mduc) ? E_MDUC:
        E_ALUC;

    wire [31:0] E_ALUA, E_ALUB, E_ALUC;

    assign E_ALUA =
        (E_ALUASel == `A_rs) ? E_FWD_rsData :
        (E_ALUASel == `A_rt) ? E_FWD_rtData :
        E_FWD_rsData;

    assign E_ALUB =
        (E_ALUBSel == `B_rt) ? E_FWD_rtData :
        (E_ALUBSel == `B_ext) ? E_ext32 :
        (E_ALUBSel == `B_shamt) ? {27'b0,E_shamt}:
        (E_ALUBSel == `B_rs) ? {27'b0,E_FWD_rsData[4:0]}:
        E_FWD_rtData;

    ALU E_ALU (
        .ALUOp(E_ALUOp),

        .A (E_ALUA),
        .B (E_ALUB),
        .PC(E_PC),

        .C(E_ALUC)
    );

    wire [31:0] E_MDUC,E_MDU_HI,E_MDU_LO;

    MDU E_MDU(
        .clk(clk),
        .rst(reset),
        .MDUOp(E_MDUOp),
        .start(E_MDU_start),

        .A(E_FWD_rsData),
        .B(E_FWD_rtData),

        .busy(E_MDU_busy),
        .HI(E_MDU_HI),
        .LO(E_MDU_LO)
    );

    assign E_MDUC =
        (E_MDUOp == `MDU_mfhi) ? E_MDU_HI:
        (E_MDUOp == `MDU_mflo) ? E_MDU_LO:
        32'bz;

    //EM级寄存器
    REG_M REG_M (
        .clk(clk),
        .rst(reset),
        .flush(REG_M_flush),
        .Wr(REG_M_Wr),

        .E_PC(E_PC),
        .E_Instr(E_Instr),
        .E_ext(E_ext32),
        .E_ALUC(E_ALUC),
        .E_MDUC(E_MDUC),
        .E_RFA3(E_RFA3),
        .E_rsData(E_rsData),
        .E_rtData(E_rtData),
        .E_b_jump(E_b_jump),
        .E_PipeCTRL(E_PipeCTRL),

        .M_PC(M_PC),
        .M_Instr(M_Instr),
        .M_ext(M_ext32),
        .M_ALUC(M_ALUC),
        .M_MDUC(M_MDUC),
        .M_RFA3(M_RFA3_raw),
        .M_rsData(M_rsData),
        .M_rtData(M_rtData),
        .M_b_jump(M_b_jump),
        .M_PipeCTRL(M_PipeCTRL)
    );

    //---------M级---------
    wire [4:0] M_rs,M_rt,M_RFA3_raw;

    wire M_DMWr,M_Dynamic_A3;
    wire [2:0] M_DMOp;
    wire [1:0] M_WDSel;

    wire [31:0] M_ALUC, M_MDUC, M_rsData, M_rtData;
    wire [31:0] M_ext32;

    CTRL M_CTRL (
        .Instr (M_Instr),
        .b_jump(M_b_jump),

        .rs(M_rs),
        .rt(M_rt),
        .DMWr(M_DMWr),
        .DMOp(M_DMOp),
        .WDSel(M_WDSel),
        .M_Dynamic_A3(M_Dynamic_A3)
    );

    assign M_FWD_rtData =
        (M_rt == 5'd0) ? 32'd0 :
        (M_rt == W_RFA3) ? W_RFWD :
        M_rtData;

    //需要动态调整写地址和写数据时修改M_Dynamic_A3后的变量即可

    assign M_RFA3 =
        (M_Dynamic_A3) ? M_RFA3_raw :
        M_RFA3_raw;

    assign M_RFWD =
        (M_Dynamic_A3) ? M_DMRD:
        (M_WDSel == `WD_pc8) ? M_PC + 8 :
        (M_WDSel == `WD_aluc) ? M_ALUC :
        (M_WDSel == `WD_mduc) ? M_MDUC:
        (M_WDSel == `WD_dmrd) ? M_DMRD :
        32'bz;

    wire [31:0] M_DMRD;

    DM M_DM (
        .DMOp(M_DMOp),
        .DMWr(M_DMWr),

        .Addr(M_ALUC),
        .WD  (M_FWD_rtData),
        .m_data_rdata(m_data_rdata),

        .m_data_byteen(m_data_byteen),
        .m_data_wdata(m_data_wdata),
        .RD(M_DMRD)
    );

    assign m_inst_addr = M_PC;
    assign m_data_addr = M_ALUC;

    //MW级寄存器
    REG_W REG_W (
        .clk(clk),
        .rst(reset),
        .flush(REG_W_flush),
        .Wr(REG_W_Wr),

        .M_PC(M_PC),
        .M_Instr(M_Instr),
        .M_RFA3(M_RFA3),
        .M_RFWD(M_RFWD),
        .M_PipeCTRL(M_PipeCTRL),

        .W_PC(W_PC),
        .W_Instr(W_Instr),
        .W_RFA3(W_RFA3),
        .W_RFWD(W_RFWD),
        .W_PipeCTRL(W_PipeCTRL)
    );

endmodule