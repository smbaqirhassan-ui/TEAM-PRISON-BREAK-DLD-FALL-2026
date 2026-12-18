`timescale 1ns / 1ps
// guard facing down
module guard_down_sprite(input wire [4:0] row, input wire [4:0] col, output wire [3:0] idx);
    reg [95:0] bits;
    always @(*) begin
        case (row)
            5'd0: bits = 96'h000000000000000000000000;
            5'd1: bits = 96'h000000001111111000000000;
            5'd2: bits = 96'h000000018888888100000000;
            5'd3: bits = 96'h000000188889888810000000;
            5'd4: bits = 96'h000000188888888810000000;
            5'd5: bits = 96'h000001111111111111000000;
            5'd6: bits = 96'h000000122222222210000000;
            5'd7: bits = 96'h000000122122212210000000;
            5'd8: bits = 96'h000000132222222310000000;
            5'd9: bits = 96'h000000013221223100000000;
            5'd10: bits = 96'h000000001122211000000000;
            5'd11: bits = 96'h00000011AA111AA110000000;
            5'd12: bits = 96'h000001AAAAA9AAAAA1000000;
            5'd13: bits = 96'h00001ABAAAAAAAAABA100000;
            5'd14: bits = 96'h00001AB1AAAAAAA1BA100000;
            5'd15: bits = 96'h00001221AAAAAAA122100000;
            5'd16: bits = 96'h00001111AAAAAAA1CC100000;
            5'd17: bits = 96'h0000001BBBBBBBB1CC100000;
            5'd18: bits = 96'h00000001AAA1AAA1DD100000;
            5'd19: bits = 96'h00000001AA101AA111100000;
            5'd20: bits = 96'h00000001AA101AA100000000;
            5'd21: bits = 96'h00000001EE101EE100000000;
            5'd22: bits = 96'h0000001EEE101EEE10000000;
            5'd23: bits = 96'h000000111110111110000000;
            default: bits = 96'h0;
        endcase
    end
    assign idx = (col < 5'd24) ? bits[(5'd23 - col)*4 +: 4] : 4'd0;
endmodule

// guard facing up
module guard_up_sprite(input wire [4:0] row, input wire [4:0] col, output wire [3:0] idx);
    reg [95:0] bits;
    always @(*) begin
        case (row)
            5'd0: bits = 96'h000000000000000000000000;
            5'd1: bits = 96'h000000001111111000000000;
            5'd2: bits = 96'h000000018888888100000000;
            5'd3: bits = 96'h000000188888888810000000;
            5'd4: bits = 96'h000000188888888810011110;
            5'd5: bits = 96'h00000111111111111101DD10;
            5'd6: bits = 96'h00000013222222231001CC10;
            5'd7: bits = 96'h00000013222222231001CC10;
            5'd8: bits = 96'h00000013322222331001CC10;
            5'd9: bits = 96'h000000013222223100012210;
            5'd10: bits = 96'h000000001122211000012210;
            5'd11: bits = 96'h00000011AAAAAAA11001AA10;
            5'd12: bits = 96'h000001AAAAAAAAAAA11AA100;
            5'd13: bits = 96'h00001ABAAAAAAAAAAAA10000;
            5'd14: bits = 96'h00001AB1AAAAAAA111100000;
            5'd15: bits = 96'h00001221AAAAAAA100000000;
            5'd16: bits = 96'h00001111AAAAAAA100000000;
            5'd17: bits = 96'h0000001BBBBBBBB100000000;
            5'd18: bits = 96'h00000001AAA1AAA100000000;
            5'd19: bits = 96'h00000001AA101AA100000000;
            5'd20: bits = 96'h00000001AA101AA100000000;
            5'd21: bits = 96'h00000001EE101EE100000000;
            5'd22: bits = 96'h0000001EEE101EEE10000000;
            5'd23: bits = 96'h000000111110111110000000;
            default: bits = 96'h0;
        endcase
    end
    assign idx = (col < 5'd24) ? bits[(5'd23 - col)*4 +: 4] : 4'd0;
endmodule

// guard colours
module guard_palette(input wire [3:0] i, output reg [11:0] rgb);
    always @(*) begin
        case (i)
            4'd1:  rgb = 12'h112;
            4'd2:  rgb = 12'hFB8;
            4'd3:  rgb = 12'hD86;
            4'd4:  rgb = 12'hFFF;
            4'd8:  rgb = 12'h237;
            4'd9:  rgb = 12'hFC3;
            4'd10: rgb = 12'h36B;
            4'd11: rgb = 12'h249;
            4'd12: rgb = 12'h999;
            4'd13: rgb = 12'hFF8;
            4'd14: rgb = 12'h445;
            default: rgb = 12'h000;
        endcase
    end
endmodule
