`timescale 1ns/1ps
// SIMD 8-bit adder with input and output registers

module simd_adder8_reg (
    input            clk,
    input      [7:0] a,
    input      [7:0] b,
    input            cin,
    input            simd_mode,
    output reg [7:0] sum,
    output reg       cout,
    output reg       cout_lo
);
    reg  [7:0] a_q, b_q;
    reg        cin_q, mode_q;
    wire [7:0] sum_c;
    wire       cout_c, cout_lo_c;

    always @(posedge clk) begin
        a_q    <= a;
        b_q    <= b;
        cin_q  <= cin;
        mode_q <= simd_mode;
    end

    simd_adder8 u_simd (
        .a(a_q), .b(b_q), .cin(cin_q), .simd_mode(mode_q),
        .sum(sum_c), .cout(cout_c), .cout_lo(cout_lo_c)
    );

    always @(posedge clk) begin
        sum     <= sum_c;
        cout    <= cout_c;
        cout_lo <= cout_lo_c;
    end
endmodule
