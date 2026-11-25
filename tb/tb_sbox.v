`timescale 1ns/1ps

module sbox_tb;
    reg  [7:0] in;
    wire [7:0] out;

    reg  [7:0] expected [0:255];
    integer    i;
    integer    errors;

    // Replace in/out here if your sbox.v uses different port names
    sbox dut (
        .in  (in),
        .out (out)
    );

    initial begin
        errors = 0;
        $readmemh("sbox_expected.mem", expected);

        for (i = 0; i < 256; i = i + 1) begin
            in = i;
            #1;
            if (out !== expected[i]) begin
                errors = errors + 1;
                $display("MISMATCH at %0d: got %h, expected %h", i, out, expected[i]);
            end
        end

        if (errors == 0)
            $display("PASS: all 256 entries match");
        else
            $display("FAIL: %0d mismatches", errors);

        $finish;
    end
endmodule
