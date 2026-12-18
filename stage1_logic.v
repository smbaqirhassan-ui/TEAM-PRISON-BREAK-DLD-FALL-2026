`timescale 1ns / 1ps

module stage1_logic #(
    parameter ERROR_TICKS = 25_000_000
)(
    input  wire       clk,
    input  wire       start,
    input  wire       active,
    input  wire       zero_pulse, one_pulse, clear_pulse, submit_pulse,
    output reg  [4:0] target_code = 5'd13,
    output reg  [4:0] entered_code = 5'd0,
    output reg  [2:0] bit_count = 3'd0,
    output reg        wrong = 1'b0,
    output wire       done,
    output wire       fail
);

    localparam WAIT      = 3'd0;
    localparam ENTERING  = 3'd1;
    localparam SUCCESS   = 3'd2;
    localparam WRONG     = 3'd3;
    localparam GAME_OVER = 3'd4;

    reg [2:0] state = WAIT;
    reg [2:0] lives = 3'd3;

    reg [5:0] lfsr = 6'b101101;
    reg [24:0] error_timer = 25'd0;

    wire submit = active && (state == ENTERING) &&
                  submit_pulse && (bit_count == 3'd5);

    assign done = (state == SUCCESS);
    assign fail = (state == WRONG);

    always @(posedge clk) begin

        lfsr <= {lfsr[4:0], lfsr[5] ^ lfsr[4]};

        case (state)

            WAIT: begin
                wrong <= 1'b0;
                error_timer <= 0;

                if (start && active) begin
                    state <= ENTERING;
                    lives <= 3'd3;
                    target_code <= lfsr[4:0];
                    entered_code <= 0;
                    bit_count <= 0;
                end
            end

            ENTERING: begin
                wrong <= 1'b0;

                if (!active) begin
                    state <= WAIT;
                end
                else if (clear_pulse) begin
                    entered_code <= 0;
                    bit_count <= 0;
                end
                else if ((zero_pulse || one_pulse) && bit_count < 5) begin
                    entered_code[4-bit_count] <= one_pulse;
                    bit_count <= bit_count + 1'b1;
                end
                else if (submit) begin
                    if (entered_code == target_code) begin
                        state <= SUCCESS;
                    end
                    else begin
                        lives <= lives - 1'b1;
                        entered_code <= 0;
                        bit_count <= 0;
                        error_timer <= 0;

                        if (lives <= 1) begin
                            state <= GAME_OVER;
                        end
                        else begin
                            state <= WRONG;
                        end
                    end
                end
            end

            SUCCESS: begin
                wrong <= 1'b0;

                if (!active) begin
                    state <= WAIT;
                end
            end

            WRONG: begin
                wrong <= 1'b1;

                if (error_timer == ERROR_TICKS - 1) begin
                    state <= ENTERING;
                    error_timer <= 0;
                    target_code <= lfsr[4:0];
                    entered_code <= 0;
                    bit_count <= 0;
                    wrong <= 1'b0;
                end
                else begin
                    error_timer <= error_timer + 1'b1;
                end
            end

            GAME_OVER: begin
                wrong <= 1'b0;
                error_timer <= 0;

                if (!active) begin
                    state <= WAIT;
                end
            end

            default: begin
                state <= WAIT;
            end

        endcase
    end

endmodule
