//start screen
module scene_start(input [9:0] x, input [9:0] y,
    output reg [11:0] rgb, output reg ch_en, output reg [2:0] ch_frame,
    output reg [9:0] ch_x, output reg [9:0] ch_y, output reg [12:0] ch_inv,
    output wire over);
  function in_rr;
    input [9:0] px, py, x0, y0, x1, y1, r;
    reg [9:0] cx, cy; reg [19:0] d;
    begin
      if (px < x0 || px > x1 || py < y0 || py > y1) in_rr = 1'b0;
      else begin
        cx = (px < x0 + r) ? (x0 + r - px) : ((px > x1 - r) ? (px - (x1 - r)) : 10'd0);
        cy = (py < y0 + r) ? (y0 + r - py) : ((py > y1 - r) ? (py - (y1 - r)) : 10'd0);
        d  = cx*cx + cy*cy;
        in_rr = (d <= r*r);
      end
    end
  endfunction

  wire h_pix; wire [11:0] h_rgb;
  reg [11:0] base;
  always @* begin
    if (in_rr(x,y,10'd170,10'd431,10'd467,10'd467,10'd3)) base = 12'h36C;
    else if (in_rr(x,y,10'd167,10'd428,10'd470,10'd470,10'd6)) base = 12'h8CF;
    else if (in_rr(x,y,10'd165,10'd426,10'd472,10'd472,10'd8)) base = 12'h113;
    else if (in_rr(x,y,10'd126,10'd311,10'd510,10'd401,10'd0)) base = 12'h225;
    else if (in_rr(x,y,10'd122,10'd307,10'd514,10'd405,10'd0)) base = 12'hEA3;
    else if (in_rr(x,y,10'd120,10'd305,10'd516,10'd407,10'd2)) base = 12'h113;
    else if ((x>=10'd338 && x<=10'd346 && y>=10'd224 && y<=10'd236)) base = 12'hBCD;
    else if ((x>=10'd294 && x<=10'd345 && y>=10'd206 && y<=10'd209)) base = 12'h89B;
    else if ((x>=10'd294 && x<=10'd345 && y>=10'd242 && y<=10'd245)) base = 12'h89B;
    else if ((x>=10'd294 && x<=10'd345 && y>=10'd184 && y<=10'd269 && ((x-10'd294)%8)>=2 && ((x-10'd294)%8)<=4)) base = 12'h89B;
    else if ((x>=10'd294 && x<=10'd345 && y>=10'd184 && y<=10'd269)) base = 12'h113;
    else if ((x>=10'd288 && x<=10'd351 && y>=10'd178 && y<=10'd269)) base = 12'h568;
    else if (in_rr(x,y,10'd63,10'd109,10'd79,10'd117,10'd3)) base = 12'h224;
    else if (in_rr(x,y,10'd60,10'd106,10'd82,10'd120,10'd6)) base = 12'h9AB;
    else if (in_rr(x,y,10'd81,10'd109,10'd97,10'd117,10'd3)) base = 12'h224;
    else if (in_rr(x,y,10'd78,10'd106,10'd100,10'd120,10'd6)) base = 12'h9AB;
    else if (in_rr(x,y,10'd99,10'd109,10'd115,10'd117,10'd3)) base = 12'h224;
    else if (in_rr(x,y,10'd96,10'd106,10'd118,10'd120,10'd6)) base = 12'h9AB;
    else if (in_rr(x,y,10'd525,10'd109,10'd541,10'd117,10'd3)) base = 12'h224;
    else if (in_rr(x,y,10'd522,10'd106,10'd544,10'd120,10'd6)) base = 12'h9AB;
    else if (in_rr(x,y,10'd543,10'd109,10'd559,10'd117,10'd3)) base = 12'h224;
    else if (in_rr(x,y,10'd540,10'd106,10'd562,10'd120,10'd6)) base = 12'h9AB;
    else if (in_rr(x,y,10'd561,10'd109,10'd577,10'd117,10'd3)) base = 12'h224;
    else if (in_rr(x,y,10'd558,10'd106,10'd580,10'd120,10'd6)) base = 12'h9AB;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd0 && y<=10'd43)) base = 12'h113;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd44 && y<=10'd46)) base = 12'h346;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd274 && y<=10'd277)) base = 12'h112;
    else if ((y>=10'd238 && y<10'd274 && ((((y-10'd238)%12)==0) || (((x + (((y-10'd238)/12)%2)*16) % 32)==0)))) base = 12'h234;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd238 && y<=10'd273)) base = 12'h347;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd47 && y<=10'd49)) base = 12'h235;
    else if ((y>=10'd50 && y<10'd238 && (x%24)>=8 && (x%24)<=17)) base = 12'h348;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd50 && y<=10'd237)) base = 12'h124;
    else base = 12'h225;
  end

  reg tb_en, tb_ok; reg [7:0] tb_ch; reg [2:0] tb_gc, tb_gr; reg [11:0] tb_c;
  reg [9:0] tb_lx, tb_ly, tb_cx; reg [7:0] tb_ci; reg [31:0] tb_m1, tb_m2, tb_m3, tb_m4; reg [5:0] tb_gcw, tb_grw;
  localparam [95:0] tb_S0 = {"PRISON BREAK"};
  always @* begin
    tb_en = 0; tb_ok = 0; tb_ch = 0; tb_gc = 0; tb_gr = 0; tb_c = 0;
    tb_lx = 0; tb_ly = 0; tb_cx = 0; tb_ci = 0; tb_m1 = 0; tb_m2 = 0; tb_m3 = 0; tb_m4 = 0; tb_gcw = 0; tb_grw = 0;
    if (x >= 10'd138 && x < 10'd510 && y >= 10'd100 && y < 10'd135) begin
      tb_lx = x - 10'd138; tb_ly = y - 10'd100;
      tb_m1 = tb_lx * 32'd2115; tb_ci = tb_m1[23:16];
      tb_m2 = tb_ci * 32'd31; tb_cx = tb_lx - tb_m2[9:0];
      tb_m3 = tb_cx * 32'd205; tb_gcw = tb_m3[15:10];
      tb_m4 = tb_ly * 32'd205; tb_grw = tb_m4[15:10];
      tb_ok = (tb_gcw < 6'd5) && (tb_grw < 6'd7);
      tb_gc = tb_gcw[2:0]; tb_gr = tb_grw[2:0];
      tb_ch = tb_S0[(32'd11 - tb_ci) * 8 +: 8];
      tb_en = 1'b1;
      tb_c = 12'h320;
    end
  end
  wire [4:0] tb_bits; font_rom u_font_tb(.ch(tb_ch[6:0]), .row(tb_gr), .bits(tb_bits));
  wire tb_pix = tb_en & tb_ok & tb_bits[3'd4 - tb_gc];

  reg ta_en, ta_ok; reg [7:0] ta_ch; reg [2:0] ta_gc, ta_gr; reg [11:0] ta_c;
  reg [9:0] ta_lx, ta_ly, ta_cx; reg [7:0] ta_ci; reg [31:0] ta_m1, ta_m2, ta_m3, ta_m4; reg [5:0] ta_gcw, ta_grw;
  localparam [47:0] ta_S0 = {"LIVES:"};
  localparam [95:0] ta_S1 = {"STAGE: START"};
  localparam [87:0] ta_S2 = {"TIME: 00:00"};
  localparam [95:0] ta_S3 = {"PRISON BREAK"};
  localparam [7:0] ta_S4 = {">"};
  localparam [247:0] ta_S5 = {"STAGE 1: THE CELL (BINARY LOCK)"};
  localparam [247:0] ta_S6 = {"STAGE 2: THE CORRIDOR (STEALTH)"};
  localparam [255:0] ta_S7 = {"STAGE 3: THE TUNNEL (TIMING DIG)"};
  localparam [143:0] ta_S8 = {"GO TO INSTRUCTIONS"};
  always @* begin
    ta_en = 0; ta_ok = 0; ta_ch = 0; ta_gc = 0; ta_gr = 0; ta_c = 0;
    ta_lx = 0; ta_ly = 0; ta_cx = 0; ta_ci = 0; ta_m1 = 0; ta_m2 = 0; ta_m3 = 0; ta_m4 = 0; ta_gcw = 0; ta_grw = 0;
    if (x >= 10'd20 && x < 10'd110 && y >= 10'd15 && y < 10'd29) begin
      ta_lx = x - 10'd20; ta_ly = y - 10'd15;
      ta_m1 = ta_lx * 32'd4370; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd15; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd427; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S0[(32'd5 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hDDE;
    end
    else if (x >= 10'd236 && x < 10'd416 && y >= 10'd15 && y < 10'd29) begin
      ta_lx = x - 10'd236; ta_ly = y - 10'd15;
      ta_m1 = ta_lx * 32'd4370; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd15; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd427; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S1[(32'd11 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEA3;
    end
    else if (x >= 10'd462 && x < 10'd627 && y >= 10'd15 && y < 10'd29) begin
      ta_lx = x - 10'd462; ta_ly = y - 10'd15;
      ta_m1 = ta_lx * 32'd4370; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd15; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd427; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S2[(32'd10 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'h3ED;
    end
    else if (x >= 10'd134 && x < 10'd506 && y >= 10'd96 && y < 10'd131) begin
      ta_lx = x - 10'd134; ta_ly = y - 10'd96;
      ta_m1 = ta_lx * 32'd2115; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd31; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd205; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd205; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S3[(32'd11 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = (ta_ly < 10'd17) ? 12'hFC4 : 12'hE82;
    end
    else if (x >= 10'd134 && x < 10'd145 && y >= 10'd325 && y < 10'd336) begin
      ta_lx = x - 10'd134; ta_ly = y - 10'd325;
      ta_m1 = ta_lx * 32'd5958; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd11; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd569; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd683; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S4[(32'd0 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hFC4;
    end
    else if (x >= 10'd152 && x < 10'd493 && y >= 10'd325 && y < 10'd336) begin
      ta_lx = x - 10'd152; ta_ly = y - 10'd325;
      ta_m1 = ta_lx * 32'd5958; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd11; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd569; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd683; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S5[(32'd30 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEF;
    end
    else if (x >= 10'd152 && x < 10'd493 && y >= 10'd350 && y < 10'd361) begin
      ta_lx = x - 10'd152; ta_ly = y - 10'd350;
      ta_m1 = ta_lx * 32'd5958; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd11; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd569; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd683; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S6[(32'd30 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEF;
    end
    else if (x >= 10'd152 && x < 10'd504 && y >= 10'd375 && y < 10'd386) begin
      ta_lx = x - 10'd152; ta_ly = y - 10'd375;
      ta_m1 = ta_lx * 32'd5958; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd11; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd569; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd683; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S7[(32'd31 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEF;
    end
    else if (x >= 10'd183 && x < 10'd453 && y >= 10'd442 && y < 10'd456) begin
      ta_lx = x - 10'd183; ta_ly = y - 10'd442;
      ta_m1 = ta_lx * 32'd4370; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd15; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd427; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S8[(32'd17 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEC4;
    end
  end
  wire [4:0] ta_bits; font_rom u_font_ta(.ch(ta_ch[6:0]), .row(ta_gr), .bits(ta_bits));
  wire ta_pix = ta_en & ta_ok & ta_bits[3'd4 - ta_gc];

  reg s_en; reg [2:0] s_id; reg [4:0] s_x, s_y; reg [9:0] s_lx, s_ly; reg [31:0] s_m1, s_m2;
  always @* begin
    s_en = 0; s_id = 0; s_x = 0; s_y = 0; s_lx = 0; s_ly = 0; s_m1 = 0; s_m2 = 0;
    if (x >= 10'd388 && x < 10'd436 && y >= 10'd198 && y < 10'd270) begin
      s_lx = x - 10'd388; s_ly = y - 10'd198;
      s_m1 = s_lx * 32'd342; s_m2 = s_ly * 32'd342;
      s_en = 1'b1; s_id = 3'd1; s_x = s_m1[14:10]; s_y = s_m2[14:10];
    end
  end
  wire [3:0] s_idx; wire [11:0] s_rgb;
  icon_rom u_spr(.id(s_id), .sx(s_x), .sy(s_y), .idx(s_idx));
  sprite_palette u_pal(.idx(s_idx), .rgb(s_rgb));
  wire s_pix = s_en & (s_idx != 4'd0);

  always @* begin
    ch_en = 0; ch_frame = 0; ch_x = 0; ch_y = 0; ch_inv = 0;
    if (x >= 10'd188 && x < 10'd284 && y >= 10'd177 && y < 10'd273) begin
      ch_en = 1; ch_frame = 3'd0; ch_x = 10'd188; ch_y = 10'd177; ch_inv = 13'd1366;
    end
  end

  wire fg_en = 1'b0; wire [11:0] fg_c = 12'h000;

  always @* begin
    rgb = base;
    if (tb_pix) rgb = tb_c;
    if (s_pix)  rgb = s_rgb;
    if (h_pix)  rgb = h_rgb;
    if (fg_en)  rgb = fg_c;
    if (ta_pix) rgb = ta_c;
  end
  lives_hearts #(118, 15, 34) u_hearts (x, y, 2'd3, h_pix, h_rgb);
  assign over = s_pix | fg_en | ta_pix | h_pix;
endmodule
