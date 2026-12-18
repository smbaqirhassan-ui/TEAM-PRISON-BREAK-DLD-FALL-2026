// cleans up a button and gives one pulse per press
module button #(parameter DEB_BITS = 19) (
    input  clk,
    input  raw,
    output pulse
);
    reg [1:0] sync = 2'b00;
    reg [DEB_BITS-1:0] cnt = 0;
    reg stable = 1'b0, stable_d = 1'b0;
    always @(posedge clk) begin
        sync <= {sync[0], raw};
        if (sync[1] != stable) begin
            cnt <= cnt + 1'b1;
            if (&cnt) begin stable <= sync[1]; cnt <= 0; end
        end else cnt <= 0;
        stable_d <= stable;
    end
    assign pulse = stable & ~stable_d;
endmodule
