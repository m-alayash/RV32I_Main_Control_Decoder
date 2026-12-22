
`timescale 1ns/1ps

// RV32I Main Control Decoder
// Structural gate-level implementation
// Supported: R-type, I-type, Load, Store, Branch, JAL
// Unsupported opcodes produce all-zero control outputs.
//
// Gate primitives: NOT, NAND, NOR, BUF

module rv32i_decoder (
    input  wire [6:0] opcode,
    output wire RegWrite,
    output wire ALUSrc,
    output wire MemRead,
    output wire MemWrite,
    output wire MemToReg,
    output wire Branch,
    output wire Jump
);

    wire n2, n3, n4, n5, n6;

    not (n2, opcode[2]);
    not (n3, opcode[3]);
    not (n4, opcode[4]);
    not (n5, opcode[5]);
    not (n6, opcode[6]);


    wire low_011_n, low_111_n;

    nand (low_011_n, n2, opcode[1], opcode[0]);
    nand (low_111_n, opcode[2], opcode[1], opcode[0]);

    wire r_hi_n, i_hi_n, l_hi_n;
    wire s_hi_n, b_hi_n, j_hi_n;

    // R-type: 0110011
    nand (r_hi_n, n6, opcode[5], opcode[4], n3);

    // I-type arithmetic: 0010011
    nand (i_hi_n, n6, n5, opcode[4], n3);

    // Load: 0000011
    nand (l_hi_n, n6, n5, n4, n3);

    // Store: 0100011
    nand (s_hi_n, n6, opcode[5], n4, n3);

    // Branch: 1100011
    nand (b_hi_n, opcode[6], opcode[5], n4, n3);

    // JAL: 1101111
    nand (j_hi_n, opcode[6], opcode[5], n4, opcode[3]);

    wire R, I, L, S, B, J;

    nor (R, low_011_n, r_hi_n);
    nor (I, low_011_n, i_hi_n);
    nor (L, low_011_n, l_hi_n);
    nor (S, low_011_n, s_hi_n);
    nor (B, low_011_n, b_hi_n);
    nor (J, low_111_n, j_hi_n);

    wire reg_n, alusrc_n;

    // RegWrite = R + I + L + J
    nor (reg_n, R, I, L, J);
    not (RegWrite, reg_n);

    // ALUSrc = I + L + S
    nor (alusrc_n, I, L, S);
    not (ALUSrc, alusrc_n);

    // Single-class outputs
    buf (MemRead, L);
    buf (MemWrite, S);
    buf (MemToReg, L);
    buf (Branch, B);
    buf (Jump, J);

endmodule
