`timescale 1ns / 1ps
// stage 3 picture
module stage3_screen(
    input wire clk,
    input wire [9:0] x,
    input wire [9:0] y,
    input wire [2:0] state,
    input wire last_hit,
    input wire active,
    input wire entering,
    input wire [7:0] enter_frames,
    input wire lost,
    input wire [8:0] marker_x,
    input wire [8:0] zone_start,
    input wire [8:0] zone_end,
    input wire [1:0] hit_count,
    input wire [1:0] miss_count,
    output wire [11:0] color,
    output wire ch_en,
    output wire [2:0] ch_frame,
    output wire [9:0] ch_x,
    output wire [9:0] ch_y,
    output wire [12:0] ch_inv
);
    localparam PAUSE = 3'd5;

    wire sc_idle = !active && !entering && !lost;
    wire sc_enter = entering;
    wire sc_play = active;
    wire sc_lost = lost && !active && !entering;
    wire sc_tunnel = sc_idle || sc_enter || sc_play;
    wire pause_hit = active && (state == PAUSE) && last_hit;
    wire pause_miss = active && (state == PAUSE) && !last_hit;

    reg [23:0] anim = 0;
    always @(posedge clk)
        anim <= anim + 1'b1;
    wire swing = anim[21];

    wire [7:0] hit_ch = 8'd48 + hit_count;
    wire [7:0] miss_ch = 8'd48 + miss_count;

    wire [1:0] digs = sc_play || sc_lost ? hit_count : 2'd0;
    wire [9:0] face = sc_lost ? 10'd400 : (10'd200 + digs * 10'd100);
    wire [9:0] face_end = face + 10'd12;

    wire exit_t_on; wire [7:0] exit_t_ch; wire [2:0] exit_t_row; wire [2:0] exit_t_col;
    text_line #(555, 162, 5, 2) exit_t (x, y, "EXIT>", exit_t_on, exit_t_ch, exit_t_row, exit_t_col);
    wire prog_t_on; wire [7:0] prog_t_ch; wire [2:0] prog_t_row; wire [2:0] prog_t_col;
    text_line #(148, 250, 16, 2) prog_t (x, y, "TUNNEL PROGRESS:", prog_t_on, prog_t_ch, prog_t_row, prog_t_col);
    wire pct_t_on; wire [7:0] pct_t_ch; wire [2:0] pct_t_row; wire [2:0] pct_t_col;
    text_line #(462, 250, 4, 2) pct_t (x, y, (digs == 0) ? "  0%" : (digs == 1) ? " 33%" : (digs == 2) ? " 66%" : "100%", pct_t_on, pct_t_ch, pct_t_row, pct_t_col);
    wire enter1_t_on; wire [7:0] enter1_t_ch; wire [2:0] enter1_t_row; wire [2:0] enter1_t_col;
    text_line #(230, 300, 10, 3) enter1_t (x, y, "GET READY!", enter1_t_on, enter1_t_ch, enter1_t_row, enter1_t_col);
    wire enter2_t_on; wire [7:0] enter2_t_ch; wire [2:0] enter2_t_row; wire [2:0] enter2_t_col;
    text_line #(158, 344, 27, 2) enter2_t (x, y, "CRAWLING TO THE DIG SITE...", enter2_t_on, enter2_t_ch, enter2_t_row, enter2_t_col);
    wire play1_t_on; wire [7:0] play1_t_ch; wire [2:0] play1_t_row; wire [2:0] play1_t_col;
    text_line #(194, 286, 14, 3) play1_t (x, y, "DIG THE TUNNEL", play1_t_on, play1_t_ch, play1_t_row, play1_t_col);
    wire play3_t_on; wire [7:0] play3_t_ch; wire [2:0] play3_t_row; wire [2:0] play3_t_col;
    text_line #(188, 386, 22, 2) play3_t (x, y, {"DIGS: ", hit_ch, "/3    MISSES: ", miss_ch}, play3_t_on, play3_t_ch, play3_t_row, play3_t_col);
    wire hit_t_on; wire [7:0] hit_t_ch; wire [2:0] hit_t_row; wire [2:0] hit_t_col;
    text_line #(236, 412, 14, 2) hit_t (x, y, "HIT! SPEED UP!", hit_t_on, hit_t_ch, hit_t_row, hit_t_col);
    wire miss_t_on; wire [7:0] miss_t_ch; wire [2:0] miss_t_row; wire [2:0] miss_t_col;
    text_line #(236, 412, 14, 2) miss_t (x, y, "MISS! CAREFUL!", miss_t_on, miss_t_ch, miss_t_row, miss_t_col);
    wire lost1_t_on; wire [7:0] lost1_t_ch; wire [2:0] lost1_t_row; wire [2:0] lost1_t_col;
    text_line #(236, 300, 7, 4) lost1_t (x, y, "CAUGHT!", lost1_t_on, lost1_t_ch, lost1_t_row, lost1_t_col);
    wire lost2_t_on; wire [7:0] lost2_t_ch; wire [2:0] lost2_t_row; wire [2:0] lost2_t_col;
    text_line #(212, 346, 18, 2) lost2_t (x, y, "THE POLICE GOT YOU", lost2_t_on, lost2_t_ch, lost2_t_row, lost2_t_col);
    wire lost3_t_on; wire [7:0] lost3_t_ch; wire [2:0] lost3_t_row; wire [2:0] lost3_t_col;
    text_line #(230, 384, 15, 2) lost3_t (x, y, "BACK TO STAGE 1", lost3_t_on, lost3_t_ch, lost3_t_row, lost3_t_col);
    wire lost4_t_on; wire [7:0] lost4_t_ch; wire [2:0] lost4_t_row; wire [2:0] lost4_t_col;
    text_line #(188, 408, 22, 2) lost4_t (x, y, {"DIGS: ", hit_ch, "/3    MISSES: ", miss_ch}, lost4_t_on, lost4_t_ch, lost4_t_row, lost4_t_col);

    reg txt_on;
    reg [7:0] txt_ch;
    reg [2:0] txt_row, txt_col;
    reg [4:0] txt_color;
    always @(*) begin
        txt_on = 0; txt_ch = 8'd32; txt_row = 0; txt_col = 0; txt_color = 0;
        if (exit_t_on) begin txt_on = 1; txt_ch = exit_t_ch; txt_row = exit_t_row; txt_col = exit_t_col; txt_color = 5'd29; end
        else if (prog_t_on) begin txt_on = 1; txt_ch = prog_t_ch; txt_row = prog_t_row; txt_col = prog_t_col; txt_color = 5'd29; end
        else if (pct_t_on) begin txt_on = 1; txt_ch = pct_t_ch; txt_row = pct_t_row; txt_col = pct_t_col; txt_color = 5'd29; end
        else if ((sc_enter) && enter1_t_on) begin txt_on = 1; txt_ch = enter1_t_ch; txt_row = enter1_t_row; txt_col = enter1_t_col; txt_color = 5'd28; end
        else if ((sc_enter) && enter2_t_on) begin txt_on = 1; txt_ch = enter2_t_ch; txt_row = enter2_t_row; txt_col = enter2_t_col; txt_color = 5'd10; end
        else if ((sc_play) && play1_t_on) begin txt_on = 1; txt_ch = play1_t_ch; txt_row = play1_t_row; txt_col = play1_t_col; txt_color = 5'd28; end
        else if ((sc_play) && play3_t_on) begin txt_on = 1; txt_ch = play3_t_ch; txt_row = play3_t_row; txt_col = play3_t_col; txt_color = 5'd10; end
        else if ((pause_hit) && hit_t_on) begin txt_on = 1; txt_ch = hit_t_ch; txt_row = hit_t_row; txt_col = hit_t_col; txt_color = 5'd27; end
        else if ((pause_miss) && miss_t_on) begin txt_on = 1; txt_ch = miss_t_ch; txt_row = miss_t_row; txt_col = miss_t_col; txt_color = 5'd24; end
        else if ((sc_lost) && lost1_t_on) begin txt_on = 1; txt_ch = lost1_t_ch; txt_row = lost1_t_row; txt_col = lost1_t_col; txt_color = 5'd23; end
        else if ((sc_lost) && lost2_t_on) begin txt_on = 1; txt_ch = lost2_t_ch; txt_row = lost2_t_row; txt_col = lost2_t_col; txt_color = 5'd10; end
        else if ((sc_lost) && lost3_t_on) begin txt_on = 1; txt_ch = lost3_t_ch; txt_row = lost3_t_row; txt_col = lost3_t_col; txt_color = 5'd19; end
        else if ((sc_lost) && lost4_t_on) begin txt_on = 1; txt_ch = lost4_t_ch; txt_row = lost4_t_row; txt_col = lost4_t_col; txt_color = 5'd9; end
    end
    wire [4:0] font_bits;
    font_rom font (.ch(txt_ch[6:0]), .row(txt_row), .bits(font_bits));
    wire txt_px = txt_on && (txt_col < 5) && font_bits[3'd4 - txt_col];

    wire dig_frame = pause_hit ? 1'b1 : swing;
    reg [9:0] man_x, man_y;
    reg [2:0] man_frame;
    reg man_show;
    wire [7:0] walk_f = enter_frames - 8'd50;
    always @(*) begin
        man_x = 50; man_y = 48; man_frame = 0; man_show = 0;
        if (sc_idle) man_show = 1;
        if (sc_enter) begin
            man_show = 1;
            if (enter_frames < 50) man_y = 10'd48 + ((enter_frames * 11) >> 2);
            else begin
                man_x = 10'd50 + walk_f - (walk_f >> 4);
                man_y = 184;
                man_frame = enter_frames[2] ? 3'd2 : 3'd1;
            end
        end
        if (sc_play) begin man_show = 1; man_x = face - 10'd50; man_y = 184; man_frame = dig_frame ? 3'd6 : 3'd3; end
        if (sc_lost) begin man_show = 1; man_x = 340; man_y = 184; man_frame = 4; end
    end
    assign ch_en    = man_show && (x >= man_x) && (x < man_x + 10'd48) && (y >= man_y) && (y < man_y + 10'd48);
    assign ch_frame = man_frame;
    assign ch_x     = man_x;
    assign ch_y     = man_y;
    assign ch_inv   = 13'd2731;

    wire pick_box = (x >= 518) && (x < 534) && (y >= 250) && (y < 266);
    wire [9:0] pick_x = x - 10'd518, pick_y = y - 10'd251;
    wire [3:0] pick_idx;
    wire [11:0] pick_rgb;
    icon_rom pick_rom (.id(3'd4), .sx(pick_x[4:0]), .sy(pick_y[4:0]), .idx(pick_idx));
    sprite_palette pick_pal (.idx(pick_idx), .rgb(pick_rgb));

    wire [5:0] speck = (x * 10'd13) ^ (y * 10'd57);
    wire [8:0] star = (x * 10'd13) ^ (y * 10'd57);
    wire [3:0] peb_cell = ((x >> 4) * 4'd7) ^ ((y >> 4) * 4'd13);
    wire [2:0] jag = (x >> 2) ^ (x >> 4);
    wire [3:0] grass_h = (x * 10'd7) ^ (y * 10'd29);
    wire [3:0] lx16 = x[3:0];
    wire [3:0] ly16 = y[3:0];

    function [4:0] stone_h;
        input [3:0] lx;
        input [3:0] ly;
        begin
            stone_h = 5'd8;
            if (lx < 4 && ly < 4 && ly > 0 && lx > 0) stone_h = 5'd9;
            if (lx == 0 || lx == 15 || ly == 0 || ly == 11) stone_h = 5'd7;
            if ((lx == 0 || lx == 15) && (ly == 0 || ly == 11)) stone_h = 5'd13;
        end
    endfunction
    function [4:0] stone_v;
        input [3:0] lx;
        input [3:0] ly;
        begin
            stone_v = 5'd8;
            if (lx < 4 && ly < 4 && ly > 0 && lx > 0) stone_v = 5'd9;
            if (lx == 0 || lx == 11 || ly == 0 || ly == 15) stone_v = 5'd7;
            if ((lx == 0 || lx == 11) && (ly == 0 || ly == 15)) stone_v = 5'd13;
        end
    endfunction

    wire [9:0] pol_ox = (x >= 288) ? 10'd288 : 10'd236;
    wire [9:0] pol_lx = x - pol_ox;
    wire [9:0] pol_ly = y - 10'd184;
    wire pol_hat   = (pol_ly < 9 && pol_lx >= 8 && pol_lx < 40) || (pol_ly >= 6 && pol_ly < 9 && pol_lx >= 5 && pol_lx < 43);
    wire pol_head  = (pol_ly >= 9 && pol_ly < 21 && pol_lx >= 15 && pol_lx < 33);
    wire pol_body  = (pol_ly >= 21 && pol_ly < 39 && pol_lx >= 11 && pol_lx < 37);
    wire pol_arm   = (pol_ly >= 24 && pol_ly < 29 && pol_lx >= 37 && pol_lx < 48);
    wire pol_badge = (pol_ly >= 24 && pol_ly < 29 && pol_lx >= 17 && pol_lx < 21);
    wire pol_belt  = (pol_ly >= 33 && pol_ly < 35 && pol_lx >= 11 && pol_lx < 37);
    wire pol_legs  = (pol_ly >= 39 && pol_ly < 48 && ((pol_lx >= 14 && pol_lx < 21) || (pol_lx >= 27 && pol_lx < 34)));
    wire pol_siren = ((x >= 255 && x < 265) || (x >= 307 && x < 317)) && (y >= 173 && y < 183);

    wire tun_open = (x >= 100 && x < face && y >= 144 && y < 232);
    wire shaft_open = (x >= 44 && x < 100 && y >= 40 && y < 232);
    wire [9:0] rub_sum = (x >> 4) * 10'd5 + (y >> 3) * 10'd3;
    wire [9:0] seg_off = x - 10'd348;
    wire [3:0] seg_k = seg_off / 12;
    wire seg_on = (x >= 348) && (x < 456) && (seg_off - seg_k * 12 < 10) && (y >= 251) && (y < 265);
    wire [9:0] zx = 10'd80 + zone_start + (zone_start >> 1);
    wire [9:0] ze = 10'd80 + zone_end + (zone_end >> 1);   // bar ends exactly where the hit zone ends
    wire [9:0] mx = 10'd80 + marker_x + (marker_x >> 1);

    reg [4:0] idx;
    always @(*) begin
        idx = 0;
        begin
            if ((x >= 0 && x < 640 && y >= 40 && y < 272)) idx = 5'd14;
            if ((x >= 0 && x < 640 && y >= 40 && y < 272) && speck == 5) idx = 5'd15;
            if ((x >= 0 && x < 640 && y >= 40 && y < 272) && (speck == 9 || speck == 33)) idx = 5'd13;
            if ((x >= 0 && x < 640 && y >= 40 && y < 272) && peb_cell == 3 && lx16 >= 4 && lx16 < 12 && ly16 >= 6 && ly16 < 11) idx = 5'd13;
            if ((x >= 0 && x < 640 && y >= 40 && y < 272) && peb_cell == 3 && lx16 >= 4 && lx16 < 12 && ly16 >= 6 && ly16 < 11 && ly16 == 6) idx = 5'd16;
            if (shaft_open || tun_open) idx = 5'd12;
            if (tun_open && y < 10'd144 + jag * 2) idx = 5'd11;
            if ((shaft_open || tun_open) && y >= 10'd226 - jag) idx = 5'd11;
            if ((x >= 548 && x < 620 && y >= 40 && y < 120)) idx = 5'd5;
            if ((x >= 548 && x < 620 && y >= 40 && y < 64)) idx = 5'd6;
            if ((x >= 556 && x < 590 && y >= 52 && y < 60) || (x >= 564 && x < 584 && y >= 46 && y < 52)) idx = 5'd10;
            if ((x >= 548 && x < 620 && y >= 96 && y < 120) && y >= 10'd104 - ((x >> 3) & 3) * 2) idx = 5'd26;
            if ((x >= 548 && x < 620 && y >= 112 && y < 120)) idx = 5'd25;
            if ((x >= 548 && x < 620 && y >= 120 && y < 232)) idx = 5'd12;
            if ((x >= 548 && x < 620 && y >= 120 && y < 232) && y >= 10'd226 - jag) idx = 5'd11;
            if ((x >= 536 && x < 632 && y >= 40 && y < 52)) idx = 5'd26;
            if ((x >= 536 && x < 632 && y >= 40 && y < 44)) idx = 5'd27;
            if ((x >= 536 && x < 632 && y >= 52 && y < 56) && x[2] == 0) idx = 5'd25;
            if ((x >= 54 && x < 58 && y >= 40 && y < 232) || (x >= 86 && x < 90 && y >= 40 && y < 232)) idx = 5'd31;
            if ((x >= 54 && x < 55 && y >= 40 && y < 232) || (x >= 86 && x < 87 && y >= 40 && y < 232)) idx = 5'd16;
            if ((x >= 58 && x < 86 && y >= 40 && y < 232) && ((y - 10'd40) & 15) < 3) idx = 5'd31;
            if ((x >= 32 && x < 44 && y >= 40 && y < 244)) idx = stone_v(x - 32, ly16);
            if ((x >= 100 && x < 112 && y >= 40 && y < 144)) idx = stone_v(x - 100, ly16);
            if ((x >= 100 && x < face_end && y >= 132 && y < 144)) idx = stone_h(lx16, y - 132);
            if ((x >= 32 && x < face_end && y >= 232 && y < 244)) idx = stone_h(lx16, y - 232);
            if ((x >= 536 && x < 548 && y >= 56 && y < 244)) idx = stone_v(x - 536, ly16);
            if ((x >= 620 && x < 632 && y >= 56 && y < 244)) idx = stone_v(x - 620, ly16);
            if ((x >= face && x < face + 6 && y >= 144 && y < 232) && y[2] == 0) idx = 5'd13;
            if ((x >= face && x < face + 3 && y >= 144 && y < 232) && y[2] == 1) idx = 5'd16;
            if ((x >= 552 && x < 616 && y >= 158 && y < 182)) idx = 5'd16;
            if ((x >= 554 && x < 614 && y >= 160 && y < 180)) idx = 5'd31;
            if ((x >= 582 && x < 586 && y >= 182 && y < 196)) idx = 5'd31;
            if ((x >= 138 && x < 542 && y >= 246 && y < 270)) idx = 5'd11;
            if ((x >= 140 && x < 540 && y >= 248 && y < 268)) idx = 5'd1;
            if (seg_on) idx = (seg_k < digs * 3) ? 5'd28 : 5'd7;
            if (sc_lost && (((x >= 236 && x < 284) && (y >= 184 && y < 232)) || ((x >= 288 && x < 336) && (y >= 184 && y < 232)))) begin
                if (pol_hat)   idx = 5'd1;
                if (pol_head)  idx = 5'd21;
                if (pol_body)  idx = 5'd4;
                if (pol_arm)   idx = 5'd4;
                if (pol_badge) idx = 5'd28;
                if (pol_belt)  idx = 5'd1;
                if (pol_legs)  idx = 5'd3;
            end
            if (sc_lost && pol_siren) idx = anim[22] ? 5'd23 : 5'd30;
            if (sc_play && dig_frame && (x >= face + 2 && x < face + 2 + 4 && y >= 196 && y < 200)) idx = 5'd16;
            if (sc_play && dig_frame && (x >= face - 6 && x < face - 6 + 4 && y >= 186 && y < 190)) idx = 5'd16;
            if (sc_play && dig_frame && (x >= face + 8 && x < face + 8 + 4 && y >= 210 && y < 214)) idx = 5'd16;
            if (sc_play && dig_frame && (x >= face - 2 && x < face - 2 + 4 && y >= 176 && y < 180)) idx = 5'd16;
            if (!sc_lost && (x >= 0 && x < 640 && y >= 272 && y < 276)) idx = 5'd8;
            if (!sc_lost && (x >= 0 && x < 640 && y >= 276 && y < 480)) idx = 5'd2;
            if (sc_lost && (x >= 0 && x < 640 && y >= 272 && y < 480)) idx = 5'd1;
            if (sc_play) begin
                if ((x >= 76 && x < 564 && y >= 342 && y < 374)) idx = 5'd9;
                if ((x >= 78 && x < 562 && y >= 344 && y < 372)) idx = 5'd1;
                if ((x >= zx && x < ze && y >= 346 && y < 370)) idx = 5'd26;
                if ((x >= zx && x < ze && y >= 346 && y < 349)) idx = 5'd27;
                if ((x >= mx - 1 && x < mx + 7 && y >= 338 && y < 378)) idx = 5'd1;
                if ((x >= mx && x < mx + 6 && y >= 339 && y < 377)) idx = 5'd23;
                if ((x >= mx + 2 && x < mx + 4 && y >= 339 && y < 377)) idx = 5'd24;
            end
            if (sc_lost) begin
                if ((x >= 120 && x < 520 && y >= 286 && y < 434)) idx = 5'd23;
                if ((x >= 123 && x < 517 && y >= 289 && y < 431)) idx = 5'd18;
                if ((x >= 124 && x < 516 && y >= 290 && y < 430)) idx = 5'd1;
                if ((x >= 160 && x < 480 && y >= 370 && y < 372)) idx = 5'd22;
            end
        end
        if (txt_px) idx = txt_color;
    end

    function [11:0] stage_colour;
        input [4:0] i;
        case (i)
            5'd0: stage_colour = 12'h000;
            5'd1: stage_colour = 12'h112;
            5'd2: stage_colour = 12'h123;
            5'd3: stage_colour = 12'h235;
            5'd4: stage_colour = 12'h347;
            5'd5: stage_colour = 12'h6AD;
            5'd6: stage_colour = 12'h9CF;
            5'd7: stage_colour = 12'h445;
            5'd8: stage_colour = 12'h667;
            5'd9: stage_colour = 12'h99A;
            5'd10: stage_colour = 12'hFFF;
            5'd11: stage_colour = 12'h321;
            5'd12: stage_colour = 12'h432;
            5'd13: stage_colour = 12'h643;
            5'd14: stage_colour = 12'h854;
            5'd15: stage_colour = 12'hA75;
            5'd16: stage_colour = 12'hC96;
            5'd17: stage_colour = 12'hC50;
            5'd18: stage_colour = 12'hF81;
            5'd19: stage_colour = 12'hFB5;
            5'd20: stage_colour = 12'hB75;
            5'd21: stage_colour = 12'hFCA;
            5'd22: stage_colour = 12'h811;
            5'd23: stage_colour = 12'hE33;
            5'd24: stage_colour = 12'hF66;
            5'd25: stage_colour = 12'h262;
            5'd26: stage_colour = 12'h4A3;
            5'd27: stage_colour = 12'h8E6;
            5'd28: stage_colour = 12'hFD3;
            5'd29: stage_colour = 12'hFFD;
            5'd30: stage_colour = 12'h4DE;
            5'd31: stage_colour = 12'hA63;
            default: stage_colour = 12'h000;
        endcase
    endfunction
    assign color = (pick_box && pick_idx != 4'd0 && !txt_px) ? pick_rgb : stage_colour(idx);
endmodule
