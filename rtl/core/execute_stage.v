//=============================================================================
// File: execute_stage.v
// Description: Execute (EX) stage of the 5-stage RV32I pipeline.
//              Contains Forwarding Multiplexers, ALU, Branch Unit,
//              and Branch/Jump Target Address Adder.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef EXECUTE_STAGE_V
`define EXECUTE_STAGE_V

`include "rv32i_defs.vh"
`include "alu.v"
`include "branch_unit.v"

module execute_stage (
    input  wire        branch_e_i,
    input  wire [2:0]  branch_type_e_i,
    input  wire        jump_e_i,
    input  wire        jalr_e_i,
    input  wire [3:0]  alu_op_e_i,
    input  wire        alu_src_a_e_i,
    input  wire        alu_src_b_e_i,

    input  wire [31:0] rd1_e_i,
    input  wire [31:0] rd2_e_i,
    input  wire [31:0] imm_ext_e_i,
    input  wire [31:0] pc_e_i,
    input  wire [31:0] pc_plus4_e_i,

    // Forwarded values from MEM and WB stages
    input  wire [31:0] alu_result_m_i,
    input  wire [31:0] result_w_i,
    input  wire [1:0]  forward_a_e_i,
    input  wire [1:0]  forward_b_e_i,

    // Outputs to EX/MEM pipeline register
    output wire [31:0] alu_result_e_o,
    output wire [31:0] write_data_e_o,

    // Branch / Jump control to Fetch and Hazard Units
    output wire        pc_src_e_o,
    output wire [31:0] pc_target_e_o
);

    reg  [31:0] src_a_fwd;
    reg  [31:0] src_b_fwd;
    wire [31:0] alu_in_a;
    wire [31:0] alu_in_b;
    wire        branch_taken;
    wire [31:0] branch_pc_target;
    wire [31:0] jalr_target;

    // 1. Forwarding Mux for Operand A
    always @(*) begin
        case (forward_a_e_i)
            `FWD_NONE: src_a_fwd = rd1_e_i;
            `FWD_WB:   src_a_fwd = result_w_i;
            `FWD_MEM:  src_a_fwd = alu_result_m_i;
            default:   src_a_fwd = rd1_e_i;
        endcase
    end

    // 2. Forwarding Mux for Operand B
    always @(*) begin
        case (forward_b_e_i)
            `FWD_NONE: src_b_fwd = rd2_e_i;
            `FWD_WB:   src_b_fwd = result_w_i;
            `FWD_MEM:  src_b_fwd = alu_result_m_i;
            default:   src_b_fwd = rd2_e_i;
        endcase
    end

    assign write_data_e_o = src_b_fwd;

    // 3. ALU Input A & B Multiplexers
    assign alu_in_a = (alu_src_a_e_i == `ALU_SRC_A_PC)  ? pc_e_i      : src_a_fwd;
    assign alu_in_b = (alu_src_b_e_i == `ALU_SRC_B_IMM) ? imm_ext_e_i : src_b_fwd;

    // 4. ALU Instantiation
    alu u_alu (
        .a_i        (alu_in_a),
        .b_i        (alu_in_b),
        .alu_op_i   (alu_op_e_i),
        .result_o   (alu_result_e_o),
        .zero_o     (),
        .negative_o (),
        .carry_o    (),
        .overflow_o ()
    );

    // 5. Branch Condition Unit
    branch_unit u_branch_unit (
        .src_a_i       (src_a_fwd),
        .src_b_i       (src_b_fwd),
        .branch_type_i (branch_type_e_i),
        .branch_en_i   (branch_e_i),
        .branch_taken_o(branch_taken)
    );

    // 6. Target Address Calculation
    assign branch_pc_target = pc_e_i + imm_ext_e_i;
    assign jalr_target      = (src_a_fwd + imm_ext_e_i) & ~32'd1;

    assign pc_target_e_o = (jalr_e_i) ? jalr_target : branch_pc_target;
    assign pc_src_e_o    = jump_e_i || (branch_e_i && branch_taken);

endmodule

`endif
