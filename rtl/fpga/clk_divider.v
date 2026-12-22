//=============================================================================
// File: clk_divider.v
// Description: Configurable clock divider for Spartan-6 FPGA board deployment.
//              Generates a slower core clock (e.g. 10 MHz from 50 MHz)
//              and a 1 kHz refresh clock for seven-segment display multiplexing.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef CLK_DIVIDER_V
`define CLK_DIVIDER_V

module clk_divider #(
    parameter INPUT_FREQ_HZ = 50000000,
    parameter CORE_FREQ_HZ  = 10000000,
    parameter DISP_FREQ_HZ  = 1000
)(
    input  wire clk_i,
    input  wire rst_ni,
    output wire core_clk_o,
    output reg  disp_clk_o
);

    localparam CORE_DIV = (CORE_FREQ_HZ >= INPUT_FREQ_HZ) ? 1 : (INPUT_FREQ_HZ / (2 * CORE_FREQ_HZ));
    localparam DISP_DIV = INPUT_FREQ_HZ / (2 * DISP_FREQ_HZ);

    reg [$clog2(DISP_DIV+1):0] disp_cnt;

    // Core Clock Generator
    generate
        if (CORE_FREQ_HZ >= INPUT_FREQ_HZ) begin : gen_clk_bypass
            assign core_clk_o = clk_i;
        end else begin : gen_clk_div
            reg [$clog2(CORE_DIV+1):0] core_cnt;
            reg core_clk_reg;
            assign core_clk_o = core_clk_reg;

            always @(posedge clk_i or negedge rst_ni) begin
                if (!rst_ni) begin
                    core_cnt     <= 0;
                    core_clk_reg <= 1'b0;
                end else if (core_cnt >= CORE_DIV - 1) begin
                    core_cnt     <= 0;
                    core_clk_reg <= ~core_clk_reg;
                end else begin
                    core_cnt     <= core_cnt + 1'b1;
                end
            end
        end
    endgenerate

    // Display Multiplexing Clock Generator (1 kHz)
    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            disp_cnt   <= 0;
            disp_clk_o <= 1'b0;
        end else if (disp_cnt >= DISP_DIV - 1) begin
            disp_cnt   <= 0;
            disp_clk_o <= ~disp_clk_o;
        end else begin
            disp_cnt   <= disp_cnt + 1'b1;
        end
    end

endmodule

`endif
