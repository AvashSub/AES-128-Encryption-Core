// MixColumns for one 32-bit column of the AES state.
// Column bytes: a[31:24] = a0, a[23:16] = a1, a[15:8] = a2, a[7:0] = a3.

module mixcolumns (
    input  wire [31:0] col_in,
    output wire [31:0] col_out
);

    // Multiply a byte by 2 in GF(2^8)
    function [7:0] xtime;
        input [7:0] b;
        begin
            xtime = (b << 1) ^ (b[7] ? 8'h1b : 8'h00);
        end
    endfunction

    wire [7:0] a0 = col_in[31:24];
    wire [7:0] a1 = col_in[23:16];
    wire [7:0] a2 = col_in[15:8];
    wire [7:0] a3 = col_in[7:0];

    // Each output byte is a combination of the four input bytes
    // (FIPS-197 Section 5.1.3). 3*x is written as xtime(x) ^ x.
    wire [7:0] b0 = xtime(a0) ^ (xtime(a1) ^ a1) ^ a2 ^ a3;
    wire [7:0] b1 = a0 ^ xtime(a1) ^ (xtime(a2) ^ a2) ^ a3;
    wire [7:0] b2 = a0 ^ a1 ^ xtime(a2) ^ (xtime(a3) ^ a3);
    wire [7:0] b3 = (xtime(a0) ^ a0) ^ a1 ^ a2 ^ xtime(a3);

    assign col_out = {b0, b1, b2, b3};

endmodule
