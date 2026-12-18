`timescale 1ns / 1ps
// stage 1 picture
module stage1_screen(
    input  wire [9:0]  x,
    input  wire [9:0]  y,
    input  wire        solved,
    input  wire        wrong,
    input  wire [4:0]  target_code,
    input  wire [4:0]  entered_code,
    input  wire [2:0]  bit_count,
    output reg  [11:0] color,
    output reg         art,
    output wire        ch_en,
    output wire [2:0]  ch_frame,
    output wire [9:0]  ch_x, ch_y,
    output wire [12:0] ch_inv
);
    localparam PANEL_BRD = 12'hFD5;

    // split the number into two digits
    wire [3:0] tens_digit = (target_code >= 30) ? 4'd3 :
                            (target_code >= 20) ? 4'd2 :
                            (target_code >= 10) ? 4'd1 : 4'd0;
    wire [4:0] ones_digit = target_code - tens_digit * 10;

    wire locked_txt, unlocked_txt, rule_txt, enter_txt, wrong_txt;

    text_draw #(346, 183, 6, 2, 28) t4 (x, y, "LOCKED",   locked_txt);
    text_draw #(318, 183, 8, 2, 28) t5 (x, y, "UNLOCKED", unlocked_txt);

    text_draw #(107, 354, 53, 0) t9 (x, y,
        {"LOCK PICK: SET THE SWITCHES TO THE BINARY VALUE OF ",
         8'd48 + tens_digit, 8'd48 + ones_digit}, rule_txt);
    text_draw #(96,  427, 28, 1) t11 (x, y, "ENTER BITS THEN PRESS SUBMIT", enter_txt);
    text_draw #(240, 427, 10, 1) t12 (x, y, "INCORRECT!",                   wrong_txt);

    wire box0_on, box1_on, box2_on, box3_on, box4_on;
    wire [11:0] box0_color, box1_color, box2_color, box3_color, box4_color;
    bit_box #(192) b0 (x, y, bit_count > 0, entered_code[4], box0_on, box0_color);
    bit_box #(246) b1 (x, y, bit_count > 1, entered_code[3], box1_on, box1_color);
    bit_box #(300) b2 (x, y, bit_count > 2, entered_code[2], box2_on, box2_color);
    bit_box #(354) b3 (x, y, bit_count > 3, entered_code[1], box3_on, box3_color);
    bit_box #(408) b4 (x, y, bit_count > 4, entered_code[0], box4_on, box4_color);

    // room, door and lock text positions
    wire in_art    = (x >= 37) && (x < 283) && (y >= 76) && (y < 310);
    wire in_door   = (x >= 255) && (x < 283) && (y >= 158) && (y < 237);
    wire [11:0] lock_rgb = solved ? 12'h1B4 : 12'hD12;

    // prisoner: idle, then lockpicking, then happy
    assign ch_en    = (x >= 129) && (x < 225) && (y >= 197) && (y < 293);
    assign ch_frame = solved ? 3'd4 : (bit_count != 0) ? 3'd3 : 3'd0;
    assign ch_x = 10'd129, ch_y = 10'd197;
    assign ch_inv = 13'd1366;

    always @(*) begin
        // later lines draw on top of earlier ones
        color = 12'h013;
        art = 1'b0;
        if (x[4:0] == 0 || y[4:0] == 0) color = 12'h136;
        if (in_art)  art = 1'b1;
        if (in_door) begin color = lock_rgb; art = 1'b0; end
        if (locked_txt   && !solved) color = 12'hF34;
        if (unlocked_txt &&  solved) color = 12'h2F5;

        if (x >= 38 && x < 604 && y >= 340 && y < 454)
            color = (x < 42 || x >= 600 || y < 344 || y >= 450) ? PANEL_BRD : 12'h001;
        if (box0_on) color = box0_color;
        if (box1_on) color = box1_color;
        if (box2_on) color = box2_color;
        if (box3_on) color = box3_color;
        if (box4_on) color = box4_color;

        if (rule_txt) color = 12'hFE6;
        if (enter_txt && !solved && !wrong) color = 12'hBCE;
        if (wrong_txt && wrong) color = 12'hF34;
    end
endmodule
