`timescale 1ns/1ps

module tb_simd_adder8;
    reg  [7:0] a, b;
    reg        cin, simd_mode;
    wire [7:0] sum;
    wire       cout, cout_lo;

    integer    i, errors;
    reg  [8:0] exp8;
    reg  [4:0] exp_lo, exp_hi;

    simd_adder8 dut (
        .a(a), .b(b), .cin(cin), .simd_mode(simd_mode),
        .sum(sum), .cout(cout), .cout_lo(cout_lo)
    );

    initial begin
        $dumpfile("sim/tb_simd_adder8.vcd");
        $dumpvars(0, tb_simd_adder8);
        errors = 0;

        // mode 0: 8-bit add, all inputs
        simd_mode = 1'b0;
        for (i = 0; i < (1 << 17); i = i + 1) begin
            {cin, b, a} = i[16:0];
            #10;
            exp8 = a + b + cin;
            if ({cout, sum} !== exp8) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("FAIL mode0 a=%h b=%h cin=%b : got %b expected %b", a, b, cin, {cout, sum}, exp8);
            end
        end
        if (errors == 0) $display("PASS mode0 exhaustive 131072/131072");

        // mode 1: two 4-bit adds, upper carry-in is 0
        simd_mode = 1'b1;
        for (i = 0; i < (1 << 17); i = i + 1) begin
            {cin, b, a} = i[16:0];
            #10;
            exp_lo = a[3:0] + b[3:0] + cin;
            exp_hi = a[7:4] + b[7:4];
            if ({cout_lo, sum[3:0]} !== exp_lo || {cout, sum[7:4]} !== exp_hi) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("FAIL mode1 a=%h b=%h cin=%b : lo %b exp %b, hi %b exp %b",
                             a, b, cin, {cout_lo, sum[3:0]}, exp_lo, {cout, sum[7:4]}, exp_hi);
            end
        end
        if (errors == 0) $display("PASS mode1 exhaustive 131072/131072");

        // worst case: FF + 00, cin 0->1, mode 0
        simd_mode = 1'b0; a = 8'hFF; b = 8'h00; cin = 1'b0; #20;
        if ({cout, sum} !== 9'h0FF) begin
            errors = errors + 1;
            $display("FAIL worst case before cin edge: cout=%b sum=%h", cout, sum);
        end
        cin = 1'b1; #20;
        if ({cout, sum} !== 9'h100) begin
            errors = errors + 1;
            $display("FAIL worst case after cin edge: cout=%b sum=%h", cout, sum);
        end else
            $display("PASS worst case FF+00, cin 0->1");

        // 0F + 01 in both modes
        a = 8'h0F; b = 8'h01; cin = 1'b0;
        simd_mode = 1'b0; #20;
        if (sum !== 8'h10) begin
            errors = errors + 1;
            $display("FAIL 0F+01 mode0: got %h", sum);
        end
        simd_mode = 1'b1; #20;
        if (sum !== 8'h00 || cout_lo !== 1'b1) begin
            errors = errors + 1;
            $display("FAIL 0F+01 mode1: sum=%h cout_lo=%b", sum, cout_lo);
        end else
            $display("PASS 0F+01: mode0 = 10, mode1 = 00 with cout_lo = 1");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
