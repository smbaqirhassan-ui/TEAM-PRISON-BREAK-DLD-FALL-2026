`timescale 1ns / 1ps
// random number for the green zone position
module lfsr5(
    input wire clk,
    output reg [4:0] q = 5'b10101
);
    always @(posedge clk)
        q <= {q[3:0], q[4] ^ q[2]};
endmodule
