`timescale 1ns / 1ps
// one of the five boxes showing the typed bits
module bit_box #(
    parameter X0 = 0
)(
    input wire [9:0] x,
    input wire [9:0] y,
    input wire shown,
    input wire value,
    output wire box_on,
    output reg [11:0] box_color
);
    localparam Y0 = 374;
    wire edge_px;
    wire digit_px;

    assign box_on  = (x >= X0) && (x < X0 + 40) && (y >= Y0) && (y < Y0 + 40);
    assign edge_px = (x == X0) || (x == X0 + 39) || (y == Y0) || (y == Y0 + 39);

    text_draw #(X0 + 12, Y0 + 12, 1, 1) digit (x, y, value ? "1" : "0", digit_px);

    always @(*) begin
        if (!shown)
            box_color = edge_px ? 12'h234 : 12'h002;
        else if (value)
            box_color = edge_px ? 12'h6EC : (digit_px ? 12'h002 : 12'h7FE);
        else
            box_color = edge_px ? 12'h58A : (digit_px ? 12'hEEF : 12'h347);
    end
endmodule
