`timescale 1ns / 1ps
// writes a string on screen
module text_draw #(
    parameter X0  = 0,
    parameter Y0  = 0,
    parameter LEN = 1,
    parameter BIG = 0,
    parameter ADV = (8 << BIG)
)(
    input wire [9:0] x,
    input wire [9:0] y,
    input wire [LEN*8-1:0] message,
    output wire pix
);
    wire in_box;
    wire [9:0] off_x;
    wire [9:0] off_y;
    wire [9:0] char_num;
    wire [9:0] cell_x;
    wire [2:0] col;
    wire [2:0] row;
    wire [7:0] char_code;
    wire [4:0] row_bits;

    assign in_box = (x >= X0) && (x < X0 + LEN * ADV) &&
                    (y >= Y0) && (y < Y0 + (8 << BIG));
    assign off_x    = x - X0;
    assign off_y    = y - Y0;
    assign char_num = off_x / ADV;
    assign cell_x   = off_x - char_num * ADV;
    assign col      = cell_x >> BIG;
    assign row      = off_y >> BIG;
    assign char_code = message[(LEN - 1 - char_num) * 8 +: 8];

    font_rom font (.ch(char_code[6:0]), .row(row), .bits(row_bits));

    assign pix = in_box && (col >= 1) && (col <= 5) && row_bits[5 - col];
endmodule
