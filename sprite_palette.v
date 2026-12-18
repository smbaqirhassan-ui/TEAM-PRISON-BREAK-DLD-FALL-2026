//colours for the small pictures
module sprite_palette(input [3:0] idx, output reg [11:0] rgb);
  always @* begin
    case (idx)
      4'd0: rgb = 12'h000;
      4'd1: rgb = 12'h112;
      4'd2: rgb = 12'hEB9;
      4'd3: rgb = 12'hE72;
      4'd4: rgb = 12'hB41;
      4'd5: rgb = 12'hFFF;
      4'd6: rgb = 12'h35B;
      4'd7: rgb = 12'h226;
      4'd8: rgb = 12'hEC4;
      4'd9: rgb = 12'hAAB;
      4'd10: rgb = 12'hD34;
      4'd11: rgb = 12'h632;
      4'd12: rgb = 12'hFAA;
      4'd13: rgb = 12'hDDE;
      4'd14: rgb = 12'h567;
      4'd15: rgb = 12'h222;
      default: rgb = 12'h000;
    endcase
  end
endmodule
