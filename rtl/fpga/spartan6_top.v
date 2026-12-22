//=============================================================================
// File: spartan6_top.v
// Description: Synthesizable FPGA Board Top Module for Xilinx Spartan-6 (ISE 14.7).
//              Integrates RV32I Processor System with Clock Divider,
//              Button Debouncers, 7-Segment Hex Display, and Status LEDs.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef SPARTAN6_TOP_V
`define SPARTAN6_TOP_V

`include "rv32i_top.v"
`include "clk_divider.v"
`include "debouncer.v"
`include "seven_seg_controller.v"

module spartan6_top (
    input  wire       board_clk_i,    // 50 MHz board oscillator
    input  wire       btn_rst_ni,     // Pushbutton reset (active-low)
    input  wire       btn_step_i,     // Pushbutton for single-cycle stepping
    input  wire [1:0] sw_disp_sel_i,  // Switches to select 7-seg display data
    input  wire       sw_step_mode_i, // Switch: 1 = Continuous clock, 0 = Single step
    output wire [7:0] led_o,          // 8 Board LEDs for core diagnostics
    output wire [3:0] anode_o,        // 4 Seven-segment digit enables
    output wire [6:0] seg_o           // Seven-segment LED cathodes
);

    wire core_clk_auto;
    wire disp_clk;
    wire core_clk;
    wire rst_n_debounced;
    wire step_pulse;

    wire [31:0] pc_f;
    wire [31:0] pc_d;
    wire [31:0] pc_e;
    wire [31:0] pc_m;
    wire [31:0] pc_w;
    wire        reg_write_w;
    wire [4:0]  rd_w;
    wire [31:0] result_w;
    wire        stall;
    wire        flush;

    reg [15:0] hex_to_display;

    // 1. Clock Divider (10 MHz core clock from 50 MHz oscillator, 1 kHz 7-segment refresh)
    clk_divider #(
        .INPUT_FREQ_HZ(50000000),
        .CORE_FREQ_HZ (10000000),
        .DISP_FREQ_HZ (1000)
    ) u_clk_divider (
        .clk_i      (board_clk_i),
        .rst_ni     (btn_rst_ni),
        .core_clk_o (core_clk_auto),
        .disp_clk_o (disp_clk)
    );

    // 2. Debouncers for Reset and Step Button
    debouncer u_btn_rst_debouncer (
        .clk_i        (board_clk_i),
        .rst_ni       (1'b1),
        .btn_i        (btn_rst_ni),
        .btn_state_o  (rst_n_debounced),
        .btn_posedge_o()
    );

    debouncer u_btn_step_debouncer (
        .clk_i        (board_clk_i),
        .rst_ni       (rst_n_debounced),
        .btn_i        (btn_step_i),
        .btn_state_o  (),
        .btn_posedge_o(step_pulse)
    );

    // 3. Execution Clock Selection (Continuous 10 MHz vs Manual Single-Step)
    assign core_clk = (sw_step_mode_i) ? core_clk_auto : step_pulse;

    // 4. RV32I Processor System
    rv32i_top u_proc_top (
        .clk_i              (core_clk),
        .rst_ni             (rst_n_debounced),
        .debug_pc_f_o       (pc_f),
        .debug_pc_d_o       (pc_d),
        .debug_pc_e_o       (pc_e),
        .debug_pc_m_o       (pc_m),
        .debug_pc_w_o       (pc_w),
        .debug_reg_write_w_o(reg_write_w),
        .debug_rd_w_o       (rd_w),
        .debug_result_w_o   (result_w),
        .debug_stall_o      (stall),
        .debug_flush_o      (flush)
    );

    // 5. Seven-Segment Multiplexed Display Selection
    always @(*) begin
        case (sw_disp_sel_i)
            2'b00: hex_to_display = pc_f[15:0];
            2'b01: hex_to_display = pc_f[31:16];
            2'b10: hex_to_display = result_w[15:0];
            2'b11: hex_to_display = result_w[31:16];
        endcase
    end

    seven_seg_controller u_seven_seg (
        .clk_1khz_i(disp_clk),
        .rst_ni    (rst_n_debounced),
        .hex_data_i(hex_to_display),
        .anode_o   (anode_o),
        .seg_o     (seg_o)
    );

    // 6. Diagnostic Status LEDs
    assign led_o[0] = reg_write_w;
    assign led_o[1] = stall;
    assign led_o[2] = flush;
    assign led_o[3] = (rd_w != 5'd0);
    assign led_o[4] = core_clk_auto;
    assign led_o[5] = sw_step_mode_i;
    assign led_o[6] = (pc_f == 32'b0);
    assign led_o[7] = rst_n_debounced;

endmodule

`endif
