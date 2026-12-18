`timescale 1ns / 1ps

//moves the prisoner and the guards inside the corridor
module stage2_corridor #(
    parameter MOVE_DIV  = 100_000,
    parameter GUARD_DIV = 250_000,
    parameter GUARD_DEC = 37_500
)(
    input  wire clk,
    input  wire stage_active,
    input  wire up, down, left, right,
    input  wire [1:0]speed_level,

    output wire s2_done,
    output wire s2_caught,

    output reg  [9:0]player_x = 10'd312,
    output reg  [9:0]player_y = 10'd56,
    output wire [9:0]guard0_x,
    output wire [9:0]guard1_x,
    output wire guard0_face,
    output wire guard1_face,
    output wire spotted,
    output wire [2:0]state_out,
    output wire hidden_out,
    output wire [59:0] obs_x,
    output wire [59:0] obs_y
);
    localparam [9:0] X_MIN = 10'd40,  X_MAX = 10'd600;
    localparam [9:0] Y_MIN = 10'd48,  Y_MAX = 10'd464;
    localparam [9:0] PSIZE = 10'd24;
    localparam [9:0] STEP  = 10'd2;
    localparam [9:0] P_START_X = 10'd312, P_START_Y = 10'd56;
    localparam [9:0] FINISH_Y  = 10'd436;
    localparam [9:0] G0_Y = 10'd120, G1_Y = 10'd360;

    //crate positions
    localparam N_OBS = 6;
    localparam [9:0] OW = 10'd56, OH = 10'd32;
    localparam [59:0] OBS_X = {10'd496, 10'd352, 10'd144,   10'd496, 10'd296, 10'd88 };
    localparam [59:0] OBS_Y = {10'd296, 10'd304, 10'd296,   10'd176, 10'd192, 10'd176};
    assign obs_x = OBS_X;
    assign obs_y = OBS_Y;


    wire [9:0] x_left_new  = player_x - STEP;
    wire [9:0] x_right_new = player_x + STEP;
    wire [9:0] y_up_new    = player_y - STEP;
    wire [9:0] y_down_new  = player_y + STEP;

    integer k;
    reg [9:0] ox, oy;
    reg hit_left, hit_right, hit_up, hit_down;

    //check if the next step would hit a crate
    always @(*) begin
        hit_left = 1'b0; hit_right = 1'b0; hit_up = 1'b0; hit_down = 1'b0;
        for (k = 0; k < N_OBS; k = k + 1) begin
            ox = OBS_X[k*10 +: 10];
            oy = OBS_Y[k*10 +: 10];
            if (x_left_new  < ox + OW && x_left_new  + PSIZE > ox && player_y < oy + OH && player_y + PSIZE > oy)
                hit_left  = 1'b1;
            if (x_right_new < ox + OW && x_right_new + PSIZE > ox && player_y < oy + OH && player_y + PSIZE > oy)
                hit_right = 1'b1;
            if (player_x < ox + OW && player_x + PSIZE > ox && y_up_new   < oy + OH && y_up_new   + PSIZE > oy)
                hit_up    = 1'b1;
            if (player_x < ox + OW && player_x + PSIZE > ox && y_down_new < oy + OH && y_down_new + PSIZE > oy)
                hit_down  = 1'b1;
        end
    end

    //small FSM for the corridor
    localparam [2:0] S_INIT   = 3'd0,
                     S_PATROL = 3'd1,
                     S_DETECT = 3'd2,
                     S_EXIT   = 3'd3,
                     S_CAUGHT = 3'd4,
                     S_CLEAR  = 3'd5,
                     S_HOLD   = 3'd6;
    reg  [2:0] state = S_INIT, next;
    assign state_out = state;

    wire at_exit = (player_y >= FINISH_Y);

    always @(*) begin
        next = state;
        case (state)
            S_INIT  : next = S_PATROL;
            S_PATROL: next = S_DETECT;
            S_DETECT: next = spotted ? S_CAUGHT : S_EXIT;
            S_EXIT  : next = at_exit ? S_CLEAR  : S_PATROL;
            S_CAUGHT: next = S_HOLD;
            S_CLEAR : next = S_HOLD;
            S_HOLD  : next = S_HOLD;
            default : next = S_INIT;
        endcase
        if (!stage_active) next = S_INIT;
    end
    always @(posedge clk) state <= next;

    assign s2_caught = (state == S_CAUGHT);
    assign s2_done   = (state == S_CLEAR);

    wire running = (state == S_PATROL) || (state == S_DETECT) || (state == S_EXIT);
    wire init    = (state == S_INIT);

    //smaller number means faster guards
    wire [20:0] guard_reload = GUARD_DIV - (speed_level * GUARD_DEC);
    reg [20:0] move_cnt  = 0;
    reg [20:0] guard_cnt = 0;
    wire move_tick  = (move_cnt  == MOVE_DIV - 1);
    wire guard_tick = (guard_cnt >= guard_reload - 1);
    always @(posedge clk) begin
        if (init) begin
            move_cnt <= 0; guard_cnt <= 0;
        end else begin
            move_cnt  <= move_tick  ? 21'd0 : move_cnt  + 21'd1;
            guard_cnt <= guard_tick ? 21'd0 : guard_cnt + 21'd1;
        end
    end

    //take turns between x and y
    reg axis = 1'b0;
    always @(posedge clk) begin
        if (init) begin
            player_x <= P_START_X;
            player_y <= P_START_Y;
            axis     <= 1'b0;
        end else if (running && move_tick) begin
            axis <= ~axis;
            if (!axis) begin
                if (left && !right && player_x >= X_MIN + STEP && !hit_left)
                    player_x <= x_left_new;
                else if (right && !left && player_x + STEP <= X_MAX - PSIZE && !hit_right)
                    player_x <= x_right_new;
            end else begin
                if (up && !down && player_y >= Y_MIN + STEP && !hit_up)
                    player_y <= y_up_new;
                else if (down && !up && player_y + STEP <= Y_MAX - PSIZE && !hit_down)
                    player_y <= y_down_new;
            end
        end
    end

    //two guards walking in opposite directions
    guard_patrol #(.X_LEFT(10'd72), .X_RIGHT(10'd504), .X_START(10'd72),  .FACE_START(1'b1))
        u_g0 (.clk(clk), .init(init), .tick(guard_tick & running), .x(guard0_x), .face(guard0_face));
    guard_patrol #(.X_LEFT(10'd72), .X_RIGHT(10'd504), .X_START(10'd504), .FACE_START(1'b0))
        u_g1 (.clk(clk), .init(init), .tick(guard_tick & running), .x(guard1_x), .face(guard1_face));

    wire [9:0] pcx = player_x + 10'd12;
    wire [9:0] pcy = player_y + 10'd12;
    wire seen0, seen1, c0, c1, b0, b1, h0, h1;

    guard_vision #(.GY(G0_Y), .DOWN(1)) u_v0 (.gx(guard0_x), .pcx(pcx), .pcy(pcy),
        .obs_x(OBS_X), .obs_y(OBS_Y), .in_cone(c0), .hidden(h0), .in_body(b0), .seen(seen0));
    guard_vision #(.GY(G1_Y), .DOWN(0)) u_v1 (.gx(guard1_x), .pcx(pcx), .pcy(pcy),
        .obs_x(OBS_X), .obs_y(OBS_Y), .in_cone(c1), .hidden(h1), .in_body(b1), .seen(seen1));
    assign spotted    = seen0 | seen1;
    assign hidden_out = (c0 & h0) | (c1 & h1);
endmodule
