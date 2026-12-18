// messages between stages and the 3 2 1 countdown
module msg_overlay #(
    parameter MSG_Y  = 428,
    parameter DONE_Y = 232
) (
    input  [9:0] x, input [9:0] y,
    input  [2:0] msg,
    input  [1:0] digit,
    output reg        on,
    output reg [11:0] rgb
);
    localparam [8*28-1:0] T_OK    = "CORRECT";
    localparam [8*28-1:0] T_READY = "GET READY TO FACE THE GUARDS";
    localparam [8*28-1:0] T_DONE  = "STAGE 2 COMPLETED";
    localparam [8*28-1:0] T_DIG   = "GET READY TO DIG THE TUNNEL";
    wire [9:0] BY = (msg == 3'd6) ? DONE_Y + 10'd7 : MSG_Y;

    reg [8*28-1:0] str;
    reg [9:0] len, x0, y0, lx, ly;
    reg [7:0] ch;
    reg [2:0] col, row;
    reg       in_text, in_box;

    always @* begin
        case (msg)
            3'd1:    begin str = T_OK;    len = 10'd7;  end
            3'd2:    begin str = T_READY; len = 10'd28; end
            3'd5:    begin str = T_DIG;   len = 10'd27; end
            default: begin str = T_DONE;  len = 10'd17; end
        endcase
        y0 = (msg == 3'd3 || msg == 3'd5) ? DONE_Y : MSG_Y;
        if (msg == 3'd4 || msg == 3'd6) begin
            x0 = 10'd310; lx = x - x0; ly = y - (BY - 10'd7);
            in_text = (x >= x0) && (lx < 10'd20) && (y >= BY - 10'd7) && (ly < 10'd28);
            in_box  = (x >= 10'd298) && (x < 10'd342) && (y >= BY - 10'd10) && (y < BY + 10'd22);
            ch  = 8'h30 + {6'd0, digit};
            col = lx[4:2]; row = ly[4:2];
        end else begin
            x0 = 10'd320 - (len << 3); lx = x - x0; ly = y - y0;
            in_text = (msg != 3'd0) && (x >= x0) && (lx < (len << 4)) && (y >= y0) && (ly < 10'd14);
            in_box  = (msg != 3'd0) && (x + 10'd12 >= x0) && (x < x0 + (len << 4) + 10'd8)
                      && (y + 10'd10 >= y0) && (y < y0 + 10'd22);
            ch  = str[(len - 10'd1 - lx[9:4]) * 8 +: 8];
            col = lx[3:1]; row = ly[3:1];
        end
    end

    wire [4:0] bits;
    font_rom u_font(.ch(ch[6:0]), .row(row), .bits(bits));
    wire pix = in_text && (col < 3'd5) && bits[3'd4 - col];

    always @* begin
        on  = in_box | pix;
        rgb = pix ? ((msg == 3'd1) ? 12'h5F9 : 12'hFD4) : 12'h113;
    end
endmodule
