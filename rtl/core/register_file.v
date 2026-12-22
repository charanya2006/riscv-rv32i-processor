//=============================================================================
// File: register_file.v
// Description: 32 x 32-bit General Purpose Register File for RV32I.
//              x0 is hardwired to zero. Supports asynchronous dual read
//              and synchronous single write with internal forwarding.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef REGISTER_FILE_V
`define REGISTER_FILE_V

module register_file (
    input  wire        clk_i,
    input  wire        rst_ni,
    input  wire        we_i,
    input  wire [4:0]  waddr_i,
    input  wire [31:0] wdata_i,
    input  wire [4:0]  raddr1_i,
    output reg  [31:0] rdata1_o,
    input  wire [4:0]  raddr2_i,
    output reg  [31:0] rdata2_o
);

    reg [31:0] registers [1:31];
    integer i;

    // Synchronous write port (x0 is non-writable)
    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            for (i = 1; i < 32; i = i + 1) begin
                registers[i] <= 32'b0;
            end
        end else if (we_i && (waddr_i != 5'd0)) begin
            registers[waddr_i] <= wdata_i;
        end
    end

    // Asynchronous read port 1 with internal bypass
    always @(*) begin
        if (raddr1_i == 5'd0) begin
            rdata1_o = 32'b0;
        end else if (we_i && (waddr_i == raddr1_i)) begin
            rdata1_o = wdata_i; // Write-before-read bypass
        end else begin
            rdata1_o = registers[raddr1_i];
        end
    end

    // Asynchronous read port 2 with internal bypass
    always @(*) begin
        if (raddr2_i == 5'd0) begin
            rdata2_o = 32'b0;
        end else if (we_i && (waddr_i == raddr2_i)) begin
            rdata2_o = wdata_i; // Write-before-read bypass
        end else begin
            rdata2_o = registers[raddr2_i];
        end
    end

endmodule

`endif
