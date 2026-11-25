`timescale 1ns/1ps

module tb_addroundkey;
    reg  [127:0] state_in;
    reg  [127:0] round_key;
    wire [127:0] state_out;

    addroundkey dut (
        .state_in  (state_in),
        .round_key (round_key),
        .state_out (state_out)
    );

    initial begin
        // FIPS-197 Appendix B, round 1: state after MixColumns, and round key 1
        state_in  = 128'h046681e5e0cb199a48f8d37a2806264c;
        round_key = 128'ha0fafe1788542cb123a339392a6c7605;
        #1;

        // Expected: start of round 2
        if (state_out === 128'ha49c7ff2689f352b6b5bea43026a5049)
            $display("PASS: addroundkey matches FIPS-197");
        else
            $display("FAIL: got %h, expected a49c7ff2689f352b6b5bea43026a5049", state_out);

        $finish;
    end
endmodule
