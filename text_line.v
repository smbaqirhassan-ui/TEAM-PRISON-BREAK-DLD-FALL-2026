`timescale 1ns / 1ps
// text helper for stage 3, tells which letter and pixel we are on
module text_line #(
    parameter X0 = 0,
    parameter Y0 = 0,
    parameter LEN = 1,
    parameter SCALE = 2
)(
    input wire [9:0] x,
    input wire [9:0] y,
    input wire [LEN*8-1:0] message,
    output wire active,
    output wire [7:0] char_code,
    output wire [2:0] row,
    output wire [2:0] col
);
    wire [9:0] off_x = x - X0;
    wire [9:0] off_y = y - Y0;
    wire [9:0] char_num = off_x / (6 * SCALE);
    assign active = (x >= X0) && (x < X0 + LEN * 6 * SCALE) && (y >= Y0) && (y < Y0 + 8 * SCALE);
    assign char_code = active ? message[(LEN - 1 - char_num) * 8 +: 8] : 8'd32;
    assign row = off_y / SCALE;
    assign col = (off_x - char_num * 6 * SCALE) / SCALE;
endmodule
