// One step of AES-128 key expansion: round key N -> round key N+1.
// Key words: w0 = key_in[127:96] ... w3 = key_in[31:0] (byte 0 in the top bits,
// same order as the state).

module keyexp (
    input  wire [127:0] key_in,
    input  wire [7:0]   rcon,
    output wire [127:0] key_out
);

    wire [31:0] w0 = key_in[127:96];
    wire [31:0] w1 = key_in[95:64];
    wire [31:0] w2 = key_in[63:32];
    wire [31:0] w3 = key_in[31:0];

    // RotWord: rotate the last word left by one byte
    wire [31:0] rot = {w3[23:0], w3[31:24]};

    // SubWord: run each byte of the rotated word through the S-box
    wire [31:0] sub;
    sbox s0 (.in(rot[31:24]), .out(sub[31:24]));
    sbox s1 (.in(rot[23:16]), .out(sub[23:16]));
    sbox s2 (.in(rot[15:8]),  .out(sub[15:8]));
    sbox s3 (.in(rot[7:0]),   .out(sub[7:0]));

    // XOR the round constant into the top byte
    wire [31:0] temp = sub ^ {rcon, 24'h000000};

    // Each new word is the old word XOR the previous new word
    wire [31:0] nw0 = w0 ^ temp;
    wire [31:0] nw1 = w1 ^ nw0;
    wire [31:0] nw2 = w2 ^ nw1;
    wire [31:0] nw3 = w3 ^ nw2;

    assign key_out = {nw0, nw1, nw2, nw3};

endmodule
