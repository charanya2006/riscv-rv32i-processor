//=============================================================================
// File: writeback_stage.v
// Description: Writeback (WB) stage of the 5-stage RV32I pipeline.
//              Selects final result from ALU result, Data Memory, or PC+4.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef WRITEBACK_STAGE_V
`define WRITEBACK_STAGE_V

`include "rv32i_defs.vh"

module writeback_stage (
    input  wire        reg_write_w_i,
    input  wire [1:0]  result_src_w_i,
    input  wire [31:0] alu_result_w_i,
    input  wire [31:0] read_data_w_i,
    input  wire [31:0] pc_plus4_w_i,
    input  wire [4:0]  rd_w_i,

    output wire        reg_write_w_o,
    output wire [4:0]  rd_w_o,
    output reg  [31:0] result_w_o
);

    assign reg_write_w_o = reg_write_w_i;
    assign rd_w_o        = rd_w_i;

    always @(*) begin
        case (result_src_w_i)
            `RES_ALU: result_w_o = alu_result_w_i;
            `RES_MEM: result_w_o = read_data_w_i;
            `RES_PC4: result_w_o = pc_plus4_w_i;
            default:  result_w_o = alu_result_w_i;
        endcase
    end

endmodule

`endif
