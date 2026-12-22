//=============================================================================
// File: hazard_unit.v
// Description: Hazard Detection & Forwarding Unit for 5-stage RV32I Processor.
//              Handles:
//              1. Data forwarding (MEM->EX, WB->EX, WB->MEM store forwarding)
//              2. Load-use hazard stalling (stalls IF/ID, flushes ID/EX)
//              3. Control hazard branch/jump flushing (flushes IF/ID and ID/EX)
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef HAZARD_UNIT_V
`define HAZARD_UNIT_V

`include "rv32i_defs.vh"

module hazard_unit (
    // Source registers from ID stage
    input  wire [4:0] rs1_d_i,
    input  wire [4:0] rs2_d_i,
    input  wire       rs1_used_d_i,
    input  wire       rs2_used_d_i,

    // Pipeline registers for EX stage
    input  wire [4:0] rs1_e_i,
    input  wire [4:0] rs2_e_i,
    input  wire [4:0] rd_e_i,
    input  wire       mem_read_e_i,
    input  wire       pc_src_e_i,

    // Pipeline registers for MEM stage
    input  wire [4:0] rd_m_i,
    input  wire [4:0] rs2_m_i,
    input  wire       reg_write_m_i,
    input  wire       mem_write_m_i,

    // Pipeline registers for WB stage
    input  wire [4:0] rd_w_i,
    input  wire       reg_write_w_i,

    // Forwarding controls
    output reg  [1:0] forward_a_e_o,
    output reg  [1:0] forward_b_e_o,
    output reg        forward_m_b_o,

    // Pipeline stall and flush controls
    output wire       stall_f_o,
    output wire       stall_d_o,
    output wire       flush_d_o,
    output wire       flush_e_o
);

    reg load_use_hazard;

    // 1. Data Forwarding to EX Stage Operand A
    always @(*) begin
        if (reg_write_m_i && (rd_m_i != 5'd0) && (rd_m_i == rs1_e_i)) begin
            forward_a_e_o = `FWD_MEM;
        end else if (reg_write_w_i && (rd_w_i != 5'd0) && (rd_w_i == rs1_e_i)) begin
            forward_a_e_o = `FWD_WB;
        end else begin
            forward_a_e_o = `FWD_NONE;
        end
    end

    // 2. Data Forwarding to EX Stage Operand B
    always @(*) begin
        if (reg_write_m_i && (rd_m_i != 5'd0) && (rd_m_i == rs2_e_i)) begin
            forward_b_e_o = `FWD_MEM;
        end else if (reg_write_w_i && (rd_w_i != 5'd0) && (rd_w_i == rs2_e_i)) begin
            forward_b_e_o = `FWD_WB;
        end else begin
            forward_b_e_o = `FWD_NONE;
        end
    end

    // 3. Store Data Forwarding in MEM Stage (WB -> MEM)
    always @(*) begin
        if (mem_write_m_i && reg_write_w_i && (rd_w_i != 5'd0) && (rd_w_i == rs2_m_i)) begin
            forward_m_b_o = 1'b1;
        end else begin
            forward_m_b_o = 1'b0;
        end
    end

    // 4. Load-Use Hazard Detection
    always @(*) begin
        load_use_hazard = mem_read_e_i && (rd_e_i != 5'd0) &&
                          ((rs1_used_d_i && (rd_e_i == rs1_d_i)) ||
                           (rs2_used_d_i && (rd_e_i == rs2_d_i)));
    end

    // 5. Stall and Flush Control
    assign stall_f_o = load_use_hazard;
    assign stall_d_o = load_use_hazard;
    assign flush_d_o = pc_src_e_i;
    assign flush_e_o = load_use_hazard || pc_src_e_i;

endmodule

`endif
