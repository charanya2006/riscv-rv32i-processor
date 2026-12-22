//=============================================================================
// File: debouncer.v
// Description: Glitch filter and edge detector for noisy mechanical pushbuttons
//              on Spartan-6 FPGA development boards.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef DEBOUNCER_V
`define DEBOUNCER_V

module debouncer #(
    parameter CLK_FREQ_HZ = 50000000,
    parameter DEBOUNCE_MS = 20
)(
    input  wire clk_i,
    input  wire rst_ni,
    input  wire btn_i,
    output reg  btn_state_o,
    output wire btn_posedge_o
);

    localparam THRESHOLD = (CLK_FREQ_HZ / 1000) * DEBOUNCE_MS;

    reg [$clog2(THRESHOLD+1)-1:0] counter;
    reg btn_sync_0, btn_sync_1;
    reg btn_state_prev;

    // 2-Stage synchronizer to prevent metastability
    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            btn_sync_0 <= 1'b0;
            btn_sync_1 <= 1'b0;
        end else begin
            btn_sync_0 <= btn_i;
            btn_sync_1 <= btn_sync_0;
        end
    end

    // Counter-based glitch filter
    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            counter        <= 0;
            btn_state_o    <= 1'b0;
            btn_state_prev <= 1'b0;
        end else begin
            btn_state_prev <= btn_state_o;
            if (btn_sync_1 != btn_state_o) begin
                counter <= counter + 1'b1;
                if (counter >= THRESHOLD) begin
                    btn_state_o <= btn_sync_1;
                    counter     <= 0;
                end
            end else begin
                counter <= 0;
            end
        end
    end

    // 1-Cycle positive edge pulse
    assign btn_posedge_o = btn_state_o && !btn_state_prev;

endmodule

`endif
