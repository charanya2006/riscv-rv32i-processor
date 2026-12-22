//=============================================================================
// File: decode_stage.v
// Description: Instruction Decode (ID) stage of the 5-stage RV32I pipeline.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef DECODE_STAGE_V
`define DECODE_STAGE_V

`include "rv32i_defs.vh"
`include "control_unit.v"
`include "register_file.v"
`include "imm_gen.v"

module decode_stage (
    input  wire        clk_i,
    input  wire        rst_ni,
    input  wire [31:0] instr_d_i,
    input  wire [31:0] pc_d_i,
    input  wire [31:0] pc_plus4_d_i,

    // Writeback interface from WB stage
    input  wire        reg_write_w_i,
    input  wire [4:0]  rd_w_i,
    input  wire [31:0] result_w_i,

    // Decoded control signals & operands for pipeline
    output wire        reg_write_d_o,
    output wire [1:0]  result_src_d_o,
    output wire        mem_write_d_o,
    output wire        mem_read_d_o,
    output wire        branch_d_o,
    output wire [2:0]  branch_type_d_o,
    output wire        jump_d_o,
    output wire        jalr_d_o,
    output wire [3:0]  alu_op_d_o,
    output wire        alu_src_a_d_o,
    output wire        alu_src_b_d_o,
    output wire [2:0]  load_type_d_o,
    output wire [1:0]  store_type_d_o,

    output wire [31:0] rd1_d_o,
    output wire [31:0] rd2_d_o,
    output wire [31:0] imm_ext_d_o,
    output wire [4:0]  rs1_d_o,
    output wire [4:0]  rs2_d_o,
    output wire [4:0]  rd_d_o,
    output reg         rs1_used_d_o,
    output reg         rs2_used_d_o,
    output wire        illegal_instr_d_o
);

    wire [6:0] opcode;
    wire [2:0] funct3;
    wire [6:0] funct7;
    wire [2:0] imm_src;

    assign opcode  = instr_d_i[6:0];
    assign rd_d_o  = instr_d_i[11:7];
    assign funct3  = instr_d_i[14:12];
    assign rs1_d_o = instr_d_i[19:15];
    assign rs2_d_o = instr_d_i[24:20];
    assign funct7  = instr_d_i[31:25];

    always @(*) begin
        case (opcode)
            `OPCODE_R_TYPE: begin
                rs1_used_d_o = 1'b1;
                rs2_used_d_o = 1'b1;
            end
            `OPCODE_I_TYPE, `OPCODE_LOAD, `OPCODE_JALR: begin
                rs1_used_d_o = 1'b1;
                rs2_used_d_o = 1'b0;
            end
            `OPCODE_STORE, `OPCODE_BRANCH: begin
                rs1_used_d_o = 1'b1;
                rs2_used_d_o = 1'b1;
            end
            `OPCODE_LUI, `OPCODE_AUIPC, `OPCODE_JAL: begin
                rs1_used_d_o = 1'b0;
                rs2_used_d_o = 1'b0;
            end
            default: begin
                rs1_used_d_o = 1'b0;
                rs2_used_d_o = 1'b0;
            end
        endcase
    end

    control_unit u_control (
        .opcode_i        (opcode),
        .funct3_i        (funct3),
        .funct7_i        (funct7),
        .reg_write_o     (reg_write_d_o),
        .result_src_o    (result_src_d_o),
        .mem_write_o     (mem_write_d_o),
        .mem_read_o      (mem_read_d_o),
        .branch_o        (branch_d_o),
        .branch_type_o   (branch_type_d_o),
        .jump_o          (jump_d_o),
        .jalr_o          (jalr_d_o),
        .alu_op_o        (alu_op_d_o),
        .alu_src_a_o     (alu_src_a_d_o),
        .alu_src_b_o     (alu_src_b_d_o),
        .load_type_o     (load_type_d_o),
        .store_type_o    (store_type_d_o),
        .imm_src_o       (imm_src),
        .illegal_instr_o (illegal_instr_d_o)
    );

    register_file u_rf (
        .clk_i   (clk_i),
        .rst_ni  (rst_ni),
        .we_i    (reg_write_w_i),
        .waddr_i (rd_w_i),
        .wdata_i (result_w_i),
        .raddr1_i(rs1_d_o),
        .rdata1_o(rd1_d_o),
        .raddr2_i(rs2_d_o),
        .rdata2_o(rd2_d_o)
    );

    imm_gen u_imm_gen (
        .instr_i   (instr_d_i),
        .imm_src_i (imm_src),
        .imm_o     (imm_ext_d_o)
    );

endmodule

`endif
