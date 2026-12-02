`timescale 1ns/1ps

module tb_top_simd;
    reg         clk;
    reg  [15:0] sw;
    reg  [3:0]  btn;
    wire [15:0] led;
    wire [7:0]  ja;
    integer     i, k, errors;
    reg  [9:0]  exp;
    reg  [4:0]  lo, hi;
    reg  [8:0]  full;

    top_simd #(.FAST_DIV(5), .SLOW_DIV(20), .BTN_SAMPLE(4)) dut (
        .clk(clk), .sw(sw), .btn(btn), .led(led), .ja(ja)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;
    always @(negedge clk) begin
        lo   = dut.u_add.a_q[3:0] + dut.u_add.b_q[3:0] + dut.u_add.cin_q;
        full = dut.u_add.a_q + dut.u_add.b_q + dut.u_add.cin_q;
        if (dut.u_add.mode_q) begin
            hi  = dut.u_add.a_q[7:4] + dut.u_add.b_q[7:4];
            exp = {lo[4], hi[4], hi[3:0], lo[3:0]};
        end else
            exp = {lo[4], full[8], full[7:0]};
    end

    task press(input integer n);
        begin
            btn[n] = 1'b1; repeat (20) @(posedge clk);
            btn[n] = 1'b0; repeat (20) @(posedge clk);
        end
    endtask

    task check_run(input [15:0] s, input integer n);
        begin
            sw = s;
            repeat (4) @(posedge clk);
            for (i = 0; i < n; i = i + 1) begin
                @(posedge clk); #1;
                if (led[9:0] !== exp || led[10] !== ja[0] || ja[1] !== led[7] || ja[2] !== led[8]
                    || ja[4] !== led[3] || ja[5] !== led[9]) begin
                    errors = errors + 1;
                    $display("FAIL sw=%h mode=%b at %0t: led=%b exp=%b", s, led[15], $time, led[9:0], exp);
                end
            end
        end
    endtask

    task sweep;
        begin
            check_run(16'h00FF, 100);
            check_run(16'h010F, 50);
            check_run(16'h4235, 50);
            for (k = 0; k < 6; k = k + 1)
                check_run({k[7:0] * 8'd37, k[7:0] * 8'd91}, 50);
        end
    endtask

    initial begin
        $dumpfile("sim/tb_top_simd.vcd");
        $dumpvars(0, tb_top_simd);
        errors = 0;
        btn = 4'b0000;

        sweep;
        $display("8-bit mode, slow cin checked");
        press(3);
        sweep;
        $display("8-bit mode, fast cin checked");
        press(1);
        if (led[15] !== 1'b1) errors = errors + 1;
        sweep;
        $display("SIMD mode, fast cin checked");
        press(3);
        sweep;
        $display("SIMD mode, slow cin checked");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
