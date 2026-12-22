//=============================================================================
// File: control_unit.v
// Description: Main Decoder & ALU Decoder for RV32I Processor.
//              Generates all control signals for the 5-stage pipeline.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef CONTROL_UNIT_V
`define CONTROL_UNIT_V

`include "rv32i_defs.vh"

module control_unit (
    input  wire [6:0] opcode_i,
    input  wire [2:0] funct3_i,
    input  wire [6:0] funct7_i,
    output reg        reg_write_o,
    output reg  [1:0] result_src_o,
    output reg        mem_write_o,
    output reg        mem_read_o,
    output reg        branch_o,
    output reg  [2:0] branch_type_o,
    output reg        jump_o,
    output reg        jalr_o,
    output reg  [3:0] alu_op_o,
    output reg        alu_src_a_o,
    output reg        alu_src_b_o,
    output reg  [2:0] load_type_o,
    output reg  [1:0] store_type_o,
    output reg  [2:0] imm_src_o,
    output reg        illegal_instr_o
);

    always @(*) begin
        // Default control signal assignments (NOP state)
        reg_write_o     = 1'b0;
        result_src_o    = `RES_ALU;
        mem_write_o     = 1'b0;
        mem_read_o      = 1'b0;
        branch_o        = 1'b0;
        branch_type_o   = `BR_BEQ;
        jump_o          = 1'b0;
        jalr_o          = 1'b0;
        alu_op_o        = `ALU_ADD;
        alu_src_a_o     = `ALU_SRC_A_RS1;
        alu_src_b_o     = `ALU_SRC_B_RS2;
        load_type_o     = `LD_LW;
        store_type_o    = `ST_SW;
        imm_src_o       = `IMM_I;
        illegal_instr_o = 1'b0;

        case (opcode_i)
            `OPCODE_R_TYPE: begin
                reg_write_o  = 1'b1;
                result_src_o = `RES_ALU;
                alu_src_a_o  = `ALU_SRC_A_RS1;
                alu_src_b_o  = `ALU_SRC_B_RS2;
                case (funct3_i)
                    3'b000: alu_op_o = (funct7_i[5]) ? `ALU_SUB : `ALU_ADD;
                    3'b001: alu_op_o = `ALU_SLL;
                    3'b010: alu_op_o = `ALU_SLT;
                    3'b011: alu_op_o = `ALU_SLTU;
                    3'b100: alu_op_o = `ALU_XOR;
                    3'b101: alu_op_o = (funct7_i[5]) ? `ALU_SRA : `ALU_SRL;
                    3'b110: alu_op_o = `ALU_OR;
                    3'b111: alu_op_o = `ALU_AND;
                    default: illegal_instr_o = 1'b1;
                endcase
            end

            `OPCODE_I_TYPE: begin
                reg_write_o  = 1'b1;
                result_src_o = `RES_ALU;
                alu_src_a_o  = `ALU_SRC_A_RS1;
                alu_src_b_o  = `ALU_SRC_B_IMM;
                imm_src_o    = `IMM_I;
                case (funct3_i)
                    3'b000: alu_op_o = `ALU_ADD;
                    3'b001: alu_op_o = `ALU_SLL;
                    3'b010: alu_op_o = `ALU_SLT;
                    3'b011: alu_op_o = `ALU_SLTU;
                    3'b100: alu_op_o = `ALU_XOR;
                    3'b101: alu_op_o = (funct7_i[5]) ? `ALU_SRA : `ALU_SRL;
                    3'b110: alu_op_o = `ALU_OR;
                    3'b111: alu_op_o = `ALU_AND;
                    default: illegal_instr_o = 1'b1;
                endcase
            end

            `OPCODE_LOAD: begin
                reg_write_o  = 1'b1;
                result_src_o = `RES_MEM;
                mem_read_o   = 1'b1;
                alu_src_a_o  = `ALU_SRC_A_RS1;
                alu_src_b_o  = `ALU_SRC_B_IMM;
                alu_op_o     = `ALU_ADD;
                imm_src_o    = `IMM_I;
                case (funct3_i)
                    3'b000: load_type_o = `LD_LB;
                    3'b001: load_type_o = `LD_LH;
                    3'b010: load_type_o = `LD_LW;
                    3'b100: load_type_o = `LD_LBU;
                    3'b101: load_type_o = `LD_LHU;
                    default: illegal_instr_o = 1'b1;
                endcase
            end

            `OPCODE_STORE: begin
                mem_write_o = 1'b1;
                alu_src_a_o = `ALU_SRC_A_RS1;
                alu_src_b_o = `ALU_SRC_B_IMM;
                alu_op_o    = `ALU_ADD;
                imm_src_o   = `IMM_S;
                case (funct3_i)
                    3'b000: store_type_o = `ST_SB;
                    3'b001: store_type_o = `ST_SH;
                    3'b010: store_type_o = `ST_SW;
                    default: illegal_instr_o = 1'b1;
                endcase
            end

            `OPCODE_BRANCH: begin
                branch_o    = 1'b1;
                alu_src_a_o = `ALU_SRC_A_RS1;
                alu_src_b_o = `ALU_SRC_B_RS2;
                alu_op_o    = `ALU_SUB;
                imm_src_o   = `IMM_B;
                case (funct3_i)
                    3'b000: branch_type_o = `BR_BEQ;
                    3'b001: branch_type_o = `BR_BNE;
                    3'b100: branch_type_o = `BR_BLT;
                    3'b101: branch_type_o = `BR_BGE;
                    3'b110: branch_type_o = `BR_BLTU;
                    3'b111: branch_type_o = `BR_BGEU;
                    default: illegal_instr_o = 1'b1;
                endcase
            end

            `OPCODE_JAL: begin
                reg_write_o  = 1'b1;
                result_src_o = `RES_PC4;
                jump_o       = 1'b1;
                alu_src_a_o  = `ALU_SRC_A_PC;
                alu_src_b_o  = `ALU_SRC_B_IMM;
                alu_op_o     = `ALU_ADD;
                imm_src_o    = `IMM_J;
            end

            `OPCODE_JALR: begin
                reg_write_o  = 1'b1;
                result_src_o = `RES_PC4;
                jump_o       = 1'b1;
                jalr_o       = 1'b1;
                alu_src_a_o  = `ALU_SRC_A_RS1;
                alu_src_b_o  = `ALU_SRC_B_IMM;
                alu_op_o     = `ALU_ADD;
                imm_src_o    = `IMM_I;
            end

            `OPCODE_LUI: begin
                reg_write_o  = 1'b1;
                result_src_o = `RES_ALU;
                alu_src_b_o  = `ALU_SRC_B_IMM;
                alu_op_o     = `ALU_PASS_B;
                imm_src_o    = `IMM_U;
            end

            `OPCODE_AUIPC: begin
                reg_write_o  = 1'b1;
                result_src_o = `RES_ALU;
                alu_src_a_o  = `ALU_SRC_A_PC;
                alu_src_b_o  = `ALU_SRC_B_IMM;
                alu_op_o     = `ALU_ADD;
                imm_src_o    = `IMM_U;
            end

            `OPCODE_FENCE, `OPCODE_SYSTEM: begin
                reg_write_o = 1'b0;
            end

            default: begin
                illegal_instr_o = 1'b1;
            end
        endcase
    end

endmodule

`endif
