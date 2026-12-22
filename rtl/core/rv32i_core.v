//=============================================================================
// File: rv32i_core.v
// Description: Top-level synthesizable 5-Stage Pipelined RV32I Processor Core.
//              Integrates IF, ID, EX, MEM, WB stages, pipeline registers,
//              data forwarding, load-use hazard detection, and branch flushing.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef RV32I_CORE_V
`define RV32I_CORE_V

`include "rv32i_defs.vh"
`include "fetch_stage.v"
`include "if_id_reg.v"
`include "decode_stage.v"
`include "id_ex_reg.v"
`include "execute_stage.v"
`include "ex_mem_reg.v"
`include "memory_stage.v"
`include "mem_wb_reg.v"
`include "writeback_stage.v"
`include "hazard_unit.v"

module rv32i_core (
    input  wire        clk_i,
    input  wire        rst_ni,

    // Instruction Memory Interface
    output wire [31:0] imem_addr_o,
    input  wire [31:0] imem_rdata_i,

    // Data Memory Interface
    output wire [31:0] dmem_addr_o,
    output wire [31:0] dmem_wdata_o,
    output wire [3:0]  dmem_wmask_o,
    output wire        dmem_wen_o,
    output wire        dmem_ren_o,
    input  wire [31:0] dmem_rdata_i,

    // Core Status / Debug Visibility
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

    // Hazard Controls
    wire [1:0]  forward_a_e;
    wire [1:0]  forward_b_e;
    wire        forward_m_b;
    wire        stall_f;
    wire        stall_d;
    wire        flush_d;
    wire        flush_e;

    // Fetch Stage (IF)
    wire [31:0] pc_f;
    wire [31:0] pc_plus4_f;

    // Decode Stage (ID)
    wire [31:0] pc_d;
    wire [31:0] pc_plus4_d;
    wire [31:0] instr_d;
    wire        reg_write_d;
    wire [1:0]  result_src_d;
    wire        mem_write_d;
    wire        mem_read_d;
    wire        branch_d;
    wire [2:0]  branch_type_d;
    wire        jump_d;
    wire        jalr_d;
    wire [3:0]  alu_op_d;
    wire        alu_src_a_d;
    wire        alu_src_b_d;
    wire [2:0]  load_type_d;
    wire [1:0]  store_type_d;
    wire [31:0] rd1_d;
    wire [31:0] rd2_d;
    wire [31:0] imm_ext_d;
    wire [4:0]  rs1_d;
    wire [4:0]  rs2_d;
    wire [4:0]  rd_d;
    wire        rs1_used_d;
    wire        rs2_used_d;
    wire        illegal_instr_d;

    // Execute Stage (EX)
    wire        reg_write_e;
    wire [1:0]  result_src_e;
    wire        mem_write_e;
    wire        mem_read_e;
    wire        branch_e;
    wire [2:0]  branch_type_e;
    wire        jump_e;
    wire        jalr_e;
    wire [3:0]  alu_op_e;
    wire        alu_src_a_e;
    wire        alu_src_b_e;
    wire [2:0]  load_type_e;
    wire [1:0]  store_type_e;
    wire [31:0] rd1_e;
    wire [31:0] rd2_e;
    wire [31:0] imm_ext_e;
    wire [31:0] pc_e;
    wire [31:0] pc_plus4_e;
    wire [4:0]  rs1_e;
    wire [4:0]  rs2_e;
    wire [4:0]  rd_e;
    wire [31:0] alu_result_e;
    wire [31:0] write_data_e;
    wire        pc_src_e;
    wire [31:0] pc_target_e;

    // Memory Stage (MEM)
    wire        reg_write_m;
    wire [1:0]  result_src_m;
    wire        mem_write_m;
    wire        mem_read_m;
    wire [2:0]  load_type_m;
    wire [1:0]  store_type_m;
    wire [31:0] alu_result_m;
    wire [31:0] write_data_m;
    wire [4:0]  rd_m;
    wire [4:0]  rs2_m;
    wire [31:0] pc_plus4_m;
    wire [31:0] read_data_m;

    // Writeback Stage (WB)
    wire        reg_write_w_ctrl;
    wire [1:0]  result_src_w;
    wire [31:0] alu_result_w;
    wire [31:0] read_data_w;
    wire [4:0]  rd_w;
    wire [31:0] pc_plus4_w;
    wire        reg_write_w;
    wire [31:0] result_w;

    // PC propagation registers for full architectural debug tracking
    reg [31:0] pc_m_reg;
    reg [31:0] pc_w_reg;

    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            pc_m_reg <= 32'b0;
            pc_w_reg <= 32'b0;
        end else begin
            pc_m_reg <= pc_e;
            pc_w_reg <= pc_m_reg;
        end
    end

    assign imem_addr_o = pc_f;

    // 1. Fetch Stage & IF/ID Pipeline Register
    fetch_stage u_fetch_stage (
        .clk_i        (clk_i),
        .rst_ni       (rst_ni),
        .stall_f_i    (stall_f),
        .pc_src_e_i   (pc_src_e),
        .pc_target_e_i(pc_target_e),
        .pc_f_o       (pc_f),
        .pc_plus4_f_o (pc_plus4_f)
    );

    if_id_reg u_if_id_reg (
        .clk_i       (clk_i),
        .rst_ni      (rst_ni),
        .stall_d_i   (stall_d),
        .flush_d_i   (flush_d),
        .pc_f_i      (pc_f),
        .pc_plus4_f_i(pc_plus4_f),
        .instr_f_i   (imem_rdata_i),
        .pc_d_o      (pc_d),
        .pc_plus4_d_o(pc_plus4_d),
        .instr_d_o   (instr_d)
    );

    // 2. Decode Stage & ID/EX Pipeline Register
    decode_stage u_decode_stage (
        .clk_i            (clk_i),
        .rst_ni           (rst_ni),
        .instr_d_i        (instr_d),
        .pc_d_i           (pc_d),
        .pc_plus4_d_i     (pc_plus4_d),
        .reg_write_w_i    (reg_write_w),
        .rd_w_i           (rd_w),
        .result_w_i       (result_w),
        .reg_write_d_o    (reg_write_d),
        .result_src_d_o   (result_src_d),
        .mem_write_d_o    (mem_write_d),
        .mem_read_d_o     (mem_read_d),
        .branch_d_o       (branch_d),
        .branch_type_d_o  (branch_type_d),
        .jump_d_o         (jump_d),
        .jalr_d_o         (jalr_d),
        .alu_op_d_o       (alu_op_d),
        .alu_src_a_d_o    (alu_src_a_d),
        .alu_src_b_d_o    (alu_src_b_d),
        .load_type_d_o    (load_type_d),
        .store_type_d_o   (store_type_d),
        .rd1_d_o          (rd1_d),
        .rd2_d_o          (rd2_d),
        .imm_ext_d_o      (imm_ext_d),
        .rs1_d_o          (rs1_d),
        .rs2_d_o          (rs2_d),
        .rd_d_o           (rd_d),
        .rs1_used_d_o     (rs1_used_d),
        .rs2_used_d_o     (rs2_used_d),
        .illegal_instr_d_o(illegal_instr_d)
    );

    id_ex_reg u_id_ex_reg (
        .clk_i           (clk_i),
        .rst_ni          (rst_ni),
        .flush_e_i       (flush_e),
        .reg_write_d_i   (reg_write_d),
        .result_src_d_i  (result_src_d),
        .mem_write_d_i   (mem_write_d),
        .mem_read_d_i    (mem_read_d),
        .branch_d_i      (branch_d),
        .branch_type_d_i (branch_type_d),
        .jump_d_i        (jump_d),
        .jalr_d_i        (jalr_d),
        .alu_op_d_i      (alu_op_d),
        .alu_src_a_d_i   (alu_src_a_d),
        .alu_src_b_d_i   (alu_src_b_d),
        .load_type_d_i   (load_type_d),
        .store_type_d_i  (store_type_d),
        .rd1_d_i         (rd1_d),
        .rd2_d_i         (rd2_d),
        .imm_ext_d_i     (imm_ext_d),
        .pc_d_i          (pc_d),
        .pc_plus4_d_i    (pc_plus4_d),
        .rs1_d_i         (rs1_d),
        .rs2_d_i         (rs2_d),
        .rd_d_i          (rd_d),
        .reg_write_e_o   (reg_write_e),
        .result_src_e_o  (result_src_e),
        .mem_write_e_o   (mem_write_e),
        .mem_read_e_o    (mem_read_e),
        .branch_e_o      (branch_e),
        .branch_type_e_o (branch_type_e),
        .jump_e_o        (jump_e),
        .jalr_e_o        (jalr_e),
        .alu_op_e_o      (alu_op_e),
        .alu_src_a_e_o   (alu_src_a_e),
        .alu_src_b_e_o   (alu_src_b_e),
        .load_type_e_o   (load_type_e),
        .store_type_e_o  (store_type_e),
        .rd1_e_o         (rd1_e),
        .rd2_e_o         (rd2_e),
        .imm_ext_e_o     (imm_ext_e),
        .pc_e_o          (pc_e),
        .pc_plus4_e_o    (pc_plus4_e),
        .rs1_e_o         (rs1_e),
        .rs2_e_o         (rs2_e),
        .rd_e_o          (rd_e)
    );

    // 3. Execute Stage & EX/MEM Pipeline Register
    execute_stage u_execute_stage (
        .branch_e_i      (branch_e),
        .branch_type_e_i (branch_type_e),
        .jump_e_i        (jump_e),
        .jalr_e_i        (jalr_e),
        .alu_op_e_i      (alu_op_e),
        .alu_src_a_e_i   (alu_src_a_e),
        .alu_src_b_e_i   (alu_src_b_e),
        .rd1_e_i         (rd1_e),
        .rd2_e_i         (rd2_e),
        .imm_ext_e_i     (imm_ext_e),
        .pc_e_i          (pc_e),
        .pc_plus4_e_i    (pc_plus4_e),
        .alu_result_m_i  (alu_result_m),
        .result_w_i      (result_w),
        .forward_a_e_i   (forward_a_e),
        .forward_b_e_i   (forward_b_e),
        .alu_result_e_o  (alu_result_e),
        .write_data_e_o  (write_data_e),
        .pc_src_e_o      (pc_src_e),
        .pc_target_e_o   (pc_target_e)
    );

    ex_mem_reg u_ex_mem_reg (
        .clk_i          (clk_i),
        .rst_ni         (rst_ni),
        .reg_write_e_i  (reg_write_e),
        .result_src_e_i (result_src_e),
        .mem_write_e_i  (mem_write_e),
        .mem_read_e_i   (mem_read_e),
        .load_type_e_i  (load_type_e),
        .store_type_e_i (store_type_e),
        .alu_result_e_i (alu_result_e),
        .write_data_e_i (write_data_e),
        .rd_e_i         (rd_e),
        .rs2_e_i        (rs2_e),
        .pc_plus4_e_i   (pc_plus4_e),
        .reg_write_m_o  (reg_write_m),
        .result_src_m_o (result_src_m),
        .mem_write_m_o  (mem_write_m),
        .mem_read_m_o   (mem_read_m),
        .load_type_m_o  (load_type_m),
        .store_type_m_o (store_type_m),
        .alu_result_m_o (alu_result_m),
        .write_data_m_o (write_data_m),
        .rd_m_o         (rd_m),
        .rs2_m_o        (rs2_m),
        .pc_plus4_m_o   (pc_plus4_m)
    );

    // 4. Memory Stage & MEM/WB Pipeline Register
    memory_stage u_memory_stage (
        .mem_write_m_i  (mem_write_m),
        .mem_read_m_i   (mem_read_m),
        .load_type_m_i  (load_type_m),
        .store_type_m_i (store_type_m),
        .alu_result_m_i (alu_result_m),
        .write_data_m_i (write_data_m),
        .result_w_i     (result_w),
        .forward_m_b_i  (forward_m_b),
        .dmem_addr_o    (dmem_addr_o),
        .dmem_wdata_o   (dmem_wdata_o),
        .dmem_wmask_o   (dmem_wmask_o),
        .dmem_wen_o     (dmem_wen_o),
        .dmem_ren_o     (dmem_ren_o),
        .dmem_rdata_i   (dmem_rdata_i),
        .read_data_m_o  (read_data_m)
    );

    mem_wb_reg u_mem_wb_reg (
        .clk_i          (clk_i),
        .rst_ni         (rst_ni),
        .reg_write_m_i  (reg_write_m),
        .result_src_m_i (result_src_m),
        .alu_result_m_i (alu_result_m),
        .read_data_m_i  (read_data_m),
        .rd_m_i         (rd_m),
        .pc_plus4_m_i   (pc_plus4_m),
        .reg_write_w_o  (reg_write_w_ctrl),
        .result_src_w_o (result_src_w),
        .alu_result_w_o (alu_result_w),
        .read_data_w_o  (read_data_w),
        .rd_w_o         (rd_w),
        .pc_plus4_w_o   (pc_plus4_w)
    );

    // 5. Writeback Stage
    writeback_stage u_writeback_stage (
        .reg_write_w_i  (reg_write_w_ctrl),
        .result_src_w_i (result_src_w),
        .alu_result_w_i (alu_result_w),
        .read_data_w_i  (read_data_w),
        .pc_plus4_w_i   (pc_plus4_w),
        .rd_w_i         (rd_w),
        .reg_write_w_o  (reg_write_w),
        .rd_w_o         (),
        .result_w_o     (result_w)
    );

    // 6. Hazard & Forwarding Unit
    hazard_unit u_hazard_unit (
        .rs1_d_i      (rs1_d),
        .rs2_d_i      (rs2_d),
        .rs1_used_d_i (rs1_used_d),
        .rs2_used_d_i (rs2_used_d),
        .rs1_e_i      (rs1_e),
        .rs2_e_i      (rs2_e),
        .rd_e_i       (rd_e),
        .mem_read_e_i (mem_read_e),
        .pc_src_e_i   (pc_src_e),
        .rd_m_i       (rd_m),
        .rs2_m_i      (rs2_m),
        .reg_write_m_i(reg_write_m),
        .mem_write_m_i(mem_write_m),
        .rd_w_i       (rd_w),
        .reg_write_w_i(reg_write_w),
        .forward_a_e_o(forward_a_e),
        .forward_b_e_o(forward_b_e),
        .forward_m_b_o(forward_m_b),
        .stall_f_o    (stall_f),
        .stall_d_o    (stall_d),
        .flush_d_o    (flush_d),
        .flush_e_o    (flush_e)
    );

    // Debug Outputs
    assign debug_pc_f_o        = pc_f;
    assign debug_pc_d_o        = pc_d;
    assign debug_pc_e_o        = pc_e;
    assign debug_pc_m_o        = pc_m_reg;
    assign debug_pc_w_o        = pc_w_reg;
    assign debug_reg_write_w_o = reg_write_w;
    assign debug_rd_w_o        = rd_w;
    assign debug_result_w_o    = result_w;
    assign debug_stall_o       = stall_f;
    assign debug_flush_o       = flush_d;

endmodule

`endif
