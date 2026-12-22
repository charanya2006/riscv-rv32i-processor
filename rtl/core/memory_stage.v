//=============================================================================
// File: memory_stage.v
// Description: Memory (MEM) stage of the 5-stage RV32I pipeline.
//              Handles Byte/Halfword/Word alignment for Stores & Loads,
//              and Store Data Forwarding from WB stage.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef MEMORY_STAGE_V
`define MEMORY_STAGE_V

`include "rv32i_defs.vh"

module memory_stage (
    input  wire        mem_write_m_i,
    input  wire        mem_read_m_i,
    input  wire [2:0]  load_type_m_i,
    input  wire [1:0]  store_type_m_i,

    input  wire [31:0] alu_result_m_i,
    input  wire [31:0] write_data_m_i,
    input  wire [31:0] result_w_i,
    input  wire        forward_m_b_i,

    // Interface to Data Memory
    output wire [31:0] dmem_addr_o,
    output reg  [31:0] dmem_wdata_o,
    output reg  [3:0]  dmem_wmask_o,
    output wire        dmem_wen_o,
    output wire        dmem_ren_o,
    input  wire [31:0] dmem_rdata_i,

    // Formatted read data output to MEM/WB pipeline register
    output reg  [31:0] read_data_m_o
);

    wire [31:0] effective_write_data;
    wire [1:0]  byte_offset;

    assign dmem_addr_o = alu_result_m_i;
    assign byte_offset = alu_result_m_i[1:0];
    assign dmem_wen_o  = mem_write_m_i;
    assign dmem_ren_o  = mem_read_m_i;

    // Store data forwarding (WB -> MEM store forwarding)
    assign effective_write_data = (forward_m_b_i) ? result_w_i : write_data_m_i;

    // 1. Store Byte Mask & Data Alignment
    always @(*) begin
        if (!mem_write_m_i) begin
            dmem_wmask_o = 4'b0000;
            dmem_wdata_o = 32'b0;
        end else begin
            case (store_type_m_i)
                `ST_SB: begin
                    case (byte_offset)
                        2'b00: begin dmem_wmask_o = 4'b0001; dmem_wdata_o = {24'b0, effective_write_data[7:0]}; end
                        2'b01: begin dmem_wmask_o = 4'b0010; dmem_wdata_o = {16'b0, effective_write_data[7:0], 8'b0}; end
                        2'b10: begin dmem_wmask_o = 4'b0100; dmem_wdata_o = {8'b0, effective_write_data[7:0], 16'b0}; end
                        2'b11: begin dmem_wmask_o = 4'b1000; dmem_wdata_o = {effective_write_data[7:0], 24'b0}; end
                    endcase
                end
                `ST_SH: begin
                    if (byte_offset[1]) begin
                        dmem_wmask_o = 4'b1100;
                        dmem_wdata_o = {effective_write_data[15:0], 16'b0};
                    end else begin
                        dmem_wmask_o = 4'b0011;
                        dmem_wdata_o = {16'b0, effective_write_data[15:0]};
                    end
                end
                `ST_SW: begin
                    dmem_wmask_o = 4'b1111;
                    dmem_wdata_o = effective_write_data;
                end
                default: begin
                    dmem_wmask_o = 4'b0000;
                    dmem_wdata_o = 32'b0;
                end
            endcase
        end
    end

    // 2. Load Data Extraction & Extension
    always @(*) begin
        case (load_type_m_i)
            `LD_LB: begin
                case (byte_offset)
                    2'b00: read_data_m_o = {{24{dmem_rdata_i[7]}},  dmem_rdata_i[7:0]};
                    2'b01: read_data_m_o = {{24{dmem_rdata_i[15]}}, dmem_rdata_i[15:8]};
                    2'b10: read_data_m_o = {{24{dmem_rdata_i[23]}}, dmem_rdata_i[23:16]};
                    2'b11: read_data_m_o = {{24{dmem_rdata_i[31]}}, dmem_rdata_i[31:24]};
                endcase
            end
            `LD_LBU: begin
                case (byte_offset)
                    2'b00: read_data_m_o = {24'b0, dmem_rdata_i[7:0]};
                    2'b01: read_data_m_o = {24'b0, dmem_rdata_i[15:8]};
                    2'b10: read_data_m_o = {24'b0, dmem_rdata_i[23:16]};
                    2'b11: read_data_m_o = {24'b0, dmem_rdata_i[31:24]};
                endcase
            end
            `LD_LH: begin
                if (byte_offset[1]) begin
                    read_data_m_o = {{16{dmem_rdata_i[31]}}, dmem_rdata_i[31:16]};
                end else begin
                    read_data_m_o = {{16{dmem_rdata_i[15]}}, dmem_rdata_i[15:0]};
                end
            end
            `LD_LHU: begin
                if (byte_offset[1]) begin
                    read_data_m_o = {16'b0, dmem_rdata_i[31:16]};
                end else begin
                    read_data_m_o = {16'b0, dmem_rdata_i[15:0]};
                end
            end
            `LD_LW: begin
                read_data_m_o = dmem_rdata_i;
            end
            default: begin
                read_data_m_o = dmem_rdata_i;
            end
        endcase
    end

endmodule

`endif
