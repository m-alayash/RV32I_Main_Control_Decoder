
`timescale 1ns/1ps

module tb_rv32i_decoder;

    reg [6:0] opcode;

    wire RegWrite;
    wire ALUSrc;
    wire MemRead;
    wire MemWrite;
    wire MemToReg;
    wire Branch;
    wire Jump;

    // Structural decoder under test
    rv32i_decoder dut (
        .opcode(opcode),
        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .MemToReg(MemToReg),
        .Branch(Branch),
        .Jump(Jump)
    );

    // Output order:
    // RegWrite, ALUSrc, MemRead, MemWrite,
    // MemToReg, Branch, Jump

    wire [6:0] actual = {
        RegWrite,
        ALUSrc,
        MemRead,
        MemWrite,
        MemToReg,
        Branch,
        Jump
    };

    reg [6:0] expected;
    integer i;
    integer passed = 0;
    integer failed = 0;

    // Reference model for verification only.
    // Behavioral logic is permitted in the testbench.
    function [6:0] reference;
        input [6:0] op;
        begin
            case (op)
                7'b0110011: reference = 7'b1000000; // R
                7'b0010011: reference = 7'b1100000; // I
                7'b0000011: reference = 7'b1110100; // Load
                7'b0100011: reference = 7'b0101000; // Store
                7'b1100011: reference = 7'b0000010; // Branch
                7'b1101111: reference = 7'b1000001; // JAL
                default:    reference = 7'b0000000;
            endcase
        end
    endfunction

    initial begin
        $dumpfile("results/decoder.vcd");
        $dumpvars(0, tb_rv32i_decoder);

        $display("====================================");
        $display("RV32I Main Control Decoder Test");
        $display("Exhaustive verification: 128 opcodes");
        $display("====================================");

        for (i = 0; i < 128; i = i + 1) begin
            opcode = i;
            expected = reference(opcode);

            #10;

            if (actual !== expected) begin
                $display(
                    "FAIL opcode=%07b expected=%07b actual=%07b",
                    opcode, expected, actual
                );
                failed = failed + 1;
            end else begin
                passed = passed + 1;
            end
        end

        $display("------------------------------------");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("------------------------------------");

        if (failed == 0) begin
            $display("PASS: All 128 opcodes verified!");
        end else begin
            $fatal(1, "Decoder verification failed");
        end

        $finish;
    end

endmodule
