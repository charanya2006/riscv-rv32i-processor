//=============================================================================
// File: instruction_mem.v
// Description: Synthesizable ROM/RAM Instruction Memory for RV32I Core.
//              Supports hex file loading via $readmemh.
// Standard: IEEE 1364-2001 Verilog
//=============================================================================

`ifndef INSTRUCTION_MEM_V
`define INSTRUCTION_MEM_V

module instruction_mem #(
    parameter MEM_DEPTH = 1024,
    parameter HEX_FILE  = ""
)(
    input  wire        clk_i,
    input  wire [31:0] addr_i,
    output wire [31:0] rdata_o
);

    reg [31:0] mem [0:MEM_DEPTH-1];
    integer i;

    initial begin
        for (i = 0; i < MEM_DEPTH; i = i + 1) begin
            mem[i] = 32'h00000013; // addi x0, x0, 0 (NOP)
        end
        if (HEX_FILE != "") begin
            $readmemh(HEX_FILE, mem);
        end
    end

    wire [$clog2(MEM_DEPTH)-1:0] word_addr = addr_i[$clog2(MEM_DEPTH)+1:2];

    assign rdata_o = (word_addr < MEM_DEPTH) ? mem[word_addr] : 32'h00000013;

endmodule

`endif
