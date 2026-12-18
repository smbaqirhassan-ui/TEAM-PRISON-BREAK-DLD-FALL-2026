`timescale 1ns / 1ps
// top bar: lives, stage name and time
module stage_header(
    input  wire [9:0]  x,
    input  wire [9:0]  y,
    input  wire [2:0]  stage,
    input  wire [1:0]  lives,
    input  wire [3:0]  min_tens, min_ones, sec_tens, sec_ones,
    output wire        on,
    output reg  [11:0] rgb
);
    // stage 1-3 are the game stages, 4-7 are the menu and end screens
    wire [17*8-1:0] title = (stage == 3'd2) ? "STAGE 2: CORRIDOR" :
                            (stage == 3'd3) ? "STAGE 3: TUNNEL  " :
                            (stage == 3'd4) ? "   PRISON BREAK  " :
                            (stage == 3'd5) ? "   INSTRUCTIONS  " :
                            (stage == 3'd6) ? "    GAME OVER    " :
                            (stage == 3'd7) ? "    ESCAPED!     " :
                                              "STAGE 1: THE CELL";
    wire is_stage = (stage <= 3'd3);
    wire lives_txt, title_txt, time_txt, heart;
    wire [11:0] heart_rgb;
    text_draw #(15,  15, 6,  1, 15) t1 (x, y, "LIVES:", lives_txt);
    text_draw #(192, 15, 17, 1, 15) t2 (x, y, title, title_txt);
    text_draw #(462, 15, 11, 1, 15) t3 (x, y,
        {"TIME: ", 8'd48 + min_tens, 8'd48 + min_ones, ":", 8'd48 + sec_tens, 8'd48 + sec_ones}, time_txt);
    lives_hearts #(111, 14, 23) hearts (x, y, lives, heart, heart_rgb);

    assign on = (y <= 10'd44);
    always @(*) begin
        rgb = (y < 10'd43) ? 12'h001 : 12'h124;
        if (heart)     rgb = heart_rgb;
        if (lives_txt) rgb = 12'hF34;
        if (title_txt) rgb = (is_stage && x < 192 + 5*15) ? 12'h5FF : 12'hFF6;
        if (time_txt)  rgb = 12'h4F8;
    end
endmodule
