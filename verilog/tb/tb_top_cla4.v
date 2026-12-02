`timescale 1ns/1ps

module tb_top_cla4;
    reg         clk;
    reg  [15:0] sw;
    wire [15:0] led;
    wire [7:0]  ja;
    integer     i, k, errors;
    reg  [4:0]  exp;

    top_cla4 #(.FAST_DIV(5), .SLOW_DIV(20)) dut (.clk(clk), .sw(sw), .led(led), .ja(ja));

    initial clk = 1'b0;
    always #5 clk = ~clk;
    always @(negedge clk) exp = dut.u_add.a_q + dut.u_add.b_q + dut.u_add.cin_q;

    task check_run(input [15:0] s, input integer n);
        begin
            sw = s;
            repeat (4) @(posedge clk);
            for (i = 0; i < n; i = i + 1) begin
                @(posedge clk); #1;
                if (led[4:0] !== exp || led[8] !== ja[0] || ja[2] !== led[4] || ja[1] !== led[3]) begin
                    errors = errors + 1;
                    $display("FAIL sw=%h at %0t: led=%b exp=%b", s, $time, led[4:0], exp);
                end
            end
        end
    endtask

    initial begin
        $dumpfile("sim/tb_top_cla4.vcd");
        $dumpvars(0, tb_top_cla4);
        errors = 0;

        // worst case a=1111 b=0000, slow and fast cin
        check_run(16'h000F, 100);
        check_run(16'h400F, 40);
        $display("worst case 1111+0000 checked");

        // a few other switch settings, both speeds
        for (k = 0; k < 8; k = k + 1) begin
            check_run({1'b0, k[0], 6'b0, k[3:0] * 4'd5, k[3:0] * 4'd3}, 50);
            check_run({1'b0, ~k[0], 6'b0, ~k[3:0], k[3:0] * 4'd7}, 50);
        end
        $display("other a,b checked");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
