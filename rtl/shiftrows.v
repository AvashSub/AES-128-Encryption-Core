// ShiftRows for the 128-bit AES state.
// The state is 16 bytes, s[0] through s[15], in the order they arrive.
// Row r rotates left by r positions. In this byte order, the
// column-major layout means row r is at bytes r, r+4, r+8, r+12.

module shiftrows (
    input  wire [127:0] state_in,
    output wire [127:0] state_out
);

    wire [7:0] s [0:15];
    genvar g;
    generate
        for (g = 0; g < 16; g = g + 1) begin : split
            assign s[g] = state_in[127 - 8*g -: 8];
        end
    endgenerate

    // Row 0: no shift
    // Row 1: shift left 1
    // Row 2: shift left 2
    // Row 3: shift left 3
    wire [7:0] t [0:15];
    assign t[0]  = s[0];   assign t[4]  = s[4];   assign t[8]  = s[8];   assign t[12] = s[12];
    assign t[1]  = s[5];   assign t[5]  = s[9];   assign t[9]  = s[13];  assign t[13] = s[1];
    assign t[2]  = s[10];  assign t[6]  = s[14];  assign t[10] = s[2];   assign t[14] = s[6];
    assign t[3]  = s[15];  assign t[7]  = s[3];   assign t[11] = s[7];   assign t[15] = s[11];

    assign state_out = {t[0], t[1], t[2], t[3], t[4], t[5], t[6], t[7],
                        t[8], t[9], t[10], t[11], t[12], t[13], t[14], t[15]};

endmodule
