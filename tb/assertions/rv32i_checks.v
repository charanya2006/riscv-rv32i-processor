//=============================================================================
// File: rv32i_checks.v
// Description: Runtime Protocol Checker for 5-Stage RV32I Pipelined Processor.
//              Verifies load-use hazard stalling and branch flushing invariants
//              every clock cycle in pure Verilog-2001.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef RV32I_CHECKS_V
`define RV32I_CHECKS_V

module rv32i_checks (
    input wire       clk_i,
    input wire       rst_ni,

    // Hazard & Pipeline Control Signals
    input wire       stall_f,
    input wire       stall_d,
    input wire       flush_d,
    input wire       flush_e,
    input wire       pc_src_e,
    input wire       mem_read_e,
    input wire [4:0] rd_e,
    input wire [4:0] rs1_d,
    input wire [4:0] rs2_d,
    input wire       rs1_used_d,
    input wire       rs2_used_d
);

    always @(posedge clk_i) begin
        if (rst_ni) begin
            // 1. Load-Use Hazard Stalling Protocol Check
            if (mem_read_e && (rd_e != 5'd0) &&
                ((rs1_used_d && (rd_e == rs1_d)) || (rs2_used_d && (rd_e == rs2_d)))) begin
                if (!stall_f || !stall_d || !flush_e) begin
                    $display("[PROTOCOL VIOLATION] Load-use hazard failed to stall! stall_f=%b stall_d=%b flush_e=%b",
                             stall_f, stall_d, flush_e);
                    $finish;
                end
            end

            // 2. Control Hazard Branch Flushing Protocol Check
            if (pc_src_e) begin
                if (!flush_d || !flush_e) begin
                    $display("[PROTOCOL VIOLATION] Branch/jump failed to flush wrong-path! flush_d=%b flush_e=%b",
                             flush_d, flush_e);
                    $finish;
                end
            end
        end
    end

endmodule

`endif
