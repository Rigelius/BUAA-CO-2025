`include "macro.v"

`define w_word       WD[31:0]
`define w_half       WD[15:0]
`define w_byte       WD[7:0]

`define r_word       m_data_rdata[31:0]
`define r_half       m_data_rdata[16*Addr[1]+: 16]
`define r_byte       m_data_rdata[8*Addr[1:0]+: 8]
`define r_half_sign  m_data_rdata[16*Addr[1] + 15]
`define r_byte_sign  m_data_rdata[8*Addr[1:0] + 7]

module DM(
    input [2:0] DMOp,
    input DMWr,

    input [31:0] Addr,
    input [31:0] WD,
    input [31:0] m_data_rdata,

    output reg [3:0] m_data_byteen,
    output reg [31:0] m_data_wdata,
    output reg [31:0] RD
);

    always @(*) begin
        if(DMWr)begin
            case(DMOp)
            `DM_b,`DM_bu: begin
                case(Addr[1:0])
                    2'b00:begin
                        m_data_wdata={24'b0,`w_byte};
                        m_data_byteen=4'b0001;
                    end
                    2'b01:begin
                        m_data_wdata={16'b0,`w_byte,8'b0};
                        m_data_byteen=4'b0010;
                    end
                    2'b10:begin
                        m_data_wdata={8'b0,`w_byte,16'b0};
                        m_data_byteen=4'b0100;
                    end
                    2'b11:begin
                        m_data_wdata={`w_byte,24'b0};
                        m_data_byteen=4'b1000;
                    end
                endcase
            end
            `DM_h,`DM_hu: begin
                case(Addr[1])
                    1'b0:begin
                        m_data_wdata={16'b0,`w_half};
                        m_data_byteen=4'b0011;
                    end
                    1'b1:begin
                        m_data_wdata={`w_half,16'b0};
                        m_data_byteen=4'b1100;
                    end
                endcase
            end
            `DM_w: begin
                m_data_wdata=`w_word;
                m_data_byteen=4'b1111;
            end
            default:begin
                m_data_wdata=32'd0;
                m_data_byteen=4'b0000;
            end
            endcase
        end else begin
            m_data_wdata=32'd0;
            m_data_byteen=4'b0000;
        end
    end

    always @(*)begin
        case(DMOp)
            `DM_b:  RD = {{24{`r_byte_sign}}, `r_byte};
            `DM_bu: RD = {{24{1'b0}}, `r_byte};
            `DM_h:  RD = {{16{`r_half_sign}}, `r_half};
            `DM_hu: RD = {{16{1'b0}}, `r_half};
            `DM_w:  RD = `r_word;
            default:RD = `r_word;
        endcase
    end

endmodule