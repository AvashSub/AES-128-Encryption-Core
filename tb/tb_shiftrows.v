`timescale 1ns/1ps

module tb_shiftrows;
    reg  [127:0] state_in;
    wire [127:0] state_out;
    integer      errors;

    shiftrows dut (.state_in(state_in), .state_out(state_out));

    initial begin
        errors = 0;

        // FIPS-197 Appendix B, round 1: after SubBytes -> after ShiftRows
        state_in = 128'hd42711aee0bf98f1b8b45de51e415230;
        #1;
        assert (state_out === 128'hd4bf5d30e0b452aeb84111f11e2798e5) else begin
            errors = errors + 1;
            $error("FIPS vector: got %h", state_out);
        end

        // Index pattern 00 01 02 ... 0f: shows exactly which byte lands where
        state_in = 128'h000102030405060708090a0b0c0d0e0f;
        #1;
        assert (state_out === 128'h00050a0f04090e03080d02070c01060b) else begin
            errors = errors + 1;
            $error("Index pattern: got %h", state_out);
        end

        if (errors == 0) $display("PASS: shiftrows matches FIPS-197 and the index pattern");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
