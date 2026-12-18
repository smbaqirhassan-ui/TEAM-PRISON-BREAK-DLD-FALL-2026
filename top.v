//the main FSM lives here along with the lives the timer and the VGA output
//JA1 = 0, JA2 = 1, JA3 = clear, JA4 = start / submit / dig / restart
module top #(
    parameter DEB_BITS      = 19,
    parameter TICKS_PER_SEC = 25_000_000,
    parameter CORRECT_SECS  = 2,
    parameter READY_SECS    = 2,
    parameter S2_DONE_TICKS = TICKS_PER_SEC / 2,
    parameter READY3_TICKS  = TICKS_PER_SEC * 3 / 2,
    parameter S3_FAIL_COSTS_LIFE = 1,
    parameter CAUGHT_SECS   = 3,
    parameter S3_PAUSE_TICKS = TICKS_PER_SEC / 2,
    parameter S2_ALERT_SECS = 2,
    parameter S2_BOOT_TICKS = 12_500_000,
    parameter S2_MOVE_DIV   = 100_000,
    parameter S2_GUARD_DIV  = 250_000,
    parameter S2_GUARD_DEC  = 37_500
) (
    input  clk,
    input  ja1, ja2, ja3, ja4,
    input  vauxp6, vauxn6, vauxp14, vauxn14,
    output [3:0] vgaRed, vgaGreen, vgaBlue,
    output Hsync, Vsync,
    output [2:0] led,
    output [6:0] seg, output dp, output [3:0] an
);
    // 100 MHz / 4 gives the 25 MHz pixel clock
    reg [1:0] div = 2'd0;
    always @(posedge clk) div <= div + 2'd1;
    wire clk25 = div[1];

    //one debouncer per button
    wire btn0, btn1, btn_clear, btn_submit;
    button #(DEB_BITS) b1 (.clk(clk25), .raw(ja1), .pulse(btn0));
    button #(DEB_BITS) b2 (.clk(clk25), .raw(ja2), .pulse(btn1));
    button #(DEB_BITS) b3 (.clk(clk25), .raw(ja3), .pulse(btn_clear));
    button #(DEB_BITS) b4 (.clk(clk25), .raw(ja4), .pulse(btn_submit));

    //standard 640x480 counters
    reg [9:0] hc = 10'd0, vc = 10'd0;
    reg [4:0] frames = 5'd0;
    always @(posedge clk25) begin
        if (hc == 10'd799) begin
            hc <= 10'd0;
            if (vc == 10'd524) begin vc <= 10'd0; frames <= frames + 5'd1; end
            else vc <= vc + 10'd1;
        end else hc <= hc + 10'd1;
    end
    wire active = (hc < 10'd640) && (vc < 10'd480);

    //game states
    localparam [3:0] S_START = 4'd0, S_INSTR = 4'd1, S_STAGE1 = 4'd2, S_CORRECT = 4'd3,
                     S_READY = 4'd4, S_COUNT = 4'd5, S_STAGE2 = 4'd6, S_S2DONE = 4'd7,
                     S_STAGE3 = 4'd8, S_WIN = 4'd9,  S_LOSE = 4'd10, S_CAUGHT = 4'd11,
                     S_READY3 = 4'd12, S_COUNT3 = 4'd13;

    reg [3:0]  state = S_START;
    reg [1:0]  lives = 2'd3;
    reg s1_start = 1'b0, s2_start = 1'b0, s3_start = 1'b0;

    //used to time the messages and countdowns
    reg [24:0] ph_tick = 0;
    reg [2:0]  ph_sec  = 0;
    wire ph_wrap = (ph_tick == TICKS_PER_SEC - 1);
    wire [26:0] ph_total = ph_sec * TICKS_PER_SEC + ph_tick;

    wire s1_done, s1_fail, s2_done, s2_fail, s3_done, s3_fail;

    //one timer for all three stages
    wire [3:0] t_m1, t_m0, t_s1, t_s0;
    wire running  = ((state >= S_STAGE1) && (state <= S_STAGE3)) || (state == S_CAUGHT) ||(state == S_READY3) || (state == S_COUNT3);
    wire new_game = (state == S_INSTR) && btn_submit;
    wire restart  = (state == S_WIN || state == S_LOSE) && btn_submit;
    game_timer #(.TICKS(TICKS_PER_SEC)) u_timer (.clk(clk25), .clear(new_game || restart), .run(running),
        .sec_ones(t_s0), .sec_tens(t_s1), .min_ones(t_m0), .min_tens(t_m1));
    seg7_display u_seg (clk25, t_s0, t_s1, t_m0, t_m1, seg, dp, an);

    always @(posedge clk25) begin
        s1_start <= 1'b0; s2_start <= 1'b0; s3_start <= 1'b0;
        if (ph_wrap) begin ph_tick <= 0; ph_sec <= ph_sec + 1'b1; end
        else ph_tick <= ph_tick + 1'b1;

        //main state machine
        case (state)
            S_START: if (btn_submit) state <= S_INSTR;

            S_INSTR: if (btn_submit) begin
                lives <= 2'd3; s1_start <= 1'b1; state <= S_STAGE1;
            end

            S_STAGE1:
                if (s1_fail) begin
                    lives <= lives - 1'b1;
                    if (lives == 2'd1) state <= S_LOSE;
                end else if (s1_done) begin
                    state <= S_CORRECT; ph_tick <= 0; ph_sec <= 0;
                end

            S_CORRECT: if (ph_wrap && ph_sec == CORRECT_SECS - 1) begin
                state <= S_READY; ph_tick <= 0; ph_sec <= 0;
            end

            S_READY: if (ph_wrap && ph_sec == READY_SECS - 1) begin
                state <= S_COUNT; ph_tick <= 0; ph_sec <= 0;
            end

            S_COUNT: if (ph_wrap && ph_sec == 3'd2) begin
                state <= S_STAGE2; s2_start <= 1'b1;
            end

            S_STAGE2:
                if (s2_fail) begin
                    lives <= lives - 1'b1;
                    if (lives == 2'd1) state <= S_LOSE;
                end else if (s2_done) begin
                    state <= S_S2DONE; ph_tick <= 0; ph_sec <= 0;
                end

            S_S2DONE: if (ph_total == S2_DONE_TICKS - 1) begin
                state <= S_READY3; ph_tick <= 0; ph_sec <= 0;
            end

            S_READY3: if (ph_total == READY3_TICKS - 1) begin
                state <= S_COUNT3; ph_tick <= 0; ph_sec <= 0;
            end

            S_COUNT3: if (ph_wrap && ph_sec == 3'd2) begin
                state <= S_STAGE3; s3_start <= 1'b1;
            end

            S_STAGE3:
                if (s3_fail) begin
                    if (S3_FAIL_COSTS_LIFE) lives <= lives - 1'b1;
                    if (S3_FAIL_COSTS_LIFE && lives == 2'd1) state <= S_LOSE;
                    else begin state <= S_CAUGHT; ph_tick <= 0; ph_sec <= 0; end
                end else if (s3_done) state <= S_WIN;

            S_CAUGHT: if (ph_wrap && ph_sec == CAUGHT_SECS - 1) begin
                state <= S_STAGE1; s1_start <= 1'b1;
            end

            S_WIN, S_LOSE: if (btn_submit) begin
                lives <= 2'd3; state <= S_START;
            end

            default: state <= S_START;
        endcase
    end
    //one LED for each life left
    assign led = {lives >= 2'd3, lives >= 2'd2, lives >= 2'd1};

    //which stage is on screen right now
    wire s1_view = (state >= S_STAGE1) && (state <= S_COUNT);
    wire s2_view = (state == S_STAGE2) || (state == S_S2DONE) || (state == S_READY3) || (state == S_COUNT3);
    wire solved1 = (state >= S_CORRECT) && (state <= S_COUNT);

    wire [4:0] s1_target, s1_entered; wire [2:0] s1_count; wire s1_wrong;
    stage1_logic #(.ERROR_TICKS(TICKS_PER_SEC)) u_stage1 (.clk(clk25), .start(s1_start), .active(state == S_STAGE1),
        .zero_pulse(btn0), .one_pulse(btn1), .clear_pulse(btn_clear), .submit_pulse(btn_submit),
        .target_code(s1_target), .entered_code(s1_entered), .bit_count(s1_count), .wrong(s1_wrong),
        .done(s1_done), .fail(s1_fail));

    wire [11:0] s1_rgb; wire s1_art, s1_ch_en; wire [2:0] s1_frame; wire [9:0] s1_cx, s1_cy; wire [12:0] s1_inv;
    stage1_screen u_screen1 (.x(hc), .y(vc), .solved(solved1), .wrong(s1_wrong), .target_code(s1_target),
        .entered_code(s1_entered), .bit_count(s1_count), .color(s1_rgb), .art(s1_art),
        .ch_en(s1_ch_en), .ch_frame(s1_frame), .ch_x(s1_cx), .ch_y(s1_cy), .ch_inv(s1_inv));

    wire [9:0]  art_col = hc - 10'd37, art_row = vc - 10'd76;
    wire [11:0] art_rgb;
    cell_art_rom u_art (.clk(clk25), .row(art_row[7:0]), .col(art_col[7:0]), .pix(art_rgb));

    wire [11:0] s2_rgb; wire s2_ch_en, s2_flip; wire [2:0] s2_frame; wire [9:0] s2_cx, s2_cy; wire [12:0] s2_inv;
    stage2 #(.ALERT_TICKS(S2_ALERT_SECS * TICKS_PER_SEC), .BOOT_TICKS(S2_BOOT_TICKS),
             .MOVE_DIV(S2_MOVE_DIV), .GUARD_DIV(S2_GUARD_DIV), .GUARD_DEC(S2_GUARD_DEC)) u_stage2 (
        .clk100(clk), .clk(clk25), .start(s2_start), .active(s2_view), .celebrate(state != S_STAGE2),
        .vauxp6(vauxp6), .vauxn6(vauxn6), .vauxp14(vauxp14), .vauxn14(vauxn14),
        .x(hc), .y(vc), .rgb(s2_rgb), .done(s2_done), .fail(s2_fail),
        .ch_en(s2_ch_en), .ch_frame(s2_frame), .ch_x(s2_cx), .ch_y(s2_cy), .ch_inv(s2_inv), .ch_flip(s2_flip));

    wire frame_tick = (hc == 10'd0) && (vc == 10'd490);
    wire [11:0] s3_rgb; wire s3_ch_en; wire [2:0] s3_frame; wire [9:0] s3_cx, s3_cy; wire [12:0] s3_inv;
    stage3 #(.PAUSE_TICKS(S3_PAUSE_TICKS)) u_stage3 (.clk(clk25), .start(s3_start),
        .btn_submit(btn_submit), .frame_tick(frame_tick), .x(hc), .y(vc), .rgb(s3_rgb),
        .done(s3_done), .fail(s3_fail), .ch_en(s3_ch_en), .ch_frame(s3_frame),
        .ch_x(s3_cx), .ch_y(s3_cy), .ch_inv(s3_inv));

    wire [11:0] st_rgb; wire st_ch_en, st_over; wire [2:0] st_frame; wire [9:0] st_cx, st_cy; wire [12:0] st_inv;
    //menu and end screens
    scene_start u_st (.x(hc), .y(vc), .rgb(st_rgb), .ch_en(st_ch_en), .ch_frame(st_frame),
        .ch_x(st_cx), .ch_y(st_cy), .ch_inv(st_inv), .over(st_over));
    wire [11:0] in_rgb; wire in_ch_en, in_over; wire [2:0] in_frame; wire [9:0] in_cx, in_cy; wire [12:0] in_inv;
    scene_instr u_in (.x(hc), .y(vc), .anim(frames[4]), .rgb(in_rgb), .ch_en(in_ch_en), .ch_frame(in_frame),
        .ch_x(in_cx), .ch_y(in_cy), .ch_inv(in_inv), .over(in_over));
    wire [11:0] win_rgb; wire win_ch_en, win_over; wire [2:0] win_frame; wire [9:0] win_cx, win_cy; wire [12:0] win_inv;
    scene_escaped u_win (.x(hc), .y(vc), .d_m1(t_m1), .d_m0(t_m0), .d_s1(t_s1), .d_s0(t_s0), .lives(lives), .rgb(win_rgb), .ch_en(win_ch_en), .ch_frame(win_frame),
        .ch_x(win_cx), .ch_y(win_cy), .ch_inv(win_inv), .over(win_over));
    wire [11:0] lose_rgb; wire lose_ch_en, lose_over; wire [2:0] lose_frame; wire [9:0] lose_cx, lose_cy; wire [12:0] lose_inv;
    scene_gameover u_lose (.x(hc), .y(vc), .d_m1(t_m1), .d_m0(t_m0), .d_s1(t_s1), .d_s0(t_s0), .rgb(lose_rgb), .ch_en(lose_ch_en), .ch_frame(lose_frame),
        .ch_x(lose_cx), .ch_y(lose_cy), .ch_inv(lose_inv), .over(lose_over));

    //same header on every screen, only the title changes
    wire scene_view = (state == S_START) || (state == S_INSTR) || (state == S_WIN) || (state == S_LOSE);
    wire [2:0] stage_no = (state == S_START) ? 3'd4 : (state == S_INSTR) ? 3'd5 :
                          (state == S_LOSE)  ? 3'd6 : (state == S_WIN)   ? 3'd7 :
                          (state == S_STAGE3 || state == S_CAUGHT) ? 3'd3 : s2_view ? 3'd2 : 3'd1;
    // start and instructions screens show full lives and 00:00
    wire        hdr_fresh = (state == S_START) || (state == S_INSTR);
    wire [1:0]  hdr_lives = hdr_fresh ? 2'd3 : lives;
    wire [3:0]  hdr_m1 = hdr_fresh ? 4'd0 : t_m1, hdr_m0 = hdr_fresh ? 4'd0 : t_m0,
                hdr_s1 = hdr_fresh ? 4'd0 : t_s1, hdr_s0 = hdr_fresh ? 4'd0 : t_s0;
    wire hud_on; wire [11:0] hud_rgb;
    stage_header u_header (.x(hc), .y(vc), .stage(stage_no), .lives(hdr_lives),
        .min_tens(hdr_m1), .min_ones(hdr_m0), .sec_tens(hdr_s1), .sec_ones(hdr_s0), .on(hud_on), .rgb(hud_rgb));

    wire [2:0] msg = (state == S_CORRECT) ? 3'd1 : (state == S_READY)  ? 3'd2 :
                     (state == S_S2DONE)  ? 3'd3 : (state == S_COUNT)  ? 3'd4 :
                     (state == S_READY3)  ? 3'd5 : (state == S_COUNT3) ? 3'd6 : 3'd0;
    wire msg_on; wire [11:0] msg_rgb;
    msg_overlay u_msg (.x(hc), .y(vc), .msg(msg), .digit(2'd3 - ph_sec[1:0]), .on(msg_on), .rgb(msg_rgb));

    //pick what goes on screen for the current state
    reg [11:0] bg; reg art; reg over; reg ch_en; reg [2:0] ch_frame; reg [9:0] ch_x, ch_y; reg [12:0] ch_inv;
    always @* begin
        art = 1'b0;
        case (state)
        //draw prisoner sprite here
            S_START: {bg, over, ch_en, ch_frame, ch_x, ch_y, ch_inv} = {st_rgb,   st_over,   st_ch_en,   st_frame,   st_cx,   st_cy,   st_inv};
            S_INSTR: {bg, over, ch_en, ch_frame, ch_x, ch_y, ch_inv} = {in_rgb,   in_over,   in_ch_en,   in_frame,   in_cx,   in_cy,   in_inv};
            S_WIN:   {bg, over, ch_en, ch_frame, ch_x, ch_y, ch_inv} = {win_rgb,  win_over,  win_ch_en,  win_frame,  win_cx,  win_cy,  win_inv};
            S_LOSE:  {bg, over, ch_en, ch_frame, ch_x, ch_y, ch_inv} = {lose_rgb, lose_over, lose_ch_en, lose_frame, lose_cx, lose_cy, lose_inv};
            default: begin
                art = s1_view && s1_art;
                if (s1_view)      {bg, ch_en, ch_frame, ch_x, ch_y, ch_inv} = {s1_rgb, s1_ch_en, s1_frame, s1_cx, s1_cy, s1_inv};
                else if (s2_view) {bg, ch_en, ch_frame, ch_x, ch_y, ch_inv} = {s2_rgb, s2_ch_en, s2_frame, s2_cx, s2_cy, s2_inv};
                else              {bg, ch_en, ch_frame, ch_x, ch_y, ch_inv} = {s3_rgb, s3_ch_en, s3_frame, s3_cx, s3_cy, s3_inv};
                over = 1'b0;
                if (hud_on) begin bg = hud_rgb; over = 1'b1; art = 1'b0; end
                if (msg_on) begin bg = msg_rgb; over = 1'b1; art = 1'b0; end
            end
        endcase
        //header on the menu and end screens too
        if (scene_view && hud_on) begin bg = hud_rgb; over = 1'b1; end
    end

    //work out which sprite pixel we are on
    wire [9:0]  dx = hc - ch_x, dy = vc - ch_y;
    wire [22:0] mx = dx * ch_inv, my = dy * ch_inv;
    wire ch_flip = s2_view && s2_flip;
    wire [11:0] spr_rgb; wire spr_clear;
    sprite_rom u_char (.clk(clk25), .frame(ch_frame), .x(ch_flip ? ~mx[16:12] : mx[16:12]), .y(my[16:12]),
                       .rgb(spr_rgb), .transparent(spr_clear));

    //sprite ROM takes one clock, so delay everything else to line up
    reg [11:0] bg_q = 0, rgb_r = 0;
    reg show_q = 1'b0, art_q = 1'b0, active_q = 1'b0;
    reg hs_q = 1'b1, vs_q = 1'b1, hs_r = 1'b1, vs_r = 1'b1;
    always @(posedge clk25) begin
        bg_q     <= bg;
        show_q   <= ch_en & ~over;
        art_q    <= art;
        active_q <= active;
        hs_q     <= ~((hc >= 10'd656) && (hc < 10'd752));
        vs_q     <= ~((vc >= 10'd490) && (vc < 10'd492));

        rgb_r <= !active_q ? 12'h000 : (show_q && !spr_clear) ? spr_rgb : art_q ? art_rgb : bg_q;
        hs_r  <= hs_q;
        vs_r  <= vs_q;
    end
    assign {vgaRed, vgaGreen, vgaBlue} = rgb_r;
    assign Hsync = hs_r;
    assign Vsync = vs_r;
endmodule
