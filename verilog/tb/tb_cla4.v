`timescale 1ns/1ps

module tb_cla4;
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;

    integer    i, errors;
    reg  [4:0] expected;

    cla4 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin
        $dumpfile("sim/tb_cla4.vcd");
        $dumpvars(0, tb_cla4);
        errors = 0;

        // all 512 input combinations
        for (i = 0; i < 512; i = i + 1) begin
            {cin, b, a} = i[8:0];
            #10;
            expected = a + b + cin;
            if ({cout, sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL a=%b b=%b cin=%b : got %b expected %b", a, b, cin, {cout, sum}, expected);
            end
        end
        if (errors == 0) $display("PASS exhaustive 512/512");

        // worst case: A=1111, B=0000, cin 0->1
        a = 4'b1111; b = 4'b0000; cin = 1'b0; #20;
        if ({cout, sum} !== 5'b0_1111) begin
            errors = errors + 1;
            $display("FAIL worst case before cin edge: %b_%b", cout, sum);
        end
        cin = 1'b1; #20;
        if ({cout, sum} !== 5'b1_0000) begin
            errors = errors + 1;
            $display("FAIL worst case after cin edge: %b_%b", cout, sum);
        end else
            $display("PASS worst case 1111+0000, cin 0->1");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
