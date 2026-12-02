`timescale 1ns/1ps

module tb_cla4_reg;
    reg        clk;
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;

    integer    i, errors;
    reg  [4:0] expected, held;

    cla4_reg dut (.clk(clk), .a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/tb_cla4_reg.vcd");
        $dumpvars(0, tb_cla4_reg);
        errors = 0;
        #200;   // wait for GSR in post-synthesis simulation

        // outputs should not change before the clock edge
        @(negedge clk); a = 4'h3; b = 4'h4; cin = 1'b0;
        @(posedge clk); @(posedge clk); #1;
        if ({cout, sum} !== 5'b0_0111) begin
            errors = errors + 1;
            $display("FAIL 3+4: got %b_%b", cout, sum);
        end
        held = {cout, sum};
        @(negedge clk); a = 4'hF; b = 4'hF; cin = 1'b1;
        #2;
        if ({cout, sum} !== held) begin
            errors = errors + 1;
            $display("FAIL output changed before clock edge");
        end else
            $display("PASS outputs held until clock edge");

        // result appears two rising edges after the inputs are applied
        for (i = 0; i < 512; i = i + 1) begin
            @(negedge clk); {cin, b, a} = i[8:0];
            expected = a + b + cin;
            @(posedge clk);
            @(posedge clk); #1;
            if ({cout, sum} !== expected) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("FAIL a=%b b=%b cin=%b : got %b expected %b", a, b, cin, {cout, sum}, expected);
            end
        end
        if (errors == 0) $display("PASS exhaustive 512/512");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
