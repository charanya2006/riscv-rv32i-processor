//=============================================================================
// File: mem_wb_reg.v
// Description: MEM/WB Pipeline Register. Holds memory data, ALU result,
//              and control signals between Memory and Writeback stages.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef MEM_WB_REG_V
`define MEM_WB_REG_V

module mem_wb_reg (
    input  wire        clk_i,
    input  wire        rst_ni,

    // Control inputs from MEM Stage
    input  wire        reg_write_m_i,
    input  wire [1:0]  result_src_m_i,

    // Data inputs from MEM Stage
    input  wire [31:0] alu_result_m_i,
    input  wire [31:0] read_data_m_i,
    input  wire [4:0]  rd_m_i,
    input  wire [31:0] pc_plus4_m_i,

    // Registered control outputs to WB Stage
    output reg         reg_write_w_o,
    output reg  [1:0]  result_src_w_o,

    // Registered data outputs to WB Stage
    output reg  [31:0] alu_result_w_o,
    output reg  [31:0] read_data_w_o,
    output reg  [4:0]  rd_w_o,
    output reg  [31:0] pc_plus4_w_o
);

    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            reg_write_w_o  <= 1'b0;
            result_src_w_o <= 2'b0;
            alu_result_w_o <= 32'b0;
            read_data_w_o  <= 32'b0;
            rd_w_o         <= 5'b0;
            pc_plus4_w_o   <= 32'b0;
        end else begin
            reg_write_w_o  <= reg_write_m_i;
            result_src_w_o <= result_src_m_i;
            alu_result_w_o <= alu_result_m_i;
            read_data_w_o  <= read_data_m_i;
            rd_w_o         <= rd_m_i;
            pc_plus4_w_o   <= pc_plus4_m_i;
        end
    end

endmodule

`endif
