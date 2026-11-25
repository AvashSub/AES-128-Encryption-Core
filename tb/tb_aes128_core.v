`timescale 1ns/1ps

module tb_aes128_core;
    reg        clk, rst_n;
    reg  [7:0] din;
    reg        din_valid, key_sel, start, dout_rd;
    wire [7:0] dout;
    wire       busy, done;

    integer errors;

    aes128_core dut (
        .clk(clk), .rst_n(rst_n), .din(din), .din_valid(din_valid),
        .key_sel(key_sel), .start(start), .dout_rd(dout_rd),
        .dout(dout), .busy(busy), .done(done)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Drive inputs on the falling edge so the DUT samples them cleanly
    task load_byte(input sel, input [7:0] b);
        begin
            @(negedge clk);
            din = b; key_sel = sel; din_valid = 1'b1;
            @(negedge clk);
            din_valid = 1'b0;
        end
    endtask

    task run_block(input [127:0] pt, input [127:0] key, input [127:0] exp);
        integer k, cycles;
        reg [127:0] got;
        begin
            for (k = 0; k < 16; k = k + 1) load_byte(1'b1, key[127-8*k -: 8]);
            for (k = 0; k < 16; k = k + 1) load_byte(1'b0, pt[127-8*k -: 8]);

            @(negedge clk); start = 1'b1;
            @(negedge clk); start = 1'b0;

            cycles = 0;
            while (!done) begin
                @(negedge clk);
                cycles = cycles + 1;
            end
            assert (cycles == 10) else begin
                errors = errors + 1;
                $error("LATENCY: expected 10 round cycles after start, got %0d", cycles);
            end

            for (k = 0; k < 16; k = k + 1) begin
                got[127-8*k -: 8] = dout;
                dout_rd = 1'b1;
                @(negedge clk);
                dout_rd = 1'b0;
            end

            assert (got === exp) $display("PASS: %h", got);
            else begin
                errors = errors + 1;
                $error("MISMATCH: got %h, expected %h", got, exp);
            end
        end
    endtask

    // Start a block, then reset the core partway through the rounds
    task reset_midrun(input [127:0] pt, input [127:0] key);
        integer k;
        begin
            for (k = 0; k < 16; k = k + 1) load_byte(1'b1, key[127-8*k -: 8]);
            for (k = 0; k < 16; k = k + 1) load_byte(1'b0, pt[127-8*k -: 8]);

            @(negedge clk); start = 1'b1;
            @(negedge clk); start = 1'b0;
            repeat (3) @(negedge clk);

            assert (busy === 1'b1) else begin
                errors = errors + 1;
                $error("expected busy during the run before reset");
            end

            rst_n = 1'b0;
            #1;
            assert (busy === 1'b0 && done === 1'b0) else begin
                errors = errors + 1;
                $error("reset did not clear busy/done");
            end
            @(negedge clk);
            rst_n = 1'b1;
            $display("PASS: mid-run reset handled, core idle");
        end
    endtask

    initial begin
        errors = 0;
        rst_n = 1'b0; din = 8'h00; din_valid = 1'b0;
        key_sel = 1'b0; start = 1'b0; dout_rd = 1'b0;
        #22 rst_n = 1'b1;

        // FIPS-197 Appendix B
        run_block(128'h3243f6a8885a308d313198a2e0370734,
                  128'h2b7e151628aed2a6abf7158809cf4f3c,
                  128'h3925841d02dc09fbdc118597196a0b32);

        // FIPS-197 Appendix C.1 (second block, no reset in between)
        run_block(128'h00112233445566778899aabbccddeeff,
                  128'h000102030405060708090a0b0c0d0e0f,
                  128'h69c4e0d86a7b0430d8cdb78070b4c55a);

        // "Hello World !!!!" with key "Northeastern3YZs" (proposal slides)
        run_block(128'h48656C6C6F20576F726C642021212121,
                  128'h4E6F727468656173_7465726E33595A73,
                  128'h21794F5B6B582B7A6E6F7C3442732B5A);

        // Reset in the middle of a run, then confirm the core recovers
        reset_midrun(128'h00112233445566778899aabbccddeeff,
                     128'h000102030405060708090a0b0c0d0e0f);
        run_block(128'h00112233445566778899aabbccddeeff,
                  128'h000102030405060708090a0b0c0d0e0f,
                  128'h69c4e0d86a7b0430d8cdb78070b4c55a);

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end

    // Safety net in case done never rises
    initial begin
        #200000;
        $display("TIMEOUT: done never asserted");
        $finish;
    end
endmodule
