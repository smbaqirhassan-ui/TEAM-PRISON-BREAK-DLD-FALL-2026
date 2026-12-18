`timescale 1ns / 1ps
//stage 2
module stage2 #(
    parameter ALERT_TICKS = 50_000_000,
    parameter BOOT_TICKS  = 12_500_000,
    parameter MOVE_DIV    = 100_000,
    parameter GUARD_DIV   = 250_000,
    parameter GUARD_DEC   = 37_500
)(
    input  wire        clk100,
    input  wire        clk,
    input  wire        start,
    input  wire        active,
    input  wire        celebrate,
    input  wire        vauxp6, vauxn6, vauxp14, vauxn14,
    input  wire [9:0]  x, y,
    output wire [11:0] rgb,
    output wire        done,
    output wire        fail,
    output wire        ch_en,
    output wire [2:0]  ch_frame,
    output wire [9:0]  ch_x, ch_y,
    output wire [12:0] ch_inv,
    output wire        ch_flip
);
    wire [9:0] vrx_r, vry_r;
    //read the joystick
    joy_xadc u_js (.clk(clk100), .vauxp6(vauxp6), .vauxn6(vauxn6),
                   .vauxp14(vauxp14), .vauxn14(vauxn14), .x(vrx_r), .y(vry_r));

    //bring the values over to the 25 MHz clock
    reg [9:0] vx_a = 10'd477, vx_b = 10'd477, vx_s = 10'd477;
    reg [9:0] vy_a = 10'd477, vy_b = 10'd477, vy_s = 10'd477;
    always @(posedge clk) begin
        vx_a <= vrx_r; vx_b <= vx_a; if (vx_a == vx_b) vx_s <= vx_b;
        vy_a <= vry_r; vy_b <= vy_a; if (vy_a == vy_b) vy_s <= vy_b;
    end

    //change these if the stick moves the wrong way
    localparam SWAP_XY = 1'b1;
    wire [9:0] jx = SWAP_XY ? vy_s : vx_s;
    wire [9:0] jy = SWAP_XY ? vx_s : vy_s;

    //middle position of the stick, learned at power up
    reg [9:0] cx = 10'd477, cy = 10'd477;
    wire [10:0] jx_e = {1'b0, jx}, jy_e = {1'b0, jy}, cx_e = {1'b0, cx}, cy_e = {1'b0, cy};

    reg [25:0] boot_cnt = 0;
    wire calibrating = (boot_cnt != BOOT_TICKS);
    always @(posedge clk) if (calibrating) boot_cnt <= boot_cnt + 1;

    reg [17:0] trk_cnt = 0;
    always @(posedge clk) trk_cnt <= trk_cnt + 1;
    wire trk_tick = (trk_cnt == 0);

    wire [10:0] rx = (jx_e > cx_e) ? (jx_e - cx_e) : (cx_e - jx_e);
    wire [10:0] ry = (jy_e > cy_e) ? (jy_e - cy_e) : (cy_e - jy_e);
    wire resting = (jx_e >= cx_e - (cx_e >> 3)) && (jx_e <= cx_e + ((11'd1023 - cx_e) >> 3)) &&
                   (jy_e >= cy_e - (cy_e >> 3)) && (jy_e <= cy_e + ((11'd1023 - cy_e) >> 3));

    always @(posedge clk) begin
        if (calibrating) begin
            cx <= jx; cy <= jy;
        end else if (trk_tick && resting) begin
            if (jx > cx) cx <= cx + 1'b1; else if (jx < cx) cx <= cx - 1'b1;
            if (jy > cy) cy <= cy + 1'b1; else if (jy < cy) cy <= cy - 1'b1;
        end
    end

    localparam [10:0] FULL = 11'd1023;
    wire [10:0] x_lo_thr = cx_e - ((cx_e >> 2) + (cx_e >> 3));
    wire [10:0] y_lo_thr = cy_e - ((cy_e >> 2) + (cy_e >> 3));
    wire [10:0] x_hi_thr = cx_e + (((FULL - cx_e) >> 2) + ((FULL - cx_e) >> 3));
    wire [10:0] y_hi_thr = cy_e + (((FULL - cy_e) >> 2) + ((FULL - cy_e) >> 3));
    wire x_high = (jx_e > x_hi_thr);
    wire x_low  = (jx_e < x_lo_thr);
    wire y_high = (jy_e > y_hi_thr);
    wire y_low  = (jy_e < y_lo_thr);

    localparam FLIP_X = 1'b1;
    localparam FLIP_Y = 1'b1;

    //only the direction pushed the most counts
    wire [10:0] x_room = (jx_e > cx_e) ? (FULL - cx_e) : cx_e;
    wire [10:0] y_room = (jy_e > cy_e) ? (FULL - cy_e) : cy_e;
    wire [21:0] x_amt  = rx * y_room;
    wire [21:0] y_amt  = ry * x_room;
    wire use_x = (x_amt >= y_amt);

    wire dir_right = use_x && (FLIP_X ? x_low  : x_high);
    wire dir_left  = use_x && (FLIP_X ? x_high : x_low);
    wire dir_up    = !use_x && (FLIP_Y ? y_low  : y_high);
    wire dir_down  = !use_x && (FLIP_Y ? y_high : y_low);


    //when caught: show red frame, then restart with faster guards
    localparam [1:0] W_RESET = 2'd0, W_RUN = 2'd1, W_ALERT = 2'd2;
    reg [1:0]  ws = W_RESET;
    reg [3:0]  rst_cnt = 4'd0;
    reg [1:0]  speed_level = 2'd0;
    reg [25:0] hold = 26'd0;
    wire s2_done, s2_caught;

    always @(posedge clk) begin
        case (ws)
            W_RESET: if (rst_cnt == 4'd8) ws <= W_RUN; else rst_cnt <= rst_cnt + 4'd1;
            W_RUN:   if (s2_caught) begin
                         ws <= W_ALERT; hold <= 26'd0;
                         if (speed_level != 2'd3) speed_level <= speed_level + 2'd1;
                     end
            W_ALERT: if (hold == ALERT_TICKS - 1) begin ws <= W_RESET; rst_cnt <= 4'd0; end
                     else hold <= hold + 26'd1;
            default: ws <= W_RESET;
        endcase
        if (start) begin ws <= W_RESET; rst_cnt <= 4'd0; speed_level <= 2'd0; end
    end

    wire stage_active = active && (ws != W_RESET);
    assign done = s2_done   && (ws == W_RUN);
    assign fail = s2_caught && (ws == W_RUN);

    wire [9:0]  px, py, g0x, g1x;
    wire        g0f, g1f, spotted, hidden;
    wire [2:0]  s2_state;
    wire [59:0] obs_x, obs_y;
    //movement and guard logic
    stage2_corridor #(.MOVE_DIV(MOVE_DIV), .GUARD_DIV(GUARD_DIV), .GUARD_DEC(GUARD_DEC)) u_corr (
        .clk(clk), .stage_active(stage_active),
        .up(dir_up), .down(dir_down), .left(dir_left), .right(dir_right),
        .speed_level(speed_level),
        .s2_done(s2_done), .s2_caught(s2_caught),
        .player_x(px), .player_y(py),
        .guard0_x(g0x), .guard1_x(g1x), .guard0_face(g0f), .guard1_face(g1f),
        .spotted(spotted), .state_out(s2_state),
        .hidden_out(hidden), .obs_x(obs_x), .obs_y(obs_y));

    //drawing
    stage2_screen u_scr (.clk(clk), .x(x), .y(y), .player_x(px), .player_y(py),
        .guard0_x(g0x), .guard1_x(g1x), .guard0_face(g0f), .guard1_face(g1f),
        .obs_x(obs_x), .obs_y(obs_y), .alert(ws == W_ALERT), .celebrate(celebrate),
        .color(rgb), .ch_en(ch_en), .ch_frame(ch_frame), .ch_x(ch_x), .ch_y(ch_y),
        .ch_inv(ch_inv), .ch_flip(ch_flip));
endmodule
