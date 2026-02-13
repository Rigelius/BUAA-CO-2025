`include "macro.v"

module Stall (
    input E_b_jump,
    input M_b_jump,
    input E_MDU_busy,
    input E_MDU_start,
    
    input [31:0] D_Instr,
    input [31:0] E_Instr,
    input [31:0] M_Instr,
    input [4:0] E_RFA3,
    input [4:0] M_RFA3,

    output stall
);

    wire [4:0] D_rs, D_rt;
    wire D_load, D_store, D_calcR, D_calcI,D_md,D_mt,D_mf, D_branch, D_jumpR, D_jumpI, D_jumpLink, D_branchLink;

    CTRL D_CTRL (
        .Instr(D_Instr),

        .rs(D_rs),
        .rt(D_rt),

        .load(D_load),
        .store(D_store),
        .calcR(D_calcR),
        .calcI(D_calcI),
        .md(D_md),
        .mt(D_mt),
        .mf(D_mf),
        .branch(D_branch),
        .jumpR(D_jumpR),
        .jumpI(D_jumpI),
        .jumpLink(D_jumpLink),
        .branchLink(D_branchLink)
    );

    wire [3:0] D_T_use_rs =
        (D_branch || D_jumpR) ? 4'd0 :
        (D_calcI || D_calcR || D_load || D_store || D_mt || D_md) ? 4'd1 :
        4'd3;

    wire [3:0] D_T_use_rt =
        (D_branch && !D_branchLink) ? 4'd0 :
        (D_calcR || D_md) ? 4'd1 :
        (D_store) ? 4'd2 :
        4'd3;

    wire [4:0] E_rs,E_rt;
    wire E_M_Dynamic_A3,E_load, E_store, E_calcR, E_calcI, E_branch, E_jumpR, E_jumpI,E_mt,E_mf, E_jumpLink, E_branchLink;

    CTRL E_CTRL (
        .Instr(E_Instr),
        .b_jump(E_b_jump),

        .rs(E_rs),
        .rt(E_rt),

        .M_Dynamic_A3(E_M_Dynamic_A3),
        .load(E_load),
        .store(E_store),
        .calcR(E_calcR),
        .calcI(E_calcI),
        .mt(E_mt),
        .mf(E_mf),
        .branch(E_branch),
        .jumpR(E_jumpR),
        .jumpI(E_jumpI),
        .jumpLink(E_jumpLink),
        .branchLink(E_branchLink)
    );

    wire [3:0] E_T_new =
        (E_calcI || E_calcR || E_mf) ? 4'd1 :
        (E_load) ? 4'd2 :
        4'd0;

    wire M_load, M_store, M_calcR, M_calcI,M_mt,M_mf, M_branch, M_jumpR, M_jumpI, M_jumpLink, M_branchLink;

    CTRL M_CTRL (
        .Instr(M_Instr),
        .b_jump(M_b_jump),
        
        .load(M_load),
        .store(M_store),
        .calcR(M_calcR),
        .calcI(M_calcI),
        .mt(M_mt),
        .mf(M_mf),
        .branch(M_branch),
        .jumpR(M_jumpR),
        .jumpI(M_jumpI),
        .jumpLink(M_jumpLink),
        .branchLink(M_branchLink)
    );

    wire [3:0] M_T_new =
        (M_load) ? 4'd1 :
        4'd0;

    wire stall_E_rs  = (E_RFA3 === D_rs && D_rs != 5'd0) && (E_T_new > D_T_use_rs);
    wire stall_E_rt  = (E_RFA3 === D_rt && D_rt != 5'd0) && (E_T_new > D_T_use_rt);
    wire stall_M_rs  = (M_RFA3 === D_rs && D_rs != 5'd0) && (M_T_new > D_T_use_rs);
    wire stall_M_rt  = (M_RFA3 === D_rt && D_rt != 5'd0) && (M_T_new > D_T_use_rt);
    wire stall_E_mdu = (D_md || D_mt || D_mf) && (E_MDU_busy || E_MDU_start);
    wire stall_E_new_rs = (E_M_Dynamic_A3) && (D_T_use_rs<4'd3) && (1);
    wire stall_E_new_rt = (E_M_Dynamic_A3) && (D_T_use_rt<4'd3) && (1);

    assign stall = stall_E_rs || stall_E_rt || stall_M_rs || stall_M_rt || stall_E_mdu || stall_E_new_rs || stall_E_new_rt;

endmodule

//如果某些跳转指令不是始终都需要读寄存器值，那么也要根据条件修改T_use的值