`include "macro.v"

module CPU (
    input clk,
    input rst,
    input [5:0] HWInt,

    //PC
    input  [31:0] i_inst_rdata,
    output [31:0] i_inst_addr,

    //DM
    input  [31:0] m_data_rdata,
    output [31:0] m_data_addr,
    output [31:0] m_data_wdata,
    output [ 3:0] m_data_byteen,
    output [31:0] m_inst_addr,

    //GRF
    output w_grf_we,
    output [4:0] w_grf_addr,
    output [31:0] w_grf_wdata,
    output [31:0] w_inst_addr,

    output [31:0] macroscopic_pc,
    output IntResp
);

    //流水线各级PC和指令Instr
    wire [31:0] NPC;
    wire [31:0] F_PC, F_Instr;
    wire [31:0] D_PC, D_Instr, tmp_D_Instr;
    wire [31:0] E_PC, E_Instr;
    wire [31:0] M_PC, M_Instr;
    wire [31:0] W_PC, W_Instr;

    //流水线各级写入寄存器的地址和值
    wire [4:0] F_RFA3, D_RFA3, E_RFA3, M_RFA3, W_RFA3;
    wire [31:0] F_RFWD, D_RFWD, E_RFWD, M_RFWD, W_RFWD;

    wire D_b_jump, E_b_jump, M_b_jump, W_b_jump;
    //是否位于延迟槽
    wire F_delay, D_delay, E_delay, M_delay;
    //异常编号
    wire [4:0] F_ExcCode, D_ExcCode, E_ExcCode, M_ExcCode;
    wire [4:0] tmp_D_ExcCode, tmp_E_ExcCode, tmp_M_ExcCode;
    //异常类型
    wire F_EXC_AdEL, D_EXC_RI, E_EXC_AriOv, E_EXC_DMOv, M_EXC_AdEL, M_EXC_AdES;
    //是否为eret指令
    wire D_eret, E_eret, M_eret;

    wire [31:0] EPC;
    wire Req;

    wire stall, E_MDU_busy, E_MDU_start;
    wire REG_D_We, REG_E_We, REG_M_We, REG_W_We, PCWe;
    wire REG_D_flush, REG_E_flush, REG_M_flush, REG_W_flush;
    wire D_PipeCTRL, E_PipeCTRL, M_PipeCTRL, W_PipeCTRL;

    Stall Stall (
        .E_MDU_busy (E_MDU_busy),
        .E_MDU_start(E_MDU_start && !E_MDU_busy),

        .D_Instr(tmp_D_Instr),
        .E_Instr(E_Instr),
        .M_Instr(M_Instr),
        .E_RFA3 (E_RFA3),
        .M_RFA3 (M_RFA3),

        .stall(stall)
    );

    assign REG_D_We = !stall;
    assign REG_E_We = 1'b1;
    assign REG_M_We = 1'b1;
    assign REG_W_We = 1'b1;
    assign PCWe = !stall;

    // eret 在 D 阶段时提前清掉其后一条（延迟槽）指令
    assign REG_D_flush = (D_eret && !stall);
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
        .rst (rst),
        .PCWe(PCWe),
        .Req (Req),

        .NPC(NPC),

        .PC(F_PC)
    );

    assign F_EXC_AdEL=((|F_PC[1:0])||(F_PC<32'h0000_3000)||(F_PC>32'h0000_6ffc));

    assign i_inst_addr = F_PC;
    assign F_Instr =
        (F_EXC_AdEL) ? 32'd0:
        (i_inst_rdata == = 32'bx) ? 32'd0:
        i_inst_rdata;

    assign F_ExcCode =
        F_EXC_AdEL ? `EXC_AdEL :
        `EXC_Nop;
    assign F_delay = (D_NPCOp != `NPC_pc4);

    //FD级寄存器
    REG_D REG_D (
        .clk(clk),
        .rst(rst),
        .flush(REG_D_flush),
        .We(REG_D_We),
        .Req(Req),

        .F_PC(F_PC),
        .F_Instr(F_Instr),
        .F_delay(F_delay),
        .F_ExcCode(F_ExcCode),

        .D_PC(D_PC),
        .D_Instr(tmp_D_Instr),
        .D_delay(D_delay),
        .D_ExcCode(tmp_D_ExcCode)
    );

    //---------D级---------
    wire [4:0] D_rs, D_rt;
    wire [15:0] D_imm16;
    wire [25:0] D_imm26;

    wire [2:0] D_CMPOp, D_NPCOp;
    wire [1:0] D_EXTOp;
    wire D_syscall;

    wire [31:0] D_rsData, D_rtData;
    wire [31:0] D_ext32;
    
    CTRL D_CTRL (
        .Instr (tmp_D_Instr),
        .b_jump(D_b_jump),

        .rs(D_rs),
        .rt(D_rt),
        .imm16(D_imm16),
        .imm26(D_imm26),

        .CMPOp(D_CMPOp),
        .NPCOp(D_NPCOp),
        .EXTOp(D_EXTOp),
        .PipeCTRL(D_PipeCTRL),

        .eret  (D_eret),
        .syscall(D_syscall),
        .EXC_RI(D_EXC_RI)
    );

    GRF D_GRF (
        .clk(clk),
        .rst(rst),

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
    assign w_grf_we = 1'b1;  //此处利用了mips_tb的机制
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

        .A  (D_FWD_rsData),
        .B  (D_FWD_rtData),
        .imm(D_imm16),

        .jump(D_b_jump)
    );

    NPC D_NPC (
        .Req(Req),
        .eret(D_eret),
        .b_jump(D_b_jump),
        .NPCOp(D_NPCOp),

        .EPC(EPC),
        .F_PC(F_PC),
        .D_PC(D_PC),
        .imm(D_imm26),
        .rsData(D_FWD_rsData),
        .rtData(D_FWD_rtData),

        .NPC(NPC)
    );

    assign D_ExcCode =
        ( | tmp_D_ExcCode) ? tmp_D_ExcCode :
        D_syscall ? `EXC_Sys:
        D_EXC_RI ? `EXC_RI :
        `EXC_Nop;

    assign D_Instr =
        ( | D_ExcCode) ? 32'd0 :
        tmp_D_Instr;

    //DE级寄存器
    REG_E REG_E (
        .clk(clk),
        .rst(rst),
        .flush(REG_E_flush),
        .We(REG_E_We),
        .Req(Req),
        .stall(stall),

        .D_PC(D_PC),
        .D_Instr(D_Instr),
        .D_ext(D_ext32),
        .D_rsData(D_FWD_rsData),
        .D_rtData(D_FWD_rtData),
        .D_b_jump(D_b_jump),
        .D_delay(D_delay),
        .D_ExcCode(D_ExcCode),
        .D_PipeCTRL(D_PipeCTRL),

        .E_PC(E_PC),
        .E_Instr(E_Instr),
        .E_ext(E_ext32),
        .E_rsData(E_rsData),
        .E_rtData(E_rtData),
        .E_b_jump(E_b_jump),
        .E_delay(E_delay),
        .E_ExcCode(tmp_E_ExcCode),
        .E_PipeCTRL(E_PipeCTRL)
    );

    //---------E级---------
    wire [4:0] E_rs, E_rt, E_shamt, E_RFA3_raw;

    wire E_Dynamic_A3;
    wire [3:0] E_ALUOp;
    wire [3:0] E_MDUOp;
    wire [2:0] E_WDSel;
    wire [1:0] E_ALUASel, E_ALUBSel;
    wire E_ALUDMOv, E_ALUAriOv;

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
        .ALUDMOv(E_ALUDMOv),
        .ALUAriOv(E_ALUAriOv),
        .MDUOp(E_MDUOp),
        .MDUStart(E_MDU_start),
        .RFA3(E_RFA3_raw),
        .WDSel(E_WDSel),
        .E_Dynamic_A3(E_Dynamic_A3),

        .eret(E_eret)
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
        .ALUDMOv(E_ALUDMOv),
        .ALUAriOv(E_ALUAriOv),

        .A (E_ALUA),
        .B (E_ALUB),
        .PC(E_PC),

        .C(E_ALUC),
        .EXC_DMOv(E_EXC_DMOv),
        .EXC_AriOv(E_EXC_AriOv)
    );

    wire [31:0] E_MDUC, E_MDU_HI, E_MDU_LO;

    MDU E_MDU (
        .clk  (clk),
        .rst  (rst),
        .Req  (Req),
        .MDUOp(E_MDUOp),
        .start(E_MDU_start),

        .A(E_FWD_rsData),
        .B(E_FWD_rtData),

        .busy(E_MDU_busy),
        .HI  (E_MDU_HI),
        .LO  (E_MDU_LO)
    );

    assign E_MDUC =
        (E_MDUOp == `MDU_mfhi) ? E_MDU_HI :
        (E_MDUOp == `MDU_mflo) ? E_MDU_LO :
        32'b0;
    assign E_ExcCode =
        ( | tmp_E_ExcCode) ? tmp_E_ExcCode :
        (E_EXC_AriOv) ? `EXC_Ov :
        `EXC_Nop;

    //EM级寄存器
    REG_M REG_M (
        .clk(clk),
        .rst(rst),
        .flush(REG_M_flush),
        .We(REG_M_We),
        .Req(Req),

        .E_PC(E_PC),
        .E_Instr(E_Instr),
        .E_ext(E_ext32),
        .E_ALUC(E_ALUC),
        .E_MDUC(E_MDUC),
        .E_RFA3(E_RFA3),
        .E_rsData(E_rsData),  //这里用不用FWD?
        .E_rtData(E_rtData),
        .E_b_jump(E_b_jump),
        .E_delay(E_delay),
        .E_ExcCode(E_ExcCode),
        .E_EXC_DMOv(E_EXC_DMOv),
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
        .M_delay(M_delay),
        .M_ExcCode(tmp_M_ExcCode),
        .M_EXC_DMOv(M_EXC_DMOv),
        .M_PipeCTRL(M_PipeCTRL)
    );

    //---------M级---------
    wire [4:0] M_rs, M_rt, M_rd, M_RFA3_raw;

    wire M_DMWe, M_CP0We, M_Dynamic_A3;
    wire [2:0] M_DMOp;
    wire [2:0] M_WDSel;
    wire M_load, M_store;

    wire [31:0] M_ALUC, M_MDUC, M_rsData, M_rtData;
    wire [31:0] M_ext32;

    CTRL M_CTRL (
        .Instr (M_Instr),
        .b_jump(M_b_jump),

        .rs(M_rs),
        .rt(M_rt),
        .rd(M_rd),
        .DMWe(M_DMWe),
        .DMOp(M_DMOp),
        .WDSel(M_WDSel),
        .M_Dynamic_A3(M_Dynamic_A3),

        .load (M_load),
        .store(M_store),
        .eret (M_eret),
        .CP0We(M_CP0We)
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
        (M_WDSel == `WD_cp0out) ? M_CP0Out :
        32'b0;

    wire [31:0] M_DMRD;

    DM M_DM (
        .DMOp(M_DMOp),
        .DMWe(M_DMWe && !Req),
        .load(M_load),
        .store(M_store),
        .EXC_DMOv(M_EXC_DMOv),

        .Addr(M_ALUC),
        .WD(M_FWD_rtData),
        .m_data_rdata(m_data_rdata),

        .m_data_byteen(m_data_byteen),
        .m_data_wdata(m_data_wdata),
        .RD(M_DMRD),
        .EXC_AdEL(M_EXC_AdEL),
        .EXC_AdES(M_EXC_AdES)
    );

    assign m_inst_addr = M_PC;
    assign m_data_addr = M_ALUC;

    assign M_ExcCode= ( | tmp_M_ExcCode) ? tmp_M_ExcCode: (M_EXC_AdEL) ? `EXC_AdEL: (M_EXC_AdES) ? `EXC_AdES: `EXC_Nop;

    wire [31:0] M_CP0Out;

    assign macroscopic_pc = M_PC;

    CP0 CP0 (
        .clk(clk),
        .rst(rst),
        .We(M_CP0We),
        .EXLClr(M_eret),
        .delay(M_delay),

        .A1(M_rd),
        .A2(M_rd),
        .Din(M_FWD_rtData),
        .PC(M_PC),
        .ExcCodeIn(M_ExcCode),
        .HWInt(HWInt),

        .Req(Req),
        .IntResp(IntResp),
        .EPCOut(EPC),
        .DOut(M_CP0Out)
    );

    //MW级寄存器
    REG_W REG_W (
        .clk(clk),
        .rst(rst),
        .flush(REG_W_flush),
        .We(REG_W_We),
        .Req(Req),

        .M_PC(M_PC),
        .M_Instr(M_Instr),
        .M_RFA3(M_RFA3),
        .M_RFWD(M_RFWD),
        .M_CP0Out(M_CP0Out),
        .M_PipeCTRL(M_PipeCTRL),

        .W_PC(W_PC),
        .W_Instr(W_Instr),
        .W_RFA3(W_RFA3),
        .W_RFWD(W_RFWD),
        .W_CP0Out(W_CP0Out),
        .W_PipeCTRL(W_PipeCTRL)
    );

    wire [31:0] W_CP0Out;

endmodule
