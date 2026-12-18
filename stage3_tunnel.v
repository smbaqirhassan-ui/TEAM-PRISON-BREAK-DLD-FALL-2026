`timescale 1ns / 1ps
// moving marker, hits and misses
module stage3_tunnel #(
    parameter PAUSE_TICKS = 12_500_000
)(
    input wire clk,
    input wire stage_active,
    input wire action_pulse,
    input wire frame_tick,
    input wire [4:0] lfsr_val,
    output reg [8:0] marker_x = 0,
    output reg [8:0] zone_start = 100,
    output wire [8:0] zone_end,
    output reg [1:0] hit_count = 0,
    output reg [1:0] miss_count = 0,
    output wire [1:0] lives,
    output reg [2:0] state = 3'd0,
    output reg last_hit = 0,
    output wire tunnel_done,
    output wire tunnel_fail
);
    localparam IDLE  = 3'd0;
    localparam SWEEP = 3'd1;
    localparam CHECK = 3'd2;
    localparam HIT   = 3'd3;
    localparam MISS  = 3'd4;
    localparam PAUSE = 3'd5;
    localparam DONE  = 3'd6;
    localparam FAIL  = 3'd7;
    localparam MAX_POS = 313;
    localparam [8:0] ZONE_W = 9'd43;   // green zone width in steps (about 64 px on screen)

    reg direction = 0;
    reg last_was_miss = 0;
    reg [1:0] turn_count = 0;
    reg [25:0] pause_timer = 0;
    reg [3:0] step;
    wire in_zone;

    assign zone_end = zone_start + ZONE_W;
    assign lives = 2'd3 - miss_count;
    // hit zone == green bar: the marker's centre (drawn 3px right of its left edge = 2 steps) must be inside it
    wire [8:0] marker_c = marker_x + 9'd2;
    assign in_zone = (marker_c >= zone_start) && (marker_c < zone_end);
    assign tunnel_done = (state == DONE);
    assign tunnel_fail = (state == FAIL);

    // marker gets faster after every try
    always @(*) begin
        case (turn_count)
            0: step = 4;
            1: step = 6;
            2: step = 8;
            default: step = 10;
        endcase
    end

    always @(posedge clk) begin
        begin
            case (state)
                IDLE: if (stage_active) begin
                    hit_count <= 0;
                    miss_count <= 0;
                    last_hit <= 0;
                    last_was_miss <= 0;
                    turn_count <= 0;
                    marker_x <= 0;
                    direction <= 0;
                    zone_start <= 9'd8 + {1'b0, lfsr_val, 3'b000} - {4'b0, lfsr_val};   // 8..225 so the zone stays on the bar
                    state <= SWEEP;
                end
                SWEEP: begin
                    if (action_pulse)
                        state <= CHECK;
                    else if (frame_tick) begin
                        if (direction == 0) begin
                            if (marker_x + step >= MAX_POS) begin
                                marker_x <= MAX_POS;
                                direction <= 1;
                            end else
                                marker_x <= marker_x + step;
                        end else begin
                            if (marker_x <= step) begin
                                marker_x <= 0;
                                direction <= 0;
                            end else
                                marker_x <= marker_x - step;
                        end
                    end
                end
                CHECK: begin
                    if (turn_count < 3)
                        turn_count <= turn_count + 1'b1;
                    if (in_zone)
                        state <= HIT;
                    else
                        state <= MISS;
                end
                HIT: begin
                    hit_count <= hit_count + 1'b1;
                    last_hit <= 1;
                    last_was_miss <= 0;
                    if (hit_count == 2)
                        state <= DONE;
                    else begin
                        pause_timer <= 0;
                        state <= PAUSE;
                    end
                end
                // two misses in a row or three in total means caught
                MISS: begin
                    miss_count <= miss_count + 1'b1;
                    last_hit <= 0;
                    last_was_miss <= 1;
                    if (last_was_miss || miss_count == 2)
                        state <= FAIL;
                    else begin
                        pause_timer <= 0;
                        state <= PAUSE;
                    end
                end
                PAUSE: begin
                    if (pause_timer >= PAUSE_TICKS - 1) begin
                        zone_start <= 9'd8 + {1'b0, lfsr_val, 3'b000} - {4'b0, lfsr_val};   // 8..225 so the zone stays on the bar
                        state <= SWEEP;
                    end else
                        pause_timer <= pause_timer + 1'b1;
                end
                DONE: state <= IDLE;
                FAIL: state <= IDLE;
                default: state <= IDLE;
            endcase
        end
    end
endmodule
