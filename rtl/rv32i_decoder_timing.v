
`timescale 1ns/1ps

// RV32I Main Control Decoder - Timing Model
// Structural gate-level implementation
//
// Supported: R-type, I-type, Load, Store, Branch, JAL
// Unsupported opcodes produce all-zero control outputs.
//
// Gate primitives: NOT, NAND, NOR, BUF
//
// delay assumptions:
// NOT   = 2 ns
// NAND3 = 5 ns
// NAND4 = 6 ns
// NOR2  = 4 ns
// NOR3  = 6 ns
// NOR4  = 7 ns
// BUF   = 2 ns

module rv32i_decoder_timing (
    input  wire [6:0] opcode,
    output wire RegWrite,
    output wire ALUSrc,
    output wire MemRead,
    output wire MemWrite,
    output wire MemToReg,
    output wire Branch,
    output wire Jump
);

    // Stage 1: Shared input inversions
    wire n2, n3, n4, n5, n6;

    not #(2) (n2, opcode[2]);
    not #(2) (n3, opcode[3]);
    not #(2) (n4, opcode[4]);
    not #(2) (n5, opcode[5]);
    not #(2) (n6, opcode[6]);

    // Stage 2: Lower three-bit predecoder
    wire low_011_n, low_111_n;

    nand #(5) (low_011_n, n2, opcode[1], opcode[0]);
    nand #(5) (low_111_n, opcode[2], opcode[1], opcode[0]);

    // Stage 3: Upper four-bit predecoder
    wire r_hi_n, i_hi_n, l_hi_n;
    wire s_hi_n, b_hi_n, j_hi_n;

    // R-type: 0110011
    nand #(6) (r_hi_n, n6, opcode[5], opcode[4], n3);

    // I-type arithmetic: 0010011
    nand #(6) (i_hi_n, n6, n5, opcode[4], n3);

    // Load: 0000011
    nand #(6) (l_hi_n, n6, n5, n4, n3);

    // Store: 0100011
    nand #(6) (s_hi_n, n6, opcode[5], n4, n3);

    // Branch: 1100011
    nand #(6) (b_hi_n, opcode[6], opcode[5], n4, n3);

    // JAL: 1101111
    nand #(6) (j_hi_n, opcode[6], opcode[5], n4, opcode[3]);

    // Stage 4: Instruction-class detection
    wire R, I, L, S, B, J;

    nor #(4) (R, low_011_n, r_hi_n);
    nor #(4) (I, low_011_n, i_hi_n);
    nor #(4) (L, low_011_n, l_hi_n);
    nor #(4) (S, low_011_n, s_hi_n);
    nor #(4) (B, low_011_n, b_hi_n);
    nor #(4) (J, low_111_n, j_hi_n);

    // Stage 5: Control-signal generation
    wire reg_n, alusrc_n;

    // RegWrite = R + I + L + J
    nor #(7) (reg_n, R, I, L, J);
    not #(2) (RegWrite, reg_n);

    // ALUSrc = I + L + S
    nor #(6) (alusrc_n, I, L, S);
    not #(2) (ALUSrc, alusrc_n);

    // Single-class outputs
    buf #(2) (MemRead, L);
    buf #(2) (MemWrite, S);
    buf #(2) (MemToReg, L);
    buf #(2) (Branch, B);
    buf #(2) (Jump, J);

endmodule
