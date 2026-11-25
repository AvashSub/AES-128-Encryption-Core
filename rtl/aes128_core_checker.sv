// Assertion checker for aes128_core. Testbench-only: never give this file to Genus.
// Attached to the core with "bind", so aes128_core.v itself stays unchanged.

module aes128_core_checker (
    input wire       clk,
    input wire       rst_n,
    input wire       din_valid,
    input wire       start,
    input wire       dout_rd,
    input wire [7:0] dout,
    input wire       busy,
    input wire       done,
    input wire [3:0] round_q
);

    default clocking @(posedge clk); endclocking
    default disable iff (!rst_n);

    // busy and done are never high together
    a_exclusive: assert property (!(busy && done))
        else $error("busy and done both high");

    // A start while idle makes the core busy on the next cycle
    a_start_busy: assert property ((start && !busy) |=> busy)
        else $error("start did not raise busy");

    // Busy lasts exactly 10 cycles (rounds 1..10), then drops
    a_busy_len: assert property ($rose(busy) |-> busy [*10] ##1 !busy)
        else $error("busy was not high for exactly 10 cycles");

    // done rises exactly when busy falls
    a_done_on_finish: assert property ($fell(busy) |-> done)
        else $error("done not set when rounds finished");

    // done only clears when a new start or load begins
    a_done_clear: assert property ($fell(done) |-> $past(start || din_valid))
        else $error("done cleared without a start or load");

    // Round counter is nonzero exactly while busy, and counts up by 1 each cycle
    a_round_range: assert property (busy == (round_q != 4'd0))
        else $error("round counter and busy disagree");
    a_round_step: assert property ((busy && $past(busy)) |-> round_q == $past(round_q) + 4'd1)
        else $error("round counter did not increment by 1");

    // Outputs are never X/Z after reset
    a_known: assert property (!$isunknown({dout, busy, done}))
        else $error("X/Z on outputs");

    // Input protocol: the core ignores these while busy, so the testbench must not drive them
    a_no_io_while_busy: assert property (busy |-> !(din_valid || start || dout_rd))
        else $error("testbench drove an input while busy");

endmodule

// Attach the checker to every aes128_core instance, wiring signals by name
bind aes128_core aes128_core_checker chk (.*);
