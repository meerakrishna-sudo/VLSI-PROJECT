`timescale 1ns/1ps
// passes the carry in 8-bit mode, blocks it in dual 4-bit mode

module carry_gate (
    input  c_in,
    input  simd_mode,
    output c_out
);
    assign c_out = c_in & ~simd_mode;
endmodule
