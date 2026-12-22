//=============================================================================
// File: rv32i_top.v
// Description: Top-Level RV32I Processor System integrating Core,
//              Instruction Memory, and Data Memory.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef RV32I_TOP_V
`define RV32I_TOP_V

`include "rv32i_defs.vh"
`include "rv32i_core.v"
`include "instruction_mem.v"
`include "data_mem.v"

module rv32i_top #(
    parameter IMEM_HEX  = "",
    parameter DMEM_HEX  = "",
    parameter MEM_DEPTH = 1024
)(
    input  wire        clk_i,
    input  wire        rst_ni,

    // Core Debug / Observation Ports
    output wire [31:0] debug_pc_f_o,
    output wire [31:0] debug_pc_d_o,
    output wire [31:0] debug_pc_e_o,
    output wire [31:0] debug_pc_m_o,
    output wire [31:0] debug_pc_w_o,
    output wire        debug_reg_write_w_o,
    output wire [4:0]  debug_rd_w_o,
    output wire [31:0] debug_result_w_o,
    output wire        debug_stall_o,
    output wire        debug_flush_o
);

    wire [31:0] imem_addr;
    wire [31:0] imem_rdata;
    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire [3:0]  dmem_wmask;
    wire        dmem_wen;
    wire        dmem_ren;
    wire [31:0] dmem_rdata;

    rv32i_core u_core (
        .clk_i              (clk_i),
        .rst_ni             (rst_ni),
        .imem_addr_o        (imem_addr),
        .imem_rdata_i       (imem_rdata),
        .dmem_addr_o        (dmem_addr),
        .dmem_wdata_o       (dmem_wdata),
        .dmem_wmask_o       (dmem_wmask),
        .dmem_wen_o         (dmem_wen),
        .dmem_ren_o         (dmem_ren),
        .dmem_rdata_i       (dmem_rdata),
        .debug_pc_f_o       (debug_pc_f_o),
        .debug_pc_d_o       (debug_pc_d_o),
        .debug_pc_e_o       (debug_pc_e_o),
        .debug_pc_m_o       (debug_pc_m_o),
        .debug_pc_w_o       (debug_pc_w_o),
        .debug_reg_write_w_o(debug_reg_write_w_o),
        .debug_rd_w_o       (debug_rd_w_o),
        .debug_result_w_o   (debug_result_w_o),
        .debug_stall_o      (debug_stall_o),
        .debug_flush_o      (debug_flush_o)
    );

    instruction_mem #(
        .MEM_DEPTH(MEM_DEPTH),
        .HEX_FILE (IMEM_HEX)
    ) u_imem (
        .clk_i  (clk_i),
        .addr_i (imem_addr),
        .rdata_o(imem_rdata)
    );

    data_mem #(
        .MEM_DEPTH(MEM_DEPTH),
        .HEX_FILE (DMEM_HEX)
    ) u_dmem (
        .clk_i  (clk_i),
        .rst_ni (rst_ni),
        .addr_i (dmem_addr),
        .wdata_i(dmem_wdata),
        .wmask_i(dmem_wmask),
        .wen_i  (dmem_wen),
        .ren_i  (dmem_ren),
        .rdata_o(dmem_rdata)
    );

endmodule

`endif
