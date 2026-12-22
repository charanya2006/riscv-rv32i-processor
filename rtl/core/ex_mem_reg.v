//=============================================================================
// File: ex_mem_reg.v
// Description: EX/MEM Pipeline Register. Holds operands, ALU result,
//              and control signals between Execute and Memory stages.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef EX_MEM_REG_V
`define EX_MEM_REG_V

module ex_mem_reg (
    input  wire        clk_i,
    input  wire        rst_ni,

    // Control inputs from EX Stage
    input  wire        reg_write_e_i,
    input  wire [1:0]  result_src_e_i,
    input  wire        mem_write_e_i,
    input  wire        mem_read_e_i,
    input  wire [2:0]  load_type_e_i,
    input  wire [1:0]  store_type_e_i,

    // Data inputs from EX Stage
    input  wire [31:0] alu_result_e_i,
    input  wire [31:0] write_data_e_i,
    input  wire [4:0]  rd_e_i,
    input  wire [4:0]  rs2_e_i,
    input  wire [31:0] pc_plus4_e_i,

    // Registered control outputs to MEM Stage
    output reg         reg_write_m_o,
    output reg  [1:0]  result_src_m_o,
    output reg         mem_write_m_o,
    output reg         mem_read_m_o,
    output reg  [2:0]  load_type_m_o,
    output reg  [1:0]  store_type_m_o,

    // Registered data outputs to MEM Stage
    output reg  [31:0] alu_result_m_o,
    output reg  [31:0] write_data_m_o,
    output reg  [4:0]  rd_m_o,
    output reg  [4:0]  rs2_m_o,
    output reg  [31:0] pc_plus4_m_o
);

    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            reg_write_m_o  <= 1'b0;
            result_src_m_o <= 2'b0;
            mem_write_m_o  <= 1'b0;
            mem_read_m_o   <= 1'b0;
            load_type_m_o  <= 3'b0;
            store_type_m_o <= 2'b0;
            alu_result_m_o <= 32'b0;
            write_data_m_o <= 32'b0;
            rd_m_o         <= 5'b0;
            rs2_m_o        <= 5'b0;
            pc_plus4_m_o   <= 32'b0;
        end else begin
            reg_write_m_o  <= reg_write_e_i;
            result_src_m_o <= result_src_e_i;
            mem_write_m_o  <= mem_write_e_i;
            mem_read_m_o   <= mem_read_e_i;
            load_type_m_o  <= load_type_e_i;
            store_type_m_o <= store_type_e_i;
            alu_result_m_o <= alu_result_e_i;
            write_data_m_o <= write_data_e_i;
            rd_m_o         <= rd_e_i;
            rs2_m_o        <= rs2_e_i;
            pc_plus4_m_o   <= pc_plus4_e_i;
        end
    end

endmodule

`endif
