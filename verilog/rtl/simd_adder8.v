`timescale 1ns/1ps
// SIMD reconfigurable 8-bit adder
// simd_mode = 0 : one 8-bit add
// simd_mode = 1 : two independent 4-bit adds

module simd_adder8 (
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    input        simd_mode,
    output [7:0] sum,
    output       cout,
    output       cout_lo
);
    wire c4_gated;

    cla4 cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin), .sum(sum[3:0]), .cout(cout_lo));

    carry_gate gate (.c_in(cout_lo), .simd_mode(simd_mode), .c_out(c4_gated));

    cla4 cla1 (.a(a[7:4]), .b(b[7:4]), .cin(c4_gated), .sum(sum[7:4]), .cout(cout));
endmodule
