`timescale 1ns/1ps

module tb_mixcolumns;
    reg  [31:0] col_in;
    wire [31:0] col_out;
    reg  [31:0] vin  [0:5];
    reg  [31:0] vexp [0:5];
    integer     i;
    integer     errors;

    mixcolumns dut (.col_in(col_in), .col_out(col_out));

    initial begin
        errors = 0;
        // Known MixColumns test vectors (first one is FIPS-197 Section 5.1.3)
        vin[0] = 32'hdb135345; vexp[0] = 32'h8e4da1bc;
        vin[1] = 32'hf20a225c; vexp[1] = 32'h9fdc589d;
        vin[2] = 32'h01010101; vexp[2] = 32'h01010101;  // fixed point
        vin[3] = 32'hc6c6c6c6; vexp[3] = 32'hc6c6c6c6;  // fixed point
        vin[4] = 32'hd4d4d4d5; vexp[4] = 32'hd5d5d7d6;
        vin[5] = 32'h2d26314c; vexp[5] = 32'h4d7ebdf8;

        for (i = 0; i < 6; i = i + 1) begin
            col_in = vin[i];
            #1;
            assert (col_out === vexp[i]) else begin
                errors = errors + 1;
                $error("vector %0d: in %h got %h expected %h", i, vin[i], col_out, vexp[i]);
            end
        end

        if (errors == 0) $display("PASS: mixcolumns matches all 6 vectors");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
