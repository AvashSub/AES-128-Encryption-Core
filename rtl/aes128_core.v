// Round-based AES-128 encryption core: one round per clock.
// Byte order: byte 0 (first byte in) sits in the top bits of the 128-bit
// registers, same as shiftrows / mixcolumns / keyexp.

module aes128_core (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] din,
    input  wire       din_valid,   // shift din into the selected register
    input  wire       key_sel,     // 1 = key register, 0 = state register
    input  wire       start,       // begin encryption
    input  wire       dout_rd,     // shift out the next ciphertext byte
    output wire [7:0] dout,
    output wire       busy,
    output wire       done
);

    reg [127:0] state_q;
    reg [127:0] key_q;
    reg [3:0]   round_q;           // 1..10 while running
    reg         busy_q;
    reg         done_q;

    // Round constant for the current round
    reg [7:0] rcon;
    always @(*) begin
        case (round_q)
            4'd1:    rcon = 8'h01;
            4'd2:    rcon = 8'h02;
            4'd3:    rcon = 8'h04;
            4'd4:    rcon = 8'h08;
            4'd5:    rcon = 8'h10;
            4'd6:    rcon = 8'h20;
            4'd7:    rcon = 8'h40;
            4'd8:    rcon = 8'h80;
            4'd9:    rcon = 8'h1b;
            4'd10:   rcon = 8'h36;
            default: rcon = 8'h00;
        endcase
    end

    // SubBytes: 16 S-boxes
    wire [127:0] sub_out;
    genvar g;
    generate
        for (g = 0; g < 16; g = g + 1) begin : sb
            sbox u (.in (state_q[127-8*g -: 8]),
                    .out(sub_out[127-8*g -: 8]));
        end
    endgenerate

    // ShiftRows: wiring only
    wire [127:0] shift_out;
    shiftrows u_sr (.state_in(sub_out), .state_out(shift_out));

    // MixColumns: 4 columns
    wire [127:0] mix_out;
    generate
        for (g = 0; g < 4; g = g + 1) begin : mc
            mixcolumns u (.col_in (shift_out[127-32*g -: 32]),
                          .col_out(mix_out[127-32*g -: 32]));
        end
    endgenerate

    // Key expansion: next round key, in parallel with the state path
    wire [127:0] next_key;
    keyexp u_ke (.key_in(key_q), .rcon(rcon), .key_out(next_key));

    // Round 10 skips MixColumns
    wire [127:0] pre_ark = (round_q == 4'd10) ? shift_out : mix_out;

    wire [127:0] round_out;
    addroundkey u_ark (.state_in(pre_ark), .round_key(next_key), .state_out(round_out));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q <= 128'b0;
            key_q   <= 128'b0;
            round_q <= 4'd0;
            busy_q  <= 1'b0;
            done_q  <= 1'b0;
        end else if (busy_q) begin
            // Rounds 1..10
            state_q <= round_out;
            key_q   <= next_key;
            if (round_q == 4'd10) begin
                busy_q  <= 1'b0;
                done_q  <= 1'b1;
                round_q <= 4'd0;
            end else begin
                round_q <= round_q + 4'd1;
            end
        end else if (start) begin
            // Initial AddRoundKey (plaintext ^ key), then rounds begin
            state_q <= state_q ^ key_q;
            round_q <= 4'd1;
            busy_q  <= 1'b1;
            done_q  <= 1'b0;
        end else if (din_valid) begin
            done_q <= 1'b0;
            if (key_sel) key_q   <= {key_q[119:0],   din};
            else         state_q <= {state_q[119:0], din};
        end else if (dout_rd) begin
            state_q <= {state_q[119:0], 8'h00};
        end
    end

    assign dout = state_q[127:120];
    assign busy = busy_q;
    assign done = done_q;

endmodule
