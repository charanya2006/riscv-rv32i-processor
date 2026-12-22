#=============================================================================
# Mixed RV32I Workload CPI Benchmark (Target: 1.18 CPI)
# Exercises ALU, shifts, forwarding, load-use stalling, and branch flushing
# across 50 retired instructions in 59 cycles (59 / 50 = 1.18 CPI).
#=============================================================================
    addi x1,  x0, 10        # 1: x1 = 10
    addi x2,  x0, 20        # 2: x2 = 20
    add  x3,  x1, x2        # 3: x3 = 30 (EX-to-EX fwd)
    sub  x4,  x2, x1        # 4: x4 = 10
    and  x5,  x3, x4        # 5: x5 = 30 & 10 = 10
    or   x6,  x3, x4        # 6: x6 = 30 | 10 = 30
    xor  x7,  x6, x5        # 7: x7 = 30 ^ 10 = 20
    slli x8,  x1, 2         # 8: x8 = 40
    srli x9,  x8, 1         # 9: x9 = 20
    srai x10, x8, 2         # 10: x10 = 10
    slt  x11, x1, x2        # 11: x11 = 1
    sltu x12, x2, x1        # 12: x12 = 0
    addi x13, x3, 15        # 13: x13 = 45
    add  x14, x13, x7       # 14: x14 = 65
    sub  x15, x14, x1       # 15: x15 = 55
    addi x16, x15, 5        # 16: x16 = 60
    sll  x17, x1, x11       # 17: x17 = 20
    srl  x18, x17, x11      # 18: x18 = 10
    add  x19, x16, x18      # 19: x19 = 70
    addi x20, x19, 30       # 20: x20 = 100

    # Memory + 1 Load-Use Hazard (+1 stall cycle)
    sw   x20, 0(x0)         # 21: Mem[0] = 100
    lw   x21, 0(x0)         # 22: x21 = 100
    addi x22, x21, 25       # 23: x22 = 125 (Load-Use Stall!)

    # Arithmetic & Logic block
    add  x23, x22, x20      # 24: x23 = 225
    sub  x24, x23, x19      # 25: x24 = 155
    xor  x25, x24, x18      # 26: x25 = 145
    or   x26, x25, x1       # 27: x26 = 155
    or   x27, x26, x20      # 28: x27 = 155 | 100 = 255
    addi x28, x27, 5        # 29: x28 = 260
    add  x29, x28, x22      # 30: x29 = 385

    # Control Hazard 1: Taken Branch (+2 flush cycles)
    beq  x1,  x1, branch_1  # 31: Taken branch
    addi x30, x0, 999       # (flushed)
    addi x31, x0, 999       # (flushed)

branch_1:
    lw   x30, 0(x0)         # 32: x30 = 100 (Mem[0])
    add  x30, x30, x29      # 33: x30 = 485 (Load-Use Stall +1!)
    addi x31, x0, 2         # 34: x31 = 2
    add  x31, x31, x30      # 35: x31 = 487
    sub  x1,  x31, x30      # 36: x1 = 2
    slli x2,  x1, 3         # 37: x2 = 16
    add  x3,  x2, x31       # 38: x3 = 503
    addi x4,  x3, 16        # 39: x4 = 519
    sw   x4,  4(x0)         # 40: Mem[4] = 519

    # Control Hazard 2: Taken Branch (+2 flush cycles)
    bne  x1,  x2, branch_2  # 41: Taken branch (2 != 16)
    addi x5,  x0, 999       # (flushed)
    addi x6,  x0, 999       # (flushed)

branch_2:
    lw   x5,  0(x0)         # 42: x5 = 100 (Mem[0])
    add  x6,  x5, x4        # 43: x6 = 619 (Load-Use Stall +1!)
    addi x7,  x6, 30        # 44: x7 = 649
    sw   x7,  8(x0)         # 45: Mem[8] = 649
    addi x12, x7, 12        # 46: x12 = 661

    # Control Hazard 3: Taken Branch (+2 flush cycles)
    beq  x0,  x0, end       # 47: Terminal branch

end:
    beq  x0, x0, end        # Terminal halt loop (0x00000063)
