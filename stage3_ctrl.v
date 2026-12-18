`timescale 1ns / 1ps
// walk in first, then digging starts
module stage3_ctrl(
    input wire clk,
    input wire start,
    input wire frame_tick,
    input wire tunnel_done,
    input wire tunnel_fail,
    output reg active = 0,
    output reg lost = 0,
    output reg entering = 0,
    output reg [7:0] enter_frames = 0
);
    always @(posedge clk) begin
        if (start) begin
            active <= 0; lost <= 0; enter_frames <= 0;
            entering <= 1;
        end else if (entering) begin
            if (frame_tick) begin
                if (enter_frames == 157) begin
                    entering <= 0;
                    active <= 1;
                end else
                    enter_frames <= enter_frames + 1'b1;
            end
        end else if (tunnel_done) begin
            active <= 0;
        end else if (tunnel_fail) begin
            active <= 0;
            lost <= 1;
        end
    end
endmodule
