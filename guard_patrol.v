`timescale 1ns / 1ps
// guard walks left and right and turns at the ends
module guard_patrol #(
    parameter [9:0] X_LEFT      = 10'd72,
    parameter [9:0] X_RIGHT     = 10'd504,
    parameter [9:0] X_START     = 10'd72,
    parameter       FACE_START  = 1'b1
)(
    input  wire clk,
    input  wire init,
    input  wire tick,
    output reg [9:0] x= X_START,
    output reg face = FACE_START
);
    always @(posedge clk) begin
        if (init) begin 
            x    <= X_START;
            face <= FACE_START;
        end else if (tick) begin
            if (face) begin 
                if (x + 10'd1 >= X_RIGHT) 
                    begin x <= X_RIGHT; face <= 1'b0; 
                end
                else
                   x <= x + 10'd1;
            end else begin
                if (x <= X_LEFT + 10'd1)  begin x <= X_LEFT;  face <= 1'b1; end
                else                            x <= x - 10'd1;
            end
        end
    end
endmodule
