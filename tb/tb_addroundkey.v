`timescale 1ns/1ps

module tb_addroundkey;
    reg  [127:0] state_in;
    reg  [127:0] round_key;
    wire [127:0] state_out;
    integer      errors;

    addroundkey dut (.state_in(state_in), .round_key(round_key), .state_out(state_out));

    // XORing the same key twice must give back the original state
    task check_self_inverse;
        begin
            #1;
            assert ((state_out ^ round_key) === state_in) else begin
                errors = errors + 1;
                $error("XOR with the key twice did not restore the state");
            end
        end
    endtask

    initial begin
        errors = 0;

        // FIPS-197 Appendix B, round 1: after MixColumns, round key 1
        state_in  = 128'h046681e5e0cb199a48f8d37a2806264c;
        round_key = 128'ha0fafe1788542cb123a339392a6c7605;
        #1;
        assert (state_out === 128'ha49c7ff2689f352b6b5bea43026a5049) else begin
            errors = errors + 1;
            $error("FIPS vector: got %h", state_out);
        end
        check_self_inverse;

        // Zero key leaves the state unchanged
        round_key = 128'h0;
        check_self_inverse;
        assert (state_out === state_in) else begin
            errors = errors + 1;
            $error("zero key changed the state");
        end

        // All-ones key flips every bit
        round_key = {128{1'b1}};
        check_self_inverse;
        assert (state_out === ~state_in) else begin
            errors = errors + 1;
            $error("all-ones key did not invert the state");
        end

        if (errors == 0) $display("PASS: addroundkey matches FIPS-197 and the XOR properties");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
