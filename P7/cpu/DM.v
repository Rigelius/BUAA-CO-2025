`include "macro.v"
// verilog_format: off
`define DM_start  32'h0000_0000
`define DM_end    32'h0000_2fff
`define TC0_start 32'h0000_7f00
`define TC0_end   32'h0000_7f0b
`define TC1_start 32'h0000_7f10
`define TC1_end   32'h0000_7f1b
`define Int_start 32'h0000_7f20
`define Int_end   32'h0000_7f23

`define w_word WD[31:0]
`define w_half WD[15:0]
`define w_byte WD[7:0]

`define r_word      m_data_rdata[31:0]
`define r_half      m_data_rdata[16*Addr[1]+: 16]
`define r_byte      m_data_rdata[8*Addr[1:0]+: 8]
`define r_half_sign m_data_rdata[16*Addr[1] + 15]
`define r_byte_sign m_data_rdata[8*Addr[1:0] + 7]
// verilog_format: on

module DM (
    input [2:0] DMOp,
    input DMWe,
    input load,
    input store,
    input EXC_DMOv,

    input [31:0] Addr,
    input [31:0] WD,
    input [31:0] m_data_rdata,

    output reg [3:0] m_data_byteen,
    output reg [31:0] m_data_wdata,
    output reg [31:0] RD,
    output EXC_AdEL,
    output EXC_AdES
);
    //error
    wire Hit_DM  = (`DM_start  <= Addr) && (Addr <= `DM_end );
    wire Hit_TC0 = (`TC0_start <= Addr) && (Addr <= `TC0_end);
    wire Hit_TC1 = (`TC1_start <= Addr) && (Addr <= `TC1_end);
    wire Hit_Int = (`Int_start <= Addr) && (Addr <= `Int_end);

    wire Err_Align = ((DMOp == `DM_w) && (|Addr[1:0]))||
                     ((DMOp == `DM_h || DMOp == `DM_hu) && (Addr[0]));
    wire Err_OutOfRange = !((Hit_DM) || (Hit_TC0) || (Hit_TC1) || (Hit_Int));
    wire Err_TimerSize = (DMOp != `DM_w) && (Hit_TC0 || Hit_TC1);
    wire Err_TimerWrite = (32'h0000_7f08 <= Addr && Addr <= `TC0_end)||
                          (32'h0000_7f18 <= Addr && Addr <= `TC1_end);

    assign EXC_AdEL = (load) && (Err_Align || Err_OutOfRange || Err_TimerSize || EXC_DMOv);
    assign EXC_AdES = (store) && (Err_Align || Err_OutOfRange || Err_TimerSize || Err_TimerWrite || EXC_DMOv);
    //这里一开始写的wire而不是assign，导致全变成x了
    
    //store
    always @(*) begin
        if (DMWe && !EXC_AdES) begin
            case (DMOp)
                `DM_b, `DM_bu: begin
                    case (Addr[1:0])
                        2'b00: begin
                            m_data_wdata  = {24'b0, `w_byte};
                            m_data_byteen = 4'b0001;
                        end
                        2'b01: begin
                            m_data_wdata  = {16'b0, `w_byte, 8'b0};
                            m_data_byteen = 4'b0010;
                        end
                        2'b10: begin
                            m_data_wdata  = {8'b0, `w_byte, 16'b0};
                            m_data_byteen = 4'b0100;
                        end
                        2'b11: begin
                            m_data_wdata  = {`w_byte, 24'b0};
                            m_data_byteen = 4'b1000;
                        end
                    endcase
                end
                `DM_h, `DM_hu: begin
                    case (Addr[1])
                        1'b0: begin
                            m_data_wdata  = {16'b0, `w_half};
                            m_data_byteen = 4'b0011;
                        end
                        1'b1: begin
                            m_data_wdata  = {`w_half, 16'b0};
                            m_data_byteen = 4'b1100;
                        end
                    endcase
                end
                `DM_w: begin
                    m_data_wdata  = `w_word;
                    m_data_byteen = 4'b1111;
                end
                default: begin
                    m_data_wdata  = 32'd0;
                    m_data_byteen = 4'b0000;
                end
            endcase
        end else begin
            m_data_wdata  = 32'd0;
            m_data_byteen = 4'b0000;
        end
    end

    //load
    always @(*) begin
        case (DMOp)
            `DM_b:   RD = {{24{`r_byte_sign}}, `r_byte};
            `DM_bu:  RD = {{24{1'b0}}, `r_byte};
            `DM_h:   RD = {{16{`r_half_sign}}, `r_half};
            `DM_hu:  RD = {{16{1'b0}}, `r_half};
            `DM_w:   RD = `r_word;
            default: RD = `r_word;
        endcase
    end

endmodule
