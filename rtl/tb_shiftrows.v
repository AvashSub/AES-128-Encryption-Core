`timescale 1ns/1ps

module tb_shiftrows;
    reg  [127:0] state_in;
    wire [127:0] state_out;

    shiftrows dut (
        .state_in  (state_in),
        .state_out (state_out)
    );

    initial begin
        // FIPS-197 Appendix B, round 1: state after SubBytes, read column by column
        state_in = 128'hd42711aee0bf98f1b8b45de51e415230;
        #1;

        // Expected state after ShiftRows
        if (state_out === 128'hd4bf5d30e0b452aeb84111f11e2798e5)
            $display("PASS: shiftrows matches FIPS-197");
        else
            $display("FAIL: got %h, expected d4bf5d30e0b452aeb84111f11e2798e5", state_out);

        $finish;
    end
endmodule
