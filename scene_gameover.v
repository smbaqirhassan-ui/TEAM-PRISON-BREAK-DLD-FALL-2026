//game over screen
module scene_gameover(input [9:0] x, input [9:0] y, input [3:0] d_m1, d_m0, d_s1, d_s0,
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
    if (in_rr(x,y,10'd247,10'd447,10'd395,10'd470,10'd8)) base = 12'h249;
    else if (in_rr(x,y,10'd245,10'd445,10'd397,10'd472,10'd10)) base = 12'h6AF;
    else if (in_rr(x,y,10'd243,10'd443,10'd399,10'd474,10'd12)) base = 12'h012;
    else if (in_rr(x,y,10'd150,10'd304,10'd506,10'd432,10'd0)) base = 12'h211;
    else if (in_rr(x,y,10'd147,10'd301,10'd509,10'd435,10'd2)) base = 12'hF72;
    else if (in_rr(x,y,10'd145,10'd299,10'd511,10'd437,10'd4)) base = 12'h721;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd0 && y<=10'd43)) base = 12'h101;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd44 && y<=10'd45)) base = 12'h323;
    else if ((x>=10'd453 && x<=10'd454 && y>=10'd198 && y<=10'd207)) base = 12'h222;
    else if ((x>=10'd451 && x<=10'd456 && y>=10'd192 && y<=10'd197)) base = 12'h222;
    else if ((x>=10'd433 && x<=10'd474 && y>=10'd181 && y<=10'd218)) base = 12'h89A;
    else if ((x>=10'd431 && x<=10'd476 && y>=10'd179 && y<=10'd220)) base = 12'h456;
    else if ((x>=10'd50 && x<=10'd117 && y>=10'd140 && y<=10'd184 && (x%7)<2)) base = 12'h444;
    else if ((x>=10'd50 && x<=10'd117 && y>=10'd140 && y<=10'd184)) base = 12'h111;
    else if ((x>=10'd47 && x<=10'd120 && y>=10'd137 && y<=10'd187)) base = 12'h444;
    else if ((x>=10'd168 && x<=10'd178 && y>=10'd46 && y<=10'd276)) base = 12'h99B;
    else if ((x>=10'd482 && x<=10'd493 && y>=10'd46 && y<=10'd276)) base = 12'h99B;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd95 && y<=10'd106)) base = 12'h89A;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd107 && y<=10'd110)) base = 12'h222;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd264 && y<=10'd276)) base = 12'h89A;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd277 && y<=10'd281)) base = 12'h201;
    else if ((y>=10'd46 && y<=10'd263 && (x%24)>=8 && (x%24)<=15)) base = 12'h789;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd46 && y<=10'd263)) base = 12'h422;
    else base = 12'h211;
  end

  reg tb_en, tb_ok; reg [7:0] tb_ch; reg [2:0] tb_gc, tb_gr; reg [11:0] tb_c;
  reg [9:0] tb_lx, tb_ly, tb_cx; reg [7:0] tb_ci; reg [31:0] tb_m1, tb_m2, tb_m3, tb_m4; reg [5:0] tb_gcw, tb_grw;
  localparam [79:0] tb_S0 = {"GAME OVER!"};
  always @* begin
    tb_en = 0; tb_ok = 0; tb_ch = 0; tb_gc = 0; tb_gr = 0; tb_c = 0;
    tb_lx = 0; tb_ly = 0; tb_cx = 0; tb_ci = 0; tb_m1 = 0; tb_m2 = 0; tb_m3 = 0; tb_m4 = 0; tb_gcw = 0; tb_grw = 0;
    if (x >= 10'd173 && x < 10'd493 && y >= 10'd324 && y < 10'd363) begin
      tb_lx = x - 10'd173; tb_ly = y - 10'd324;
      tb_m1 = tb_lx * 32'd2048; tb_ci = tb_m1[23:16];
      tb_m2 = tb_ci * 32'd32; tb_cx = tb_lx - tb_m2[9:0];
      tb_m3 = tb_cx * 32'd197; tb_gcw = tb_m3[15:10];
      tb_m4 = tb_ly * 32'd187; tb_grw = tb_m4[15:10];
      tb_ok = (tb_gcw < 6'd5) && (tb_grw < 6'd7);
      tb_gc = tb_gcw[2:0]; tb_gr = tb_grw[2:0];
      tb_ch = tb_S0[(32'd9 - tb_ci) * 8 +: 8];
      tb_en = 1'b1;
      tb_c = 12'h300;
    end
    if (tb_en) case (tb_ch)
      8'd1: tb_ch = 8'h30 + {4'd0,d_m1};
      8'd2: tb_ch = 8'h30 + {4'd0,d_m0};
      8'd3: tb_ch = 8'h30 + {4'd0,d_s1};
      8'd4: tb_ch = 8'h30 + {4'd0,d_s0};
      default: ;
    endcase
  end
  wire [4:0] tb_bits; font_rom u_font_tb(.ch(tb_ch[6:0]), .row(tb_gr), .bits(tb_bits));
  wire tb_pix = tb_en & tb_ok & tb_bits[3'd4 - tb_gc];

  reg ta_en, ta_ok; reg [7:0] ta_ch; reg [2:0] ta_gc, ta_gr; reg [11:0] ta_c;
  reg [9:0] ta_lx, ta_ly, ta_cx; reg [7:0] ta_ci; reg [31:0] ta_m1, ta_m2, ta_m3, ta_m4; reg [5:0] ta_gcw, ta_grw;
  localparam [47:0] ta_S0 = {"LIVES:"};
  localparam [103:0] ta_S1 = {"STAGE: CAUGHT"};
  localparam [87:0] ta_S2 = {"TIME: ",8'd1,8'd2,":",8'd3,8'd4};
  localparam [79:0] ta_S3 = {"GAME OVER!"};
  localparam [127:0] ta_S4 = {"CAUGHT BY GUARDS"};
  localparam [55:0] ta_S5 = {"RESTART"};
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
      ta_c = 12'hD44;
    end
    else if (x >= 10'd229 && x < 10'd424 && y >= 10'd15 && y < 10'd29) begin
      ta_lx = x - 10'd229; ta_ly = y - 10'd15;
      ta_m1 = ta_lx * 32'd4370; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd15; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd427; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S1[(32'd12 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEA4;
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
      ta_c = 12'h5CE;
    end
    else if (x >= 10'd170 && x < 10'd490 && y >= 10'd321 && y < 10'd360) begin
      ta_lx = x - 10'd170; ta_ly = y - 10'd321;
      ta_m1 = ta_lx * 32'd2048; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd32; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd197; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd187; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S3[(32'd9 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = (ta_ly < 10'd19) ? 12'hF63 : 12'hD32;
    end
    else if (x >= 10'd200 && x < 10'd440 && y >= 10'd371 && y < 10'd385) begin
      ta_lx = x - 10'd200; ta_ly = y - 10'd371;
      ta_m1 = ta_lx * 32'd4370; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd15; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd427; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S4[(32'd15 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEED;
    end
    else if (x >= 10'd276 && x < 10'd367 && y >= 10'd452 && y < 10'd465) begin
      ta_lx = x - 10'd276; ta_ly = y - 10'd452;
      ta_m1 = ta_lx * 32'd5042; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd13; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd466; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd569; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S5[(32'd6 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hBDF;
    end
    if (ta_en) case (ta_ch)
      8'd1: ta_ch = 8'h30 + {4'd0,d_m1};
      8'd2: ta_ch = 8'h30 + {4'd0,d_m0};
      8'd3: ta_ch = 8'h30 + {4'd0,d_s1};
      8'd4: ta_ch = 8'h30 + {4'd0,d_s0};
      default: ;
    endcase
  end
  wire [4:0] ta_bits; font_rom u_font_ta(.ch(ta_ch[6:0]), .row(ta_gr), .bits(ta_bits));
  wire ta_pix = ta_en & ta_ok & ta_bits[3'd4 - ta_gc];

  reg s_en; reg [2:0] s_id; reg [4:0] s_x, s_y; reg [9:0] s_lx, s_ly; reg [31:0] s_m1, s_m2;
  always @* begin
    s_en = 0; s_id = 0; s_x = 0; s_y = 0; s_lx = 0; s_ly = 0; s_m1 = 0; s_m2 = 0;
    if (x >= 10'd496 && x < 10'd604 && y >= 10'd182 && y < 10'd290) begin
      s_lx = x - 10'd496; s_ly = y - 10'd182;
      s_m1 = s_lx * 32'd228; s_m2 = s_ly * 32'd228;
      s_en = 1'b1; s_id = 3'd7; s_x = s_m1[14:10]; s_y = s_m2[14:10];
    end
  end
  wire [3:0] s_idx; wire [11:0] s_rgb;
  icon_rom u_spr(.id(s_id), .sx(s_x), .sy(s_y), .idx(s_idx));
  sprite_palette u_pal(.idx(s_idx), .rgb(s_rgb));
  wire s_pix = s_en & (s_idx != 4'd0);

  always @* begin
    ch_en = 0; ch_frame = 0; ch_x = 0; ch_y = 0; ch_inv = 0;
    if (x >= 10'd256 && x < 10'd384 && y >= 10'd136 && y < 10'd264) begin
      ch_en = 1; ch_frame = 3'd0; ch_x = 10'd256; ch_y = 10'd136; ch_inv = 13'd1024;
    end
  end

  reg fg_en; reg [11:0] fg_c;
  always @* begin
    fg_en = 1'b0; fg_c = 12'h000;
    if ((x>=10'd264 && x<=10'd388 && y>=10'd108 && y<=10'd262 && (x%24)>=10 && (x%24)<=13)) begin fg_en = 1'b1; fg_c = 12'h789; end
  end

  always @* begin
    rgb = base;
    if (tb_pix) rgb = tb_c;
    if (s_pix)  rgb = s_rgb;
    if (h_pix)  rgb = h_rgb;
    if (fg_en)  rgb = fg_c;
    if (ta_pix) rgb = ta_c;
  end
  lives_hearts #(116, 14, 23) u_hearts (x, y, 2'd0, h_pix, h_rgb);
  assign over = s_pix | fg_en | ta_pix | h_pix;
endmodule
