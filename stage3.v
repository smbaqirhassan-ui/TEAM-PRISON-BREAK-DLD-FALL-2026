`timescale 1ns / 1ps
//stage 3: dig the tunnel by pressing on the green zone
module stage3 #(
    parameter PAUSE_TICKS = 12_500_000
)(
    input clk,
    input start,
    input btn_submit,
    input frame_tick,
    input  [9:0] x, input [9:0] y,
    output [11:0]rgb,
    output done,
    output fail,
    output        ch_en,
    output [2:0]  ch_frame,
    output [9:0]  ch_x, output [9:0] ch_y,
    output [12:0] ch_inv
);
    wire [4:0] lfsr_val;
    lfsr5 rng (clk, lfsr_val);

    wire digging, lost, entering, last_hit;
    wire [7:0] enter_frames;
    wire [8:0] marker_x, zone_start, zone_end;
    wire [1:0] hit_count, miss_count;
    wire [2:0] state;

    stage3_ctrl ctrl (.clk(clk), .start(start), .frame_tick(frame_tick),
        .tunnel_done(done), .tunnel_fail(fail),
        .active(digging), .lost(lost), .entering(entering), .enter_frames(enter_frames));

    stage3_tunnel #(.PAUSE_TICKS(PAUSE_TICKS)) tunnel (.clk(clk), .stage_active(digging),
        .action_pulse(btn_submit), .frame_tick(frame_tick), .lfsr_val(lfsr_val),
        .marker_x(marker_x), .zone_start(zone_start), .zone_end(zone_end),
        .hit_count(hit_count), .miss_count(miss_count), .lives(),
        .state(state), .last_hit(last_hit), .tunnel_done(done), .tunnel_fail(fail));

    stage3_screen screen (.clk(clk), .x(x), .y(y), .state(state), .last_hit(last_hit),
        .active(digging), .entering(entering), .enter_frames(enter_frames), .lost(lost),
        .marker_x(marker_x), .zone_start(zone_start), .zone_end(zone_end), .hit_count(hit_count), .miss_count(miss_count),
        .color(rgb), .ch_en(ch_en), .ch_frame(ch_frame), .ch_x(ch_x), .ch_y(ch_y), .ch_inv(ch_inv));
endmodule
