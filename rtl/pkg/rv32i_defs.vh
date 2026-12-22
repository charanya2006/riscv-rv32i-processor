//=============================================================================
// File: rv32i_defs.vh
// Description: Verilog-2001 Header containing opcodes, ALU operations,
//              branch/load/store encodings, and forwarding constants
//              for the 5-Stage Pipelined RV32I Processor.
// Target: Synthesizable Verilog-2001 (Xilinx ISE 14.7 Spartan-6, Vivado, Yosys)
//=============================================================================

`ifndef RV32I_DEFS_VH
`define RV32I_DEFS_VH

// 7-bit RISC-V Base Opcodes
`define OPCODE_R_TYPE   7'b0110011
`define OPCODE_I_TYPE   7'b0010011
`define OPCODE_LOAD     7'b0000011
`define OPCODE_STORE    7'b0100011
`define OPCODE_BRANCH   7'b1100011
`define OPCODE_JAL      7'b1101111
`define OPCODE_JALR     7'b1100111
`define OPCODE_LUI      7'b0110111
`define OPCODE_AUIPC    7'b0010111
`define OPCODE_SYSTEM   7'b1110011
`define OPCODE_FENCE    7'b0001111

// ALU Operation Codes (4-bit)
`define ALU_ADD         4'b0000
`define ALU_SUB         4'b0001
`define ALU_SLL         4'b0010
`define ALU_SLT         4'b0011
`define ALU_SLTU        4'b0100
`define ALU_XOR         4'b0101
`define ALU_SRL         4'b0110
`define ALU_SRA         4'b0111
`define ALU_OR          4'b1000
`define ALU_AND         4'b1001
`define ALU_PASS_B      4'b1010

// Branch Condition Types (funct3)
`define BR_BEQ          3'b000
`define BR_BNE          3'b001
`define BR_BLT          3'b100
`define BR_BGE          3'b101
`define BR_BLTU         3'b110
`define BR_BGEU         3'b111

// Load Instruction Width & Sign Extension (funct3)
`define LD_LB           3'b000
`define LD_LH           3'b001
`define LD_LW           3'b010
`define LD_LBU          3'b100
`define LD_LHU          3'b101

// Store Instruction Width (funct3)
`define ST_SB           2'b00
`define ST_SH           2'b01
`define ST_SW           2'b10

// Result Source Mux Select in Writeback Stage
`define RES_ALU         2'b00
`define RES_MEM         2'b01
`define RES_PC4         2'b10

// ALU Operand A / B Selection
`define ALU_SRC_A_RS1   1'b0
`define ALU_SRC_A_PC    1'b1
`define ALU_SRC_B_RS2   1'b0
`define ALU_SRC_B_IMM   1'b1

// Forwarding Mux Select
`define FWD_NONE        2'b00
`define FWD_WB          2'b01
`define FWD_MEM         2'b10

// Immediate Format Select
`define IMM_I           3'b000
`define IMM_S           3'b001
`define IMM_B           3'b010
`define IMM_U           3'b011
`define IMM_J           3'b100

`endif
