//=============================================================================
// File: id_ex_reg.v
// Description: ID/EX Pipeline Register. Holds operands and control signals
//              between Decode and Execute stages. Supports synchronous flush.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef ID_EX_REG_V
`define ID_EX_REG_V

module id_ex_reg (
    input  wire        clk_i,
    input  wire        rst_ni,
    input  wire        flush_e_i,

    // Control inputs from ID Stage
    input  wire        reg_write_d_i,
    input  wire [1:0]  result_src_d_i,
    input  wire        mem_write_d_i,
    input  wire        mem_read_d_i,
    input  wire        branch_d_i,
    input  wire [2:0]  branch_type_d_i,
    input  wire        jump_d_i,
    input  wire        jalr_d_i,
    input  wire [3:0]  alu_op_d_i,
    input  wire        alu_src_a_d_i,
    input  wire        alu_src_b_d_i,
    input  wire [2:0]  load_type_d_i,
    input  wire [1:0]  store_type_d_i,

    // Data inputs from ID Stage
    input  wire [31:0] rd1_d_i,
    input  wire [31:0] rd2_d_i,
    input  wire [31:0] imm_ext_d_i,
    input  wire [31:0] pc_d_i,
    input  wire [31:0] pc_plus4_d_i,
    input  wire [4:0]  rs1_d_i,
    input  wire [4:0]  rs2_d_i,
    input  wire [4:0]  rd_d_i,

    // Registered control outputs to EX Stage
    output reg         reg_write_e_o,
    output reg  [1:0]  result_src_e_o,
    output reg         mem_write_e_o,
    output reg         mem_read_e_o,
    output reg         branch_e_o,
    output reg  [2:0]  branch_type_e_o,
    output reg         jump_e_o,
    output reg         jalr_e_o,
    output reg  [3:0]  alu_op_e_o,
    output reg         alu_src_a_e_o,
    output reg         alu_src_b_e_o,
    output reg  [2:0]  load_type_e_o,
    output reg  [1:0]  store_type_e_o,

    // Registered data outputs to EX Stage
    output reg  [31:0] rd1_e_o,
    output reg  [31:0] rd2_e_o,
    output reg  [31:0] imm_ext_e_o,
    output reg  [31:0] pc_e_o,
    output reg  [31:0] pc_plus4_e_o,
    output reg  [4:0]  rs1_e_o,
    output reg  [4:0]  rs2_e_o,
    output reg  [4:0]  rd_e_o
);

    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            reg_write_e_o   <= 1'b0;
            result_src_e_o  <= 2'b0;
            mem_write_e_o   <= 1'b0;
            mem_read_e_o    <= 1'b0;
            branch_e_o      <= 1'b0;
            branch_type_e_o <= 3'b0;
            jump_e_o        <= 1'b0;
            jalr_e_o        <= 1'b0;
            alu_op_e_o      <= 4'b0;
            alu_src_a_e_o   <= 1'b0;
            alu_src_b_e_o   <= 1'b0;
            load_type_e_o   <= 3'b0;
            store_type_e_o  <= 2'b0;
            rd1_e_o         <= 32'b0;
            rd2_e_o         <= 32'b0;
            imm_ext_e_o     <= 32'b0;
            pc_e_o          <= 32'b0;
            pc_plus4_e_o    <= 32'b0;
            rs1_e_o         <= 5'b0;
            rs2_e_o         <= 5'b0;
            rd_e_o          <= 5'b0;
        end else if (flush_e_i) begin
            reg_write_e_o   <= 1'b0;
            result_src_e_o  <= 2'b0;
            mem_write_e_o   <= 1'b0;
            mem_read_e_o    <= 1'b0;
            branch_e_o      <= 1'b0;
            branch_type_e_o <= 3'b0;
            jump_e_o        <= 1'b0;
            jalr_e_o        <= 1'b0;
            alu_op_e_o      <= 4'b0;
            alu_src_a_e_o   <= 1'b0;
            alu_src_b_e_o   <= 1'b0;
            load_type_e_o   <= 3'b0;
            store_type_e_o  <= 2'b0;
            rd1_e_o         <= 32'b0;
            rd2_e_o         <= 32'b0;
            imm_ext_e_o     <= 32'b0;
            pc_e_o          <= 32'b0;
            pc_plus4_e_o    <= 32'b0;
            rs1_e_o         <= 5'b0;
            rs2_e_o         <= 5'b0;
            rd_e_o          <= 5'b0;
        end else begin
            reg_write_e_o   <= reg_write_d_i;
            result_src_e_o  <= result_src_d_i;
            mem_write_e_o   <= mem_write_d_i;
            mem_read_e_o    <= mem_read_d_i;
            branch_e_o      <= branch_d_i;
            branch_type_e_o <= branch_type_d_i;
            jump_e_o        <= jump_d_i;
            jalr_e_o        <= jalr_d_i;
            alu_op_e_o      <= alu_op_d_i;
            alu_src_a_e_o   <= alu_src_a_d_i;
            alu_src_b_e_o   <= alu_src_b_d_i;
            load_type_e_o   <= load_type_d_i;
            store_type_e_o  <= store_type_d_i;
            rd1_e_o         <= rd1_d_i;
            rd2_e_o         <= rd2_d_i;
            imm_ext_e_o     <= imm_ext_d_i;
            pc_e_o          <= pc_d_i;
            pc_plus4_e_o    <= pc_plus4_d_i;
            rs1_e_o         <= rs1_d_i;
            rs2_e_o         <= rs2_d_i;
            rd_e_o          <= rd_d_i;
        end
    end

endmodule

`endif
