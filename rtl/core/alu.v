//=============================================================================
// File: alu.v
// Description: Synthesizable 32-bit Arithmetic Logic Unit for RV32I
// Supports: ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND, PASS_B
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef ALU_V
`define ALU_V

`include "rv32i_defs.vh"

module alu (
    input  wire [31:0] a_i,
    input  wire [31:0] b_i,
    input  wire [3:0]  alu_op_i,
    output reg  [31:0] result_o,
    output wire        zero_o,
    output wire        negative_o,
    output wire        carry_o,
    output wire        overflow_o
);

    reg  [32:0] sum_extended;
    wire [4:0]  shamt;

    assign shamt = b_i[4:0];

    // Compute adder/subtractor result with carry-out
    always @(*) begin
        if (alu_op_i == `ALU_SUB || alu_op_i == `ALU_SLT || alu_op_i == `ALU_SLTU) begin
            sum_extended = {1'b0, a_i} + {1'b0, ~b_i} + 33'd1;
        end else begin
            sum_extended = {1'b0, a_i} + {1'b0, b_i};
        end
    end

    // ALU multiplexer
    always @(*) begin
        case (alu_op_i)
            `ALU_ADD:    result_o = sum_extended[31:0];
            `ALU_SUB:    result_o = sum_extended[31:0];
            `ALU_SLL:    result_o = a_i << shamt;
            `ALU_SLT:    result_o = ($signed(a_i) < $signed(b_i)) ? 32'd1 : 32'd0;
            `ALU_SLTU:   result_o = (a_i < b_i) ? 32'd1 : 32'd0;
            `ALU_XOR:    result_o = a_i ^ b_i;
            `ALU_SRL:    result_o = a_i >> shamt;
            `ALU_SRA:    result_o = $signed(a_i) >>> shamt;
            `ALU_OR:     result_o = a_i | b_i;
            `ALU_AND:    result_o = a_i & b_i;
            `ALU_PASS_B: result_o = b_i;
            default:     result_o = 32'b0;
        endcase
    end

    // Status flags
    assign zero_o     = (result_o == 32'b0);
    assign negative_o = result_o[31];
    assign carry_o    = sum_extended[32];
    assign overflow_o = (a_i[31] == (alu_op_i == `ALU_SUB ? ~b_i[31] : b_i[31])) &&
                        (result_o[31] != a_i[31]);

endmodule

`endif
