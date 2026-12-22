//=============================================================================
// File: fetch_stage.v
// Description: Instruction Fetch (IF) stage of the 5-stage RV32I pipeline.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef FETCH_STAGE_V
`define FETCH_STAGE_V

module fetch_stage (
    input  wire        clk_i,
    input  wire        rst_ni,
    input  wire        stall_f_i,
    input  wire        pc_src_e_i,
    input  wire [31:0] pc_target_e_i,
    output reg  [31:0] pc_f_o,
    output wire [31:0] pc_plus4_f_o
);

    reg [31:0] pc_next;

    // Next PC selection (sequential +4 vs branch/jump target)
    always @(*) begin
        if (pc_src_e_i) begin
            pc_next = pc_target_e_i;
        end else begin
            pc_next = pc_plus4_f_o;
        end
    end

    // Sequential PC+4 adder
    assign pc_plus4_f_o = pc_f_o + 32'd4;

    // Program Counter register with stall support
    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            pc_f_o <= 32'h00000000;
        end else if (!stall_f_i) begin
            pc_f_o <= pc_next;
        end
    end

endmodule

`endif
