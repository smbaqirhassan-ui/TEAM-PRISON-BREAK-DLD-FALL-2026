// prisoner sprites: idle, walk, lockpick, happy, sneak, hit
module sprite_rom (
    input  wire        clk,
    input  wire [2:0]  frame,
    input  wire [4:0]  x,
    input  wire [4:0]  y,
    output reg  [11:0] rgb,
    output reg         transparent
);
    reg [3:0]  pixels  [0:7*32*32-1];
    reg [11:0] palette [0:15];

    initial begin
        $readmemh("sprites.mem", pixels);
        $readmemh("palette.mem", palette);
    end

    wire [9:0]  addr = {y, x};
    wire [12:0] full = {frame, addr};
    reg  [3:0]  idx;

    always @(posedge clk) begin
        idx         <= pixels[full];
        transparent <= (pixels[full] == 4'h0);
        rgb         <= palette[pixels[full]];
    end
endmodule
