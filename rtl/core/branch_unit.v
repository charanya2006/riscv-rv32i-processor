//=============================================================================
// File: branch_unit.v
// Description: Evaluates branch conditions (BEQ, BNE, BLT, BGE, BLTU, BGEU)
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef BRANCH_UNIT_V
`define BRANCH_UNIT_V

`include "rv32i_defs.vh"

module branch_unit (
    input  wire [31:0] src_a_i,
    input  wire [31:0] src_b_i,
    input  wire [2:0]  branch_type_i,
    input  wire        branch_en_i,
    output reg         branch_taken_o
);

    always @(*) begin
        if (!branch_en_i) begin
            branch_taken_o = 1'b0;
        end else begin
            case (branch_type_i)
                `BR_BEQ:  branch_taken_o = (src_a_i == src_b_i);
                `BR_BNE:  branch_taken_o = (src_a_i != src_b_i);
                `BR_BLT:  branch_taken_o = ($signed(src_a_i) < $signed(src_b_i));
                `BR_BGE:  branch_taken_o = ($signed(src_a_i) >= $signed(src_b_i));
                `BR_BLTU: branch_taken_o = (src_a_i < src_b_i);
                `BR_BGEU: branch_taken_o = (src_a_i >= src_b_i);
                default:  branch_taken_o = 1'b0;
            endcase
        end
    end

endmodule

`endif
