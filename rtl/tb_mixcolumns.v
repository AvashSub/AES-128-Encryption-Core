`timescale 1ns/1ps

module tb_mixcolumns;
    reg  [31:0] col_in;
    wire [31:0] col_out;

    mixcolumns dut (
        .col_in  (col_in),
        .col_out (col_out)
    );

    initial begin
        // FIPS-197 Section 5.1.3 example: db 13 53 45 -> 8e 4d a1 bc
        col_in = 32'hdb135345;
        #1;

        if (col_out === 32'h8e4da1bc)
            $display("PASS: mixcolumns matches FIPS-197");
        else
            $display("FAIL: got %h, expected 8e4da1bc", col_out);

        $finish;
    end
endmodule
