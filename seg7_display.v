`timescale 1ns / 1ps

// shows the time on the 4 digit display
module seg7_display(
    input wire clk,
    input wire [3:0] d0,
    input wire [3:0] d1,
    input wire [3:0] d2,
    input wire [3:0] d3,
    output wire [6:0] seg,
    output reg dp,
    output reg [3:0] an
);

    reg [16:0] refresh = 0;
    reg [3:0] digit;

    always @(posedge clk)
        refresh <= refresh + 1'b1;

    wire [1:0] S = refresh[16:15];

    always @(*) begin
        digit = (S == 2'b00) ? d0 :
                (S == 2'b01) ? d1 :
                (S == 2'b10) ? d2 : d3;

        an = (S == 2'b00) ? 4'b1110 :
             (S == 2'b01) ? 4'b1101 :
             (S == 2'b10) ? 4'b1011 : 4'b0111;

        dp = (S == 2'b10) ? 1'b0 : 1'b1;
    end

    segment_Decoder decoder (digit, seg);

endmodule
