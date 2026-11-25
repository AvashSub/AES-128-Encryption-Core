`timescale 1ns/1ps

module tb_keyexp;
    reg  [127:0] key_in;
    reg  [7:0]   rcon;
    wire [127:0] key_out;

    reg [127:0] expected [0:10];   // expected[0] is the cipher key itself
    reg [7:0]   rcons    [1:10];
    integer     i;
    integer     errors;

    keyexp dut (.key_in(key_in), .rcon(rcon), .key_out(key_out));

    initial begin
        errors = 0;

        expected[0]  = 128'h2b7e151628aed2a6abf7158809cf4f3c;
        expected[1]  = 128'ha0fafe1788542cb123a339392a6c7605;
        expected[2]  = 128'hf2c295f27a96b9435935807a7359f67f;
        expected[3]  = 128'h3d80477d4716fe3e1e237e446d7a883b;
        expected[4]  = 128'hef44a541a8525b7fb671253bdb0bad00;
        expected[5]  = 128'hd4d1c6f87c839d87caf2b8bc11f915bc;
        expected[6]  = 128'h6d88a37a110b3efddbf98641ca0093fd;
        expected[7]  = 128'h4e54f70e5f5fc9f384a64fb24ea6dc4f;
        expected[8]  = 128'head27321b58dbad2312bf5607f8d292f;
        expected[9]  = 128'hac7766f319fadc2128d12941575c006e;
        expected[10] = 128'hd014f9a8c9ee2589e13f0cc8b6630ca6;

        rcons[1] = 8'h01;  rcons[2] = 8'h02;  rcons[3] = 8'h04;  rcons[4]  = 8'h08;
        rcons[5] = 8'h10;  rcons[6] = 8'h20;  rcons[7] = 8'h40;  rcons[8]  = 8'h80;
        rcons[9] = 8'h1b;  rcons[10] = 8'h36;

        // Each step starts from the known-good previous key, so errors cannot cascade
        for (i = 1; i <= 10; i = i + 1) begin
            key_in = expected[i-1];
            rcon   = rcons[i];
            #1;
            assert (key_out === expected[i]) else begin
                errors = errors + 1;
                $error("round %0d: got %h, expected %h", i, key_out, expected[i]);
            end
        end

        if (errors == 0) $display("PASS: all 10 round keys match FIPS-197");
        else             $display("FAIL: %0d round keys wrong", errors);
        $finish;
    end
endmodule
