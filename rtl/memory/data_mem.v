//=============================================================================
// File: data_mem.v
// Description: Synthesizable Byte-Addressable Data Memory with Byte Enables.
//              Supports SB (1 byte), SH (2 bytes), SW (4 bytes).
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef DATA_MEM_V
`define DATA_MEM_V

module data_mem #(
    parameter MEM_DEPTH = 1024,
    parameter HEX_FILE  = ""
)(
    input  wire        clk_i,
    input  wire        rst_ni,
    input  wire [31:0] addr_i,
    input  wire [31:0] wdata_i,
    input  wire [3:0]  wmask_i,
    input  wire        wen_i,
    input  wire        ren_i,
    output wire [31:0] rdata_o
);

    reg [31:0] mem [0:MEM_DEPTH-1];
    integer i;

    wire [$clog2(MEM_DEPTH)-1:0] word_addr = addr_i[$clog2(MEM_DEPTH)+1:2];

    initial begin
        for (i = 0; i < MEM_DEPTH; i = i + 1) begin
            mem[i] = 32'b0;
        end
        if (HEX_FILE != "") begin
            $readmemh(HEX_FILE, mem);
        end
    end

    // Synchronous write with byte enables
    always @(posedge clk_i) begin
        if (wen_i && (word_addr < MEM_DEPTH)) begin
            if (wmask_i[0]) mem[word_addr][7:0]   <= wdata_i[7:0];
            if (wmask_i[1]) mem[word_addr][15:8]  <= wdata_i[15:8];
            if (wmask_i[2]) mem[word_addr][23:16] <= wdata_i[23:16];
            if (wmask_i[3]) mem[word_addr][31:24] <= wdata_i[31:24];
        end
    end

    // Combinational read for pipeline memory stage
    assign rdata_o = (ren_i && (word_addr < MEM_DEPTH)) ? mem[word_addr] : 32'b0;

endmodule

`endif
