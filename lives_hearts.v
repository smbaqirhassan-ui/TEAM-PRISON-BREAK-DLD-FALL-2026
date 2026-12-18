`timescale 1ns / 1ps
//draws the three hearts, lost ones turn dark
module lives_hearts #(
    parameter X0 = 111,
    parameter Y0 = 14,
    parameter PITCH = 23
)(
    input  wire [9:0]  x,
    input  wire [9:0]  y,
    input  wire [1:0]  lives,
    output wire        pix,
    output wire [11:0] rgb
);
    wire h1 = (x >= X0)           && (x < X0 + 20);
    wire h2 = (x >= X0 + PITCH)   && (x < X0 + PITCH + 20);
    wire h3 = (x >= X0 + 2*PITCH) && (x < X0 + 2*PITCH + 20);

    wire [9:0] off_x = h1 ? x - X0 : h2 ? x - (X0 + PITCH) : x - (X0 + 2*PITCH);
    wire [9:0] off_y = y - Y0;
    reg [19:0] bits;
    always @(*) begin
        case (off_y[3:0])
            0: bits = 20'b00111110000001111100;
            1: bits = 20'b01111111100111111110;
            2: bits = 20'b11111111111111111111;
            3: bits = 20'b11111111111111111111;
            4: bits = 20'b11111111111111111111;
            5: bits = 20'b11111111111111111111;
            6: bits = 20'b01111111111111111110;
            7: bits = 20'b01111111111111111110;
            8: bits = 20'b00111111111111111100;
            9: bits = 20'b00011111111111111000;
            10: bits = 20'b00001111111111110000;
            11: bits = 20'b00000111111111100000;
            12: bits = 20'b00000011111111000000;
            13: bits = 20'b00000001111110000000;
            14: bits = 20'b00000000111100000000;
            default: bits = 20'd0;
        endcase
    end

    assign pix = (h1 || h2 || h3) && (y >= Y0) && (y < Y0 + 15) && bits[19 - off_x[4:0]];
    assign rgb = (lives >= (h1 ? 2'd1 : h2 ? 2'd2 : 2'd3)) ? 12'hF34 : 12'h222;
endmodule
