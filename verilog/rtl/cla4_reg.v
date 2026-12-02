`timescale 1ns/1ps
// 4-bit CLA with input and output registers (Fig. 1(i))

module cla4_reg (
    input            clk,
    input      [3:0] a,
    input      [3:0] b,
    input            cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg  [3:0] a_q, b_q;
    reg        cin_q;
    wire [3:0] sum_c;
    wire       cout_c;

    always @(posedge clk) begin
        a_q   <= a;
        b_q   <= b;
        cin_q <= cin;
    end

    cla4 u_cla (.a(a_q), .b(b_q), .cin(cin_q), .sum(sum_c), .cout(cout_c));

    always @(posedge clk) begin
        sum  <= sum_c;
        cout <= cout_c;
    end
endmodule
