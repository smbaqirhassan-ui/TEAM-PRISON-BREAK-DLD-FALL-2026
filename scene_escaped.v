//screen shown after escaping, with the time taken
module scene_escaped(input [9:0] x, input [9:0] y, input [3:0] d_m1, d_m0, d_s1, d_s0, input [1:0] lives,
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
    if (in_rr(x,y,10'd247,10'd426,10'd391,10'd464,10'd3)) base = 12'h36C;
    else if (in_rr(x,y,10'd244,10'd423,10'd394,10'd467,10'd6)) base = 12'hADF;
    else if (in_rr(x,y,10'd242,10'd421,10'd396,10'd469,10'd8)) base = 12'h113;
    else if (in_rr(x,y,10'd143,10'd127,10'd159,10'd135,10'd3)) base = 12'h153;
    else if (in_rr(x,y,10'd140,10'd124,10'd162,10'd138,10'd6)) base = 12'hABC;
    else if (in_rr(x,y,10'd161,10'd127,10'd177,10'd135,10'd3)) base = 12'h153;
    else if (in_rr(x,y,10'd158,10'd124,10'd180,10'd138,10'd6)) base = 12'hABC;
    else if (in_rr(x,y,10'd455,10'd127,10'd471,10'd135,10'd3)) base = 12'h153;
    else if (in_rr(x,y,10'd452,10'd124,10'd474,10'd138,10'd6)) base = 12'hABC;
    else if (in_rr(x,y,10'd473,10'd127,10'd489,10'd135,10'd3)) base = 12'h153;
    else if (in_rr(x,y,10'd470,10'd124,10'd492,10'd138,10'd6)) base = 12'hABC;
    else if (in_rr(x,y,10'd133,10'd98,10'd506,10'd201,10'd3)) base = 12'h153;
    else if (in_rr(x,y,10'd130,10'd95,10'd509,10'd204,10'd6)) base = 12'h3B6;
    else if (in_rr(x,y,10'd128,10'd93,10'd511,10'd206,10'd8)) base = 12'h021;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd0 && y<=10'd43)) base = 12'h113;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd44 && y<=10'd45)) base = 12'h336;
    else if (in_rr(x,y,10'd378,10'd356,10'd430,10'd366,10'd5)) base = 12'h152;
    else if (($signed({1'b0,x})-552)*($signed({1'b0,x})-552)+($signed({1'b0,y})-98)*($signed({1'b0,y})-98) <= 225 && !(($signed({1'b0,x})-559)*($signed({1'b0,x})-559)+($signed({1'b0,y})-94)*($signed({1'b0,y})-94) <= 169)) base = 12'hEEA;
    else if ((x>=10'd33 && x<=10'd34 && y>=10'd76 && y<=10'd77)) base = 12'hEEF;
    else if ((x>=10'd95 && x<=10'd96 && y>=10'd112 && y<=10'd113)) base = 12'hEEF;
    else if ((x>=10'd143 && x<=10'd144 && y>=10'd70 && y<=10'd71)) base = 12'hEEF;
    else if ((x>=10'd262 && x<=10'd263 && y>=10'd118 && y<=10'd119)) base = 12'hEEF;
    else if ((x>=10'd310 && x<=10'd311 && y>=10'd60 && y<=10'd61)) base = 12'hEEF;
    else if ((x>=10'd445 && x<=10'd446 && y>=10'd128 && y<=10'd129)) base = 12'hEEF;
    else if ((x>=10'd560 && x<=10'd561 && y>=10'd66 && y<=10'd67)) base = 12'hEEF;
    else if ((x>=10'd22 && x<=10'd23 && y>=10'd150 && y<=10'd151)) base = 12'hEEF;
    else if ((x>=10'd400 && x<=10'd401 && y>=10'd70 && y<=10'd71)) base = 12'hEEF;
    else if ((x>=10'd210 && x<=10'd211 && y>=10'd60 && y<=10'd61)) base = 12'hEEF;
    else if ((x>=10'd62 && x<=10'd64 && y>=10'd192 && y<=10'd240)) base = 12'h123;
    else if ((x>=10'd78 && x<=10'd80 && y>=10'd192 && y<=10'd240)) base = 12'h123;
    else if ((x>=10'd60 && x<=10'd82 && y>=10'd184 && y<=10'd198)) base = 12'h123;
    else if ((x>=10'd56 && x<=10'd86 && y>=10'd176 && y<=10'd184)) base = 12'h123;
    else if ((x<=10'd345 && y>=10'd222 && y<=10'd244 && (($signed({1'b0,x[3:0]})-8)*($signed({1'b0,x[3:0]})-8)+($signed({1'b0,y})-233)*($signed({1'b0,y})-233)) <= 64 && (($signed({1'b0,x[3:0]})-8)*($signed({1'b0,x[3:0]})-8)+($signed({1'b0,y})-233)*($signed({1'b0,y})-233)) >= 30)) base = 12'h9AB;
    else if ((x>=10'd121 && x<=10'd145 && y>=10'd251 && y<=10'd356)) base = 12'h78A;
    else if ((x>=10'd259 && x<=10'd277 && y>=10'd251 && y<=10'd330)) base = 12'h78A;
    else if ((x>=10'd147 && x<=10'd175 && y>=10'd262 && y<=10'd345 && (x%6)<2)) base = 12'h568;
    else if ((x>=10'd147 && x<=10'd175 && y>=10'd262 && y<=10'd345)) base = 12'h123;
    else if ((x>=10'd277 && x<=10'd345 && y>=10'd258 && y<=10'd322 && (((y-10'd258)%12)==0 || (((x + (((y-10'd258)/12)%2)*14) % 28)==0)))) base = 12'h457;
    else if ((x>=10'd277 && x<=10'd345 && y>=10'd258 && y<=10'd322)) base = 12'h679;
    else if ((x>=10'd176 && x<=10'd258 && y>=10'd262 && y<=10'd300)) base = 12'h346;
    else if ((x<=10'd120 && y>=10'd262 && y<=10'd377 && (((y-10'd262)%12)==0 || (((x + (((y-10'd262)/12)%2)*14) % 28)==0)))) base = 12'h457;
    else if ((x>=10'd0 && x<=10'd120 && y>=10'd262 && y<=10'd377)) base = 12'h679;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd395 && y<=10'd479)) base = 12'h383;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd330 && y<=10'd394)) base = 12'h273;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd285 && y<=10'd329)) base = 12'h263;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd200 && y<=10'd284)) base = 12'h124;
    else base = 12'h113;
  end

  reg tb_en, tb_ok; reg [7:0] tb_ch; reg [2:0] tb_gc, tb_gr; reg [11:0] tb_c;
  reg [9:0] tb_lx, tb_ly, tb_cx; reg [7:0] tb_ci; reg [31:0] tb_m1, tb_m2, tb_m3, tb_m4; reg [5:0] tb_gcw, tb_grw;
  localparam [63:0] tb_S0 = {"ESCAPED!"};
  always @* begin
    tb_en = 0; tb_ok = 0; tb_ch = 0; tb_gc = 0; tb_gr = 0; tb_c = 0;
    tb_lx = 0; tb_ly = 0; tb_cx = 0; tb_ci = 0; tb_m1 = 0; tb_m2 = 0; tb_m3 = 0; tb_m4 = 0; tb_gcw = 0; tb_grw = 0;
    if (x >= 10'd198 && x < 10'd446 && y >= 10'd115 && y < 10'd154) begin
      tb_lx = x - 10'd198; tb_ly = y - 10'd115;
      tb_m1 = tb_lx * 32'd2115; tb_ci = tb_m1[23:16];
      tb_m2 = tb_ci * 32'd31; tb_cx = tb_lx - tb_m2[9:0];
      tb_m3 = tb_cx * 32'd205; tb_gcw = tb_m3[15:10];
      tb_m4 = tb_ly * 32'd187; tb_grw = tb_m4[15:10];
      tb_ok = (tb_gcw < 6'd5) && (tb_grw < 6'd7);
      tb_gc = tb_gcw[2:0]; tb_gr = tb_grw[2:0];
      tb_ch = tb_S0[(32'd7 - tb_ci) * 8 +: 8];
      tb_en = 1'b1;
      tb_c = 12'h021;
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
  localparam [111:0] ta_S1 = {"STAGE: ESCAPED"};
  localparam [87:0] ta_S2 = {"TIME: ",8'd1,8'd2,":",8'd3,8'd4};
  localparam [63:0] ta_S3 = {"ESCAPED!"};
  localparam [143:0] ta_S4 = {"PRISON BREAK CLEAR"};
  localparam [167:0] ta_S5 = {"YOU ESCAPED IN: ",8'd1,8'd2,":",8'd3,8'd4};
  localparam [55:0] ta_S6 = {"RESTART"};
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
    else if (x >= 10'd215 && x < 10'd425 && y >= 10'd15 && y < 10'd29) begin
      ta_lx = x - 10'd215; ta_ly = y - 10'd15;
      ta_m1 = ta_lx * 32'd4370; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd15; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd427; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S1[(32'd13 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEA5;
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
    else if (x >= 10'd195 && x < 10'd443 && y >= 10'd112 && y < 10'd151) begin
      ta_lx = x - 10'd195; ta_ly = y - 10'd112;
      ta_m1 = ta_lx * 32'd2115; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd31; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd205; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd187; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S3[(32'd7 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = (ta_ly < 10'd19) ? 12'h5E9 : 12'h2B6;
    end
    else if (x >= 10'd185 && x < 10'd455 && y >= 10'd168 && y < 10'd182) begin
      ta_lx = x - 10'd185; ta_ly = y - 10'd168;
      ta_m1 = ta_lx * 32'd4370; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd15; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd427; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S4[(32'd17 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hED4;
    end
    else if (x >= 10'd163 && x < 10'd478 && y >= 10'd389 && y < 10'd403) begin
      ta_lx = x - 10'd163; ta_ly = y - 10'd389;
      ta_m1 = ta_lx * 32'd4370; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd15; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd427; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S5[(32'd20 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hED4;
    end
    else if (x >= 10'd263 && x < 10'd375 && y >= 10'd437 && y < 10'd453) begin
      ta_lx = x - 10'd263; ta_ly = y - 10'd437;
      ta_m1 = ta_lx * 32'd4096; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd16; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd394; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd466; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S6[(32'd6 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEF;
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

  wire s_pix = 1'b0; wire [11:0] s_rgb = 12'h000;

  always @* begin
    ch_en = 0; ch_frame = 0; ch_x = 0; ch_y = 0; ch_inv = 0;
    if (x >= 10'd347 && x < 10'd459 && y >= 10'd254 && y < 10'd366) begin
      ch_en = 1; ch_frame = 3'd4; ch_x = 10'd347; ch_y = 10'd254; ch_inv = 13'd1171;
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
  lives_hearts #(111, 14, 22) u_hearts (x, y, lives, h_pix, h_rgb);
  assign over = s_pix | fg_en | ta_pix | h_pix;
endmodule
