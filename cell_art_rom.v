`timescale 1ns / 1ps
// picture of the prison cell, loaded from cell_art.mem
module cell_art_rom(
    input  wire        clk,
    input  wire [7:0]  row,
    input  wire [7:0]  col,
    output reg  [11:0] pix
);
    (* ram_style = "block" *) reg [11:0] mem [0:65535];

    initial $readmemh("cell_art.mem", mem, 0, 59903);

    always @(posedge clk)
        pix <= mem[{row, col}];
endmodule
