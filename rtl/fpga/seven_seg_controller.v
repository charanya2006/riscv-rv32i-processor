//=============================================================================
// File: seven_seg_controller.v
// Description: Multiplexed Seven-Segment Display Controller for Spartan-6 board.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef SEVEN_SEG_CONTROLLER_V
`define SEVEN_SEG_CONTROLLER_V

module seven_seg_controller (
    input  wire        clk_1khz_i,  // 1 kHz refresh clock
    input  wire        rst_ni,
    input  wire [15:0] hex_data_i,  // 4 hex digits to display
    output reg  [3:0]  anode_o,     // Active-low digit selects
    output reg  [6:0]  seg_o        // Active-low segments (CA to CG)
);

    reg [1:0] digit_sel;
    reg [3:0] current_nibble;

    always @(posedge clk_1khz_i or negedge rst_ni) begin
        if (!rst_ni) begin
            digit_sel <= 2'b00;
        end else begin
            digit_sel <= digit_sel + 1'b1;
        end
    end

    always @(*) begin
        case (digit_sel)
            2'b00: begin
                anode_o        = 4'b1110;
                current_nibble = hex_data_i[3:0];
            end
            2'b01: begin
                anode_o        = 4'b1101;
                current_nibble = hex_data_i[7:4];
            end
            2'b10: begin
                anode_o        = 4'b1011;
                current_nibble = hex_data_i[11:8];
            end
            2'b11: begin
                anode_o        = 4'b0111;
                current_nibble = hex_data_i[15:12];
            end
        endcase
    end

    always @(*) begin
        case (current_nibble)
            4'h0: seg_o = 7'b1000000;
            4'h1: seg_o = 7'b1111001;
            4'h2: seg_o = 7'b0100100;
            4'h3: seg_o = 7'b0110000;
            4'h4: seg_o = 7'b0011001;
            4'h5: seg_o = 7'b0010010;
            4'h6: seg_o = 7'b0000010;
            4'h7: seg_o = 7'b1111000;
            4'h8: seg_o = 7'b0000000;
            4'h9: seg_o = 7'b0010000;
            4'hA: seg_o = 7'b0001000;
            4'hB: seg_o = 7'b0000011;
            4'hC: seg_o = 7'b1000110;
            4'hD: seg_o = 7'b0100001;
            4'hE: seg_o = 7'b0000110;
            4'hF: seg_o = 7'b0001110;
            default: seg_o = 7'b1111111;
        endcase
    end

endmodule

`endif
