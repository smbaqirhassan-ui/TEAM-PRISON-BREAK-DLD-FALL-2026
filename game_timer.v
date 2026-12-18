`timescale 1ns / 1ps
// counts mm:ss while run is high
module game_timer #(
    parameter TICKS = 25_000_000
)(
    input wire clk,
    input wire clear,
    input wire run,
    output reg [3:0] sec_ones = 0,
    output reg [3:0] sec_tens = 0,
    output reg [3:0] min_ones = 0,
    output reg [3:0] min_tens = 0
);
    reg [26:0] tick_count = 0;

    always @(posedge clk) begin
        if (clear) begin
            tick_count <= 0;
            sec_ones <= 0; sec_tens <= 0; min_ones <= 0; min_tens <= 0;
        end else if (run) begin
            if (tick_count >= TICKS - 1) begin
                tick_count <= 0;
                if (sec_ones == 9) begin
                    sec_ones <= 0;
                    if (sec_tens == 5) begin
                        sec_tens <= 0;
                        if (min_ones == 9) begin
                            min_ones <= 0;
                            if (min_tens < 9)
                                min_tens <= min_tens + 1'b1;
                        end else
                            min_ones <= min_ones + 1'b1;
                    end else
                        sec_tens <= sec_tens + 1'b1;
                end else
                    sec_ones <= sec_ones + 1'b1;
            end else
                tick_count <= tick_count + 1'b1;
        end
    end
endmodule
