`timescale 1ns / 1ps
// checks if a guard can see the prisoner
module guard_vision #(
    parameter [9:0] GY    = 10'd120,
    parameter       DOWN  = 1,
    parameter [9:0] VIS   = 10'd144,
    parameter       N_OBS = 6,
    parameter [9:0] OW    = 10'd56,
    parameter [9:0] OH    = 10'd32
)(
    input  wire [9:0]            gx,
    input  wire [9:0]            pcx,
    input  wire [9:0]            pcy,
    input  wire [N_OBS*10-1:0]   obs_x,
    input  wire [N_OBS*10-1:0]   obs_y,
    output wire                  in_cone,
    output wire                  hidden,
    output wire                  in_body,
    output wire                  seen
);
    wire [9:0] gcx = gx + 10'd12;
    wire [9:0] gcy = GY + 10'd12;
    wire [9:0] fy  = DOWN ? (GY + 10'd24) : GY;

    wire       ahead = DOWN ? (pcy >= fy) : (fy >= pcy);
    wire [9:0] d     = DOWN ? (pcy - fy)  : (fy - pcy);
    wire [9:0] adx   = (pcx >= gcx) ? (pcx - gcx) : (gcx - pcx);
    wire [9:0] ady   = (pcy >= gcy) ? (pcy - gcy) : (gcy - pcy);

    // cone gets wider further from the guard
    assign in_cone = ahead && (d <= VIS) && (adx <= (10'd24 + d)); 
    assign in_body = (adx < 10'd24) && (ady < 10'd24); 

    // a crate in between blocks the view
    integer k;
    reg [9:0] ox, oy;
    reg h;
    always @(*) begin
        h = 1'b0;
        for (k = 0; k < N_OBS; k = k + 1) begin
            ox = obs_x[k*10 +: 10];
            oy = obs_y[k*10 +: 10];
            if (pcx >= ox && pcx < ox + OW) begin
                if (DOWN) begin
                    if (oy + OH > fy && oy + OH <= pcy)
                         h = 1'b1;
                end 
                    else begin
                        if (oy >= pcy && oy + OH <= fy)     
                            h = 1'b1;
                end
            end
        end
    end
    assign hidden = h;
    assign seen = (in_cone & ~hidden) | in_body;
endmodule
