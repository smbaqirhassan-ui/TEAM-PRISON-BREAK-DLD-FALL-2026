//how to play screen
module scene_instr(input [9:0] x, input [9:0] y, input anim,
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
    if (in_rr(x,y,10'd248,10'd445,10'd392,10'd467,10'd2)) base = 12'h3AE;
    else if (in_rr(x,y,10'd246,10'd443,10'd394,10'd469,10'd4)) base = 12'h9DF;
    else if (in_rr(x,y,10'd245,10'd442,10'd395,10'd470,10'd5)) base = 12'h113;
    else if (in_rr(x,y,10'd117,10'd181,10'd163,10'd193,10'd1)) base = 12'h89A;
    else if (in_rr(x,y,10'd116,10'd180,10'd164,10'd194,10'd2)) base = 12'h567;
    else if (in_rr(x,y,10'd106,10'd156,10'd170,10'd174,10'd0)) base = 12'h233;
    else if (in_rr(x,y,10'd104,10'd154,10'd172,10'd176,10'd2)) base = 12'h89A;
    else if ((x>=10'd94 && x<=10'd130 && ((y>10'd256 ? y-10'd256 : 10'd256-y)*36 <= (130-x)*14))) base = 12'hA22;
    else if ((x>=10'd142 && x<=10'd146 && y>=10'd346 && y<=10'd378)) base = 12'hD22;
    else if ((x>=10'd130 && x<=10'd158 && y>=10'd354 && y<=10'd370)) base = 12'h3C6;
    else if ((x>=10'd104 && x<=10'd190 && y>=10'd354 && y<=10'd370)) base = 12'h234;
    else if ((x>=10'd101 && x<=10'd193 && y>=10'd351 && y<=10'd373)) base = 12'h9AB;
    else if (in_rr(x,y,10'd49,10'd420,10'd590,10'd472,10'd4)) base = 12'h124;
    else if (in_rr(x,y,10'd47,10'd418,10'd592,10'd474,10'd6)) base = 12'h8AC;
    else if (in_rr(x,y,10'd49,10'd114,10'd590,10'd203,10'd5)) base = 12'h332;
    else if (in_rr(x,y,10'd47,10'd112,10'd592,10'd205,10'd7)) base = 12'hEA3;
    else if (in_rr(x,y,10'd49,10'd216,10'd590,10'd305,10'd5)) base = 12'h134;
    else if (in_rr(x,y,10'd47,10'd214,10'd592,10'd307,10'd7)) base = 12'h3BE;
    else if (in_rr(x,y,10'd49,10'd318,10'd590,10'd407,10'd5)) base = 12'h133;
    else if (in_rr(x,y,10'd47,10'd316,10'd592,10'd409,10'd7)) base = 12'h4B6;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd0 && y<=10'd43)) base = 12'h113;
    else if ((x>=10'd0 && x<=10'd639 && y>=10'd44 && y<=10'd45)) base = 12'h336;
    else base = 12'h124;
  end

  wire tb_pix = 1'b0; wire [11:0] tb_c = 12'h000;

  reg ta_en, ta_ok; reg [7:0] ta_ch; reg [2:0] ta_gc, ta_gr; reg [11:0] ta_c;
  reg [9:0] ta_lx, ta_ly, ta_cx; reg [7:0] ta_ci; reg [31:0] ta_m1, ta_m2, ta_m3, ta_m4; reg [5:0] ta_gcw, ta_grw;
  localparam [47:0] ta_S0 = {"LIVES:"};
  localparam [207:0] ta_S1 = {"HOW TO PLAY - INSTRUCTIONS"};
  localparam [47:0] ta_S2 = {"TIME: "};
  localparam [39:0] ta_S3 = {"00:00"};
  localparam [215:0] ta_S4 = {"PRISON BREAK: ESCAPE MANUAL"};
  localparam [287:0] ta_S5 = {"MISSION: ESCAPE THE JAIL IN 3 STAGES"};
  localparam [263:0] ta_S6 = {"STAGE 1: THE CELL (PICK THE LOCK)"};
  localparam [335:0] ta_S7 = {"* CONVERT THE DECIMAL CODE TO 5-BIT BINARY"};
  localparam [351:0] ta_S8 = {"* PRESS BUTTONS TO ENTER '0' OR '1' (5 BITS)"};
  localparam [319:0] ta_S9 = {"* PRESS SUBMIT BUTTON TO CHECK YOUR CODE"};
  localparam [351:0] ta_S10 = {"* UNLOCK CELL DOOR TO ESCAPE TO THE CORRIDOR"};
  localparam [327:0] ta_S11 = {"STAGE 2: THE CORRIDOR (SNEAK PAST GUARDS)"};
  localparam [383:0] ta_S12 = {"* USE THE JOYSTICK TO MOVE UP, DOWN, LEFT, RIGHT"};
  localparam [295:0] ta_S13 = {"* AVOID THE GUARDS' RED VISION CONES!"};
  localparam [383:0] ta_S14 = {"* ONLY MOVE FORWARD SAFELY WHEN GUARDS FACE AWAY"};
  localparam [391:0] ta_S15 = {"* GET SPOTTED = LOSE 1 LIFE & RESTART IN CORRIDOR"};
  localparam [255:0] ta_S16 = {"STAGE 3: THE TUNNEL (TIMING DIG)"};
  localparam [319:0] ta_S17 = {"* MARKER SWEEPS BACK AND FORTH ALONG BAR"};
  localparam [343:0] ta_S18 = {"* PRESS SUBMIT WHEN MARKER IS IN GREEN ZONE"};
  localparam [367:0] ta_S19 = {"* 3 HITS = ESCAPE! (MARKER SPEEDS UP EACH HIT)"};
  localparam [423:0] ta_S20 = {"* 2 CONSECUTIVE MISSES = LOSE 1 LIFE & RETURN TO CELL"};
  localparam [471:0] ta_S21 = {"CONTROLS: JOYSTICK = MOVE | BUTTONS: 0 / 1 / SUBMIT / CLEAR"};
  localparam [79:0] ta_S22 = {"START GAME"};
  localparam [39:0] ta_S23 = {"10100"};
  localparam [47:0] ta_S24 = {"SUBMIT"};
  always @* begin
    ta_en = 0; ta_ok = 0; ta_ch = 0; ta_gc = 0; ta_gr = 0; ta_c = 0;
    ta_lx = 0; ta_ly = 0; ta_cx = 0; ta_ci = 0; ta_m1 = 0; ta_m2 = 0; ta_m3 = 0; ta_m4 = 0; ta_gcw = 0; ta_grw = 0;
    if (x >= 10'd18 && x < 10'd84 && y >= 10'd15 && y < 10'd28) begin
      ta_lx = x - 10'd18; ta_ly = y - 10'd15;
      ta_m1 = ta_lx * 32'd5958; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd11; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd569; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd569; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S0[(32'd5 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hDDE;
    end
    else if (x >= 10'd164 && x < 10'd476 && y >= 10'd15 && y < 10'd29) begin
      ta_lx = x - 10'd164; ta_ly = y - 10'd15;
      ta_m1 = ta_lx * 32'd5462; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd12; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd512; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S1[(32'd25 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hFD4;
    end
    else if (x >= 10'd510 && x < 10'd576 && y >= 10'd15 && y < 10'd28) begin
      ta_lx = x - 10'd510; ta_ly = y - 10'd15;
      ta_m1 = ta_lx * 32'd5958; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd11; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd569; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd569; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S2[(32'd5 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hDDE;
    end
    else if (x >= 10'd576 && x < 10'd631 && y >= 10'd15 && y < 10'd28) begin
      ta_lx = x - 10'd576; ta_ly = y - 10'd15;
      ta_m1 = ta_lx * 32'd5958; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd11; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd569; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd569; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S3[(32'd4 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'h3ED;
    end
    else if (x >= 10'd145 && x < 10'd496 && y >= 10'd57 && y < 10'd78) begin
      ta_lx = x - 10'd145; ta_ly = y - 10'd57;
      ta_m1 = ta_lx * 32'd5042; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd13; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd512; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd342; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S4[(32'd26 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hE72;
    end
    else if (x >= 10'd176 && x < 10'd464 && y >= 10'd86 && y < 10'd97) begin
      ta_lx = x - 10'd176; ta_ly = y - 10'd86;
      ta_m1 = ta_lx * 32'd8192; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd8; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd732; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd683; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S5[(32'd35 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hDDE;
    end
    else if (x >= 10'd182 && x < 10'd479 && y >= 10'd119 && y < 10'd132) begin
      ta_lx = x - 10'd182; ta_ly = y - 10'd119;
      ta_m1 = ta_lx * 32'd7282; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd9; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd683; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd586; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S6[(32'd32 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hE93;
    end
    else if (x >= 10'd205 && x < 10'd499 && y >= 10'd144 && y < 10'd151) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd144;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S7[(32'd41 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd205 && x < 10'd513 && y >= 10'd158 && y < 10'd165) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd158;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S8[(32'd43 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd205 && x < 10'd485 && y >= 10'd172 && y < 10'd179) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd172;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S9[(32'd39 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd205 && x < 10'd513 && y >= 10'd186 && y < 10'd193) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd186;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S10[(32'd43 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd146 && x < 10'd515 && y >= 10'd221 && y < 10'd234) begin
      ta_lx = x - 10'd146; ta_ly = y - 10'd221;
      ta_m1 = ta_lx * 32'd7282; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd9; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd683; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd586; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S11[(32'd40 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'h4CE;
    end
    else if (x >= 10'd205 && x < 10'd541 && y >= 10'd246 && y < 10'd253) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd246;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S12[(32'd47 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd205 && x < 10'd464 && y >= 10'd260 && y < 10'd267) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd260;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S13[(32'd36 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd205 && x < 10'd541 && y >= 10'd274 && y < 10'd281) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd274;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S14[(32'd47 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd205 && x < 10'd548 && y >= 10'd288 && y < 10'd295) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd288;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S15[(32'd48 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd186 && x < 10'd474 && y >= 10'd323 && y < 10'd336) begin
      ta_lx = x - 10'd186; ta_ly = y - 10'd323;
      ta_m1 = ta_lx * 32'd7282; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd9; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd683; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd586; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S16[(32'd31 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'h5C8;
    end
    else if (x >= 10'd205 && x < 10'd485 && y >= 10'd348 && y < 10'd355) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd348;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S17[(32'd39 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd205 && x < 10'd506 && y >= 10'd362 && y < 10'd369) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd362;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S18[(32'd42 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd205 && x < 10'd527 && y >= 10'd376 && y < 10'd383) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd376;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S19[(32'd45 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd205 && x < 10'd576 && y >= 10'd390 && y < 10'd397) begin
      ta_lx = x - 10'd205; ta_ly = y - 10'd390;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S20[(32'd52 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEE;
    end
    else if (x >= 10'd84 && x < 10'd556 && y >= 10'd424 && y < 10'd434) begin
      ta_lx = x - 10'd84; ta_ly = y - 10'd424;
      ta_m1 = ta_lx * 32'd8192; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd8; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd732; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd732; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S21[(32'd58 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEF;
    end
    else if (x >= 10'd260 && x < 10'd380 && y >= 10'd449 && y < 10'd463) begin
      ta_lx = x - 10'd260; ta_ly = y - 10'd449;
      ta_m1 = ta_lx * 32'd5462; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd12; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd512; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S22[(32'd9 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'h114;
    end
    else if (x >= 10'd109 && x < 10'd169 && y >= 10'd158 && y < 10'd172) begin
      ta_lx = x - 10'd109; ta_ly = y - 10'd158;
      ta_m1 = ta_lx * 32'd5462; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd12; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd512; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd512; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S23[(32'd4 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'hEEF;
    end
    else if (x >= 10'd119 && x < 10'd161 && y >= 10'd184 && y < 10'd191) begin
      ta_lx = x - 10'd119; ta_ly = y - 10'd184;
      ta_m1 = ta_lx * 32'd9363; ta_ci = ta_m1[23:16];
      ta_m2 = ta_ci * 32'd7; ta_cx = ta_lx - ta_m2[9:0];
      ta_m3 = ta_cx * 32'd1024; ta_gcw = ta_m3[15:10];
      ta_m4 = ta_ly * 32'd1024; ta_grw = ta_m4[15:10];
      ta_ok = (ta_gcw < 6'd5) && (ta_grw < 6'd7);
      ta_gc = ta_gcw[2:0]; ta_gr = ta_grw[2:0];
      ta_ch = ta_S24[(32'd5 - ta_ci) * 8 +: 8];
      ta_en = 1'b1;
      ta_c = 12'h112;
    end
  end
  wire [4:0] ta_bits; font_rom u_font_ta(.ch(ta_ch[6:0]), .row(ta_gr), .bits(ta_bits));
  wire ta_pix = ta_en & ta_ok & ta_bits[3'd4 - ta_gc];

  reg s_en; reg [2:0] s_id; reg [4:0] s_x, s_y; reg [9:0] s_lx, s_ly; reg [31:0] s_m1, s_m2;
  always @* begin
    s_en = 0; s_id = 0; s_x = 0; s_y = 0; s_lx = 0; s_ly = 0; s_m1 = 0; s_m2 = 0;
    if (x >= 10'd132 && x < 10'd156 && y >= 10'd248 && y < 10'd284) begin
      s_lx = x - 10'd132; s_ly = y - 10'd248;
      s_m1 = s_lx * 32'd683; s_m2 = s_ly * 32'd683;
      s_en = 1'b1; s_id = 3'd1; s_x = s_m1[14:10]; s_y = s_m2[14:10];
    end
    else if (x >= 10'd176 && x < 10'd200 && y >= 10'd252 && y < 10'd276) begin
      s_lx = x - 10'd176; s_ly = y - 10'd252;
      s_m1 = s_lx * 32'd683; s_m2 = s_ly * 32'd683;
      s_en = 1'b1; s_id = 3'd3; s_x = s_m1[14:10]; s_y = s_m2[14:10];
    end
    else if (x >= 10'd78 && x < 10'd99 && y >= 10'd358 && y < 10'd378) begin
      s_lx = x - 10'd78; s_ly = y - 10'd358;
      s_m1 = s_lx * 32'd683; s_m2 = s_ly * 32'd683;
      s_en = 1'b1; s_id = 3'd4; s_x = s_m1[14:10]; s_y = s_m2[14:10];
    end
  end
  wire [3:0] s_idx; wire [11:0] s_rgb;
  icon_rom u_spr(.id(s_id), .sx(s_x), .sy(s_y), .idx(s_idx));
  sprite_palette u_pal(.idx(s_idx), .rgb(s_rgb));
  wire s_pix = s_en & (s_idx != 4'd0);

  always @* begin
    ch_en = 0; ch_frame = 0; ch_x = 0; ch_y = 0; ch_inv = 0;
    if (x >= 10'd50 && x < 10'd98 && y >= 10'd136 && y < 10'd184) begin
      ch_en = 1; ch_frame = 3'd0; ch_x = 10'd50; ch_y = 10'd136; ch_inv = 13'd2731;
    end
    else if (x >= 10'd50 && x < 10'd98 && y >= 10'd238 && y < 10'd286) begin
      ch_en = 1; ch_frame = (anim ? 3'd2 : 3'd1); ch_x = 10'd50; ch_y = 10'd238; ch_inv = 13'd2731;
    end
    else if (x >= 10'd40 && x < 10'd88 && y >= 10'd340 && y < 10'd388) begin
      ch_en = 1; ch_frame = 3'd0; ch_x = 10'd40; ch_y = 10'd340; ch_inv = 13'd2731;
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
  lives_hearts #(92, 14, 22) u_hearts (x, y, 2'd3, h_pix, h_rgb);
  assign over = s_pix | fg_en | ta_pix | h_pix;
endmodule
