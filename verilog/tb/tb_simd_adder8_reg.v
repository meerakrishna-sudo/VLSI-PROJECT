`timescale 1ns/1ps

module tb_simd_adder8_reg;
    reg        clk;
    reg  [7:0] a, b;
    reg        cin, simd_mode;
    wire [7:0] sum;
    wire       cout, cout_lo;

    integer    i, errors;
    reg  [8:0] exp8;
    reg  [4:0] exp_lo, exp_hi;
    reg  [9:0] held;

    simd_adder8_reg dut (
        .clk(clk), .a(a), .b(b), .cin(cin), .simd_mode(simd_mode),
        .sum(sum), .cout(cout), .cout_lo(cout_lo)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/tb_simd_adder8_reg.vcd");
        $dumpvars(0, tb_simd_adder8_reg);
        errors = 0;
        #200;   // wait for GSR in post-synthesis simulation

        @(negedge clk); a = 8'h12; b = 8'h34; cin = 1'b0; simd_mode = 1'b0;
        @(posedge clk); @(posedge clk); #1;
        if ({cout, sum} !== 9'h046) begin
            errors = errors + 1;
            $display("FAIL 12+34: got cout=%b sum=%h", cout, sum);
        end
        held = {cout, cout_lo, sum};
        @(negedge clk); a = 8'hFF; b = 8'hFF; cin = 1'b1; simd_mode = 1'b1;
        #2;
        if ({cout, cout_lo, sum} !== held) begin
            errors = errors + 1;
            $display("FAIL output changed before clock edge");
        end else
            $display("PASS outputs held until clock edge");

        simd_mode = 1'b0;
        for (i = 0; i < (1 << 17); i = i + 1) begin
            @(negedge clk); {cin, b, a} = i[16:0];
            exp8 = a + b + cin;
            @(posedge clk); @(posedge clk); #1;
            if ({cout, sum} !== exp8) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("FAIL mode0 a=%h b=%h cin=%b : got %b expected %b", a, b, cin, {cout, sum}, exp8);
            end
        end
        if (errors == 0) $display("PASS mode0 exhaustive 131072/131072");

        simd_mode = 1'b1;
        for (i = 0; i < (1 << 17); i = i + 1) begin
            @(negedge clk); {cin, b, a} = i[16:0];
            exp_lo = a[3:0] + b[3:0] + cin;
            exp_hi = a[7:4] + b[7:4];
            @(posedge clk); @(posedge clk); #1;
            if ({cout_lo, sum[3:0]} !== exp_lo || {cout, sum[7:4]} !== exp_hi) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("FAIL mode1 a=%h b=%h cin=%b : lo %b exp %b, hi %b exp %b",
                             a, b, cin, {cout_lo, sum[3:0]}, exp_lo, {cout, sum[7:4]}, exp_hi);
            end
        end
        if (errors == 0) $display("PASS mode1 exhaustive 131072/131072");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
