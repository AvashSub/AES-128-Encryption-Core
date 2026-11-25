`timescale 1ns/1ps

module tb_sbox;
    reg  [7:0] in;
    wire [7:0] out;
    reg  [7:0] expected [0:255];
    reg        seen     [0:255];
    integer    i;
    integer    errors;

    sbox dut (.in(in), .out(out));

    initial begin
        errors = 0;
        $readmemh("sbox_expected.mem", expected);
        for (i = 0; i < 256; i = i + 1) seen[i] = 1'b0;

        for (i = 0; i < 256; i = i + 1) begin
            in = i;
            #1;

            // Output must equal the reference table
            assert (out === expected[i]) else begin
                errors = errors + 1;
                $error("MISMATCH at %0d: got %h, expected %h", i, out, expected[i]);
            end

            // The AES S-box is a bijection: no output value may repeat
            assert (!seen[out]) else begin
                errors = errors + 1;
                $error("S-box output %h repeated at input %0d", out, i);
            end
            seen[out] = 1'b1;
        end

        if (errors == 0) $display("PASS: all 256 entries match and the S-box is a bijection");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
