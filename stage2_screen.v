`timescale 1ns / 1ps
// stage 2 picture
module stage2_screen #(
    parameter MV_HOLD = 750_000
)(
    input  wire        clk,
    input  wire [9:0]  x, y,
    input  wire [9:0]  player_x, player_y,
    input  wire [9:0]  guard0_x, guard1_x,
    input  wire        guard0_face, guard1_face,
    input  wire [59:0] obs_x, obs_y,
    input  wire        alert,
    input  wire        celebrate,
    output reg  [11:0] color,
    output wire        ch_en,
    output wire [2:0]  ch_frame,
    output wire [9:0]  ch_x, ch_y,
    output wire [12:0] ch_inv,
    output wire        ch_flip
);
    localparam [9:0] G0_Y = 10'd120, G1_Y = 10'd360;
    localparam [9:0] OW = 10'd56, OH = 10'd32;

    localparam [11:0] BG = 12'h013, GRID = 12'h136, HDR_LINE = 12'h124, FLOOR = 12'h001,
                      FLOOR_GRID = 12'h012, PANEL_BRD = 12'hFD5, C_RULE = 12'hFE6,
                      DOOR_GREY = 12'h777, DOOR_BLUE = 12'h227;

    wire c0, h0, b0, s0, c1, h1, b1, s1;
    guard_vision #(.GY(G0_Y), .DOWN(1)) u_v0 (.gx(guard0_x), .pcx(x), .pcy(y),
        .obs_x(obs_x), .obs_y(obs_y), .in_cone(c0), .hidden(h0), .in_body(b0), .seen(s0));
    guard_vision #(.GY(G1_Y), .DOWN(0)) u_v1 (.gx(guard1_x), .pcx(x), .pcy(y),
        .obs_x(obs_x), .obs_y(obs_y), .in_cone(c1), .hidden(h1), .in_body(b1), .seen(s1));
    wire cone0 = c0 & ~h0, cone1 = c1 & ~h1;
    wire [9:0] cd0 = y - (G0_Y + 10'd24);
    wire [9:0] cd1 = G1_Y - y;
    wire [9:0] cd  = cone0 ? cd0 : cd1;
    wire [1:0] cone_band = (cd < 10'd48) ? 2'd0 : (cd < 10'd96) ? 2'd1 : 2'd2;

    integer k;
    reg in_obs, in_obs_edge;
    reg [9:0] ox, oy;
    always @(*) begin
        in_obs = 1'b0; in_obs_edge = 1'b0;
        for (k = 0; k < 6; k = k + 1) begin
            ox = obs_x[k*10 +: 10];
            oy = obs_y[k*10 +: 10];
            if (x >= ox && x < ox + OW && y >= oy && y < oy + OH) begin
                in_obs = 1'b1;
                if (x < ox + 2 || x >= ox + OW - 2 || y < oy + 2 || y >= oy + OH - 2 ||
                    (x >= ox + 27 && x < ox + 29))
                    in_obs_edge = 1'b1;
            end
        end
    end

    wire in_grid   = (x[4:0] == 0) || (y[4:0] == 0);
    wire in_room   = (x >= 40) && (x < 600) && (y >= 48) && (y < 464);
    wire in_frame  = (x >= 36) && (x < 604) && (y >= 44) && (y < 468) && !in_room;
    wire in_finish = (x >= 40) && (x < 600) && (y >= 440) && (y < 464);
    wire chk       = x[3] ^ y[3];
    wire alert_zone = (x < 8) || (x >= 632) || (y < 8) || (y >= 472);

    wire in_g0 = (x >= guard0_x) && (x < guard0_x + 24) && (y >= G0_Y) && (y < G0_Y + 24);
    wire in_g1 = (x >= guard1_x) && (x < guard1_x + 24) && (y >= G1_Y) && (y < G1_Y + 24);
    wire [4:0] g0_c = x - guard0_x, g0_r = y - G0_Y;
    wire [4:0] g1_c = x - guard1_x, g1_r = y - G1_Y;
    wire [3:0] g0_idx, g1_idx;
    wire [11:0] g0_rgb, g1_rgb;
    guard_down_sprite sp_g0 (.row(g0_r), .col(guard0_face ? g0_c : 5'd23 - g0_c), .idx(g0_idx));
    guard_up_sprite   sp_g1 (.row(g1_r), .col(guard1_face ? g1_c : 5'd23 - g1_c), .idx(g1_idx));
    guard_palette pal0 (.i(g0_idx), .rgb(g0_rgb));
    guard_palette pal1 (.i(g1_idx), .rgb(g1_rgb));

    wire hint_txt;
    text_draw #(168, 470, 38, 0) tx_hint (x, y, "HIDE BEHIND CRATES TO AVOID THE GUARDS", hint_txt);

    always @(*) begin
        color = BG;
        if (in_grid) color = GRID;
        if (in_frame) color = PANEL_BRD;
        if (in_room) color = in_grid ? FLOOR_GRID : FLOOR;
        if (in_room && (cone0 | cone1))
            color = (cone_band == 2'd0) ? 12'h762 : (cone_band == 2'd1) ? 12'h643 : 12'h523;
        if (in_finish) color = chk ? 12'hFFF : HDR_LINE;
        if (in_obs)  color = in_obs_edge ? DOOR_BLUE : DOOR_GREY;
        if (in_g0 && g0_idx != 0) color = g0_rgb;
        if (in_g1 && g1_idx != 0) color = g1_rgb;
        if (hint_txt) color = C_RULE;
        if (alert && alert_zone) color = 12'hF00;
    end

    reg [9:0]  last_px = 10'd312, last_py = 10'd56;
    reg [19:0] mv_cnt  = 20'd0;
    reg [23:0] anim    = 24'd0;
    reg        face    = 1'b1;
    always @(posedge clk) begin
        last_px <= player_x; last_py <= player_y;
        if (player_x > last_px) face <= 1'b1;
        else if (player_x < last_px) face <= 1'b0;
        if (player_x != last_px || player_y != last_py) mv_cnt <= MV_HOLD;
        else if (mv_cnt != 20'd0)                       mv_cnt <= mv_cnt - 20'd1;
        if (mv_cnt != 20'd0) anim <= anim + 24'd1; else anim <= 24'd0;
    end
    wire moving = (mv_cnt != 20'd0);

    assign ch_x     = player_x - 10'd4;
    assign ch_y     = player_y - 10'd4;
    assign ch_en    = (x >= ch_x) && (x < ch_x + 10'd32) && (y >= ch_y) && (y < ch_y + 10'd32);
    assign ch_frame = celebrate ? 3'd4 : alert ? 3'd6 : moving ? (anim[21] ? 3'd2 : 3'd1) : 3'd0;
    assign ch_inv   = 13'd4096;
    assign ch_flip  = ~face;
endmodule
