
`timescale 1ns/1ps

module tb_rv32i_timing;

    reg [6:0] opcode;

    wire RegWrite, ALUSrc, MemRead, MemWrite;
    wire MemToReg, Branch, Jump;

    rv32i_decoder_timing dut (
        .opcode(opcode),
        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .MemToReg(MemToReg),
        .Branch(Branch),
        .Jump(Jump)
    );

    wire [6:0] actual = {
        RegWrite, ALUSrc, MemRead, MemWrite,
        MemToReg, Branch, Jump
    };

    function [6:0] reference;
        input [6:0] op;
        begin
            case (op)
                7'b0110011: reference = 7'b1000000;
                7'b0010011: reference = 7'b1100000;
                7'b0000011: reference = 7'b1110100;
                7'b0100011: reference = 7'b0101000;
                7'b1100011: reference = 7'b0000010;
                7'b1101111: reference = 7'b1000001;
                default:    reference = 7'b0000000;
            endcase
        end
    endfunction

    integer i, j;
    integer tested = 0;
    integer failed = 0;
    integer transitions = 0;

    integer worst_delay = -1;
    integer best_delay = 1000000;
    integer worst_from, worst_to, worst_output;
    integer best_from, best_to, best_output;

    integer t_start;
    integer observed_delay;

    reg [6:0] previous;
    reg [6:0] old_outputs;
    reg [6:0] expected;

    // Track output transitions in the timing model.
    integer last_change [0:6];

    genvar k;
    generate
        for (k = 0; k < 7; k = k + 1) begin: monitors
            always @(actual[k])
                last_change[k] = $time;
        end
    endgenerate

    initial begin
        $dumpfile("results/decoder_timing.vcd");
        $dumpvars(0, tb_rv32i_timing);

        opcode = 0;

        // Allow initialization to settle.
        #100;

        // Test every ordered pair of distinct opcodes.
        for (i = 0; i < 128; i = i + 1) begin
            for (j = 0; j < 128; j = j + 1) begin
                if (i != j) begin
                    opcode = i;
                    #100;

                    previous = opcode;
                    old_outputs = actual;

                    if (actual !== reference(previous)) begin
                        $display("SETUP FAIL opcode=%07b", previous);
                        failed = failed + 1;
                    end

                    t_start = $time;
                    opcode = j;
                    #100;

                    expected = reference(opcode);
                    tested = tested + 1;

                    if (actual !== expected) begin
                        $display(
                            "FAIL %07b -> %07b expected=%07b actual=%07b",
                            previous, opcode, expected, actual
                        );
                        failed = failed + 1;
                    end

                    for (integer b = 0; b < 7; b = b + 1) begin
                        if (old_outputs[b] !== expected[b]) begin
                            observed_delay = last_change[b] - t_start;

                            transitions = transitions + 1;

                            if (observed_delay > worst_delay) begin
                                worst_delay = observed_delay;
                                worst_from = previous;
                                worst_to = opcode;
                                worst_output = b;
                            end

                            if (observed_delay < best_delay) begin
                                best_delay = observed_delay;
                                best_from = previous;
                                best_to = opcode;
                                best_output = b;
                            end
                        end
                    end
                end
            end
        end

        $display("==========================================");
        $display("TIMING SIMULATION RESULTS");
        $display("==========================================");
        $display("Opcode pairs tested: %0d", tested);
        $display("Output transitions: %0d", transitions);
        $display("Functional failures: %0d", failed);
        $display("Best observed delay: %0d ns", best_delay);
        $display("Worst observed delay: %0d ns", worst_delay);
        $display("Best transition: %07b -> %07b, output bit %0d",
                 best_from[6:0], best_to[6:0], best_output);
        $display("Worst transition: %07b -> %07b, output bit %0d",
                 worst_from[6:0], worst_to[6:0], worst_output);

        if (failed == 0)
            $display("PASS: All settled outputs correct!");
        else
            $fatal(1, "Timing test failed");

        $finish;
    end

endmodule
