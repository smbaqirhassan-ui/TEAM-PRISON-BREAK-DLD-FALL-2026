`timescale 1ns / 1ps
//reads VRx and VRy through the built in ADC
module joy_xadc (
    input  wire       clk,
    input  wire       vauxp6,  vauxn6,
    input  wire       vauxp14, vauxn14,
    output reg  [9:0] x = 10'd512,
    output reg  [9:0] y = 10'd512
);
    wire [15:0] do_data;
    wire        drdy, eoc;
    wire [4:0]  channel;

    XADC #(
        .INIT_40(16'h0000),
        .INIT_41(16'h21AF),
        .INIT_42(16'h0400),
        .INIT_48(16'h0000),
        .INIT_49(16'h4040),
        .INIT_4A(16'h0000),
        .INIT_4B(16'h0000),
        .INIT_4C(16'h0000),
        .INIT_4D(16'h0000),
        .INIT_4E(16'h0000),
        .INIT_4F(16'h4040)
    ) u_xadc (
        .DCLK(clk),
        .DEN(eoc),
        .DADDR({2'b00, channel}),
        .DWE(1'b0), .DI(16'h0000),
        .DO(do_data), .DRDY(drdy),
        .CHANNEL(channel), .EOC(eoc),
        .VAUXP({1'b0, vauxp14, 7'b0, vauxp6, 6'b0}),
        .VAUXN({1'b0, vauxn14, 7'b0, vauxn6, 6'b0}),
        .VP(1'b0), .VN(1'b0),
        .CONVST(1'b0), .CONVSTCLK(1'b0), .RESET(1'b0),
        .ALM(), .OT(), .BUSY(), .EOS(), .JTAGBUSY(), .JTAGLOCKED(), .JTAGMODIFIED(), .MUXADDR()
    );

    reg [4:0] ch_latched = 0;
    always @(posedge clk) begin
        if (eoc) ch_latched <= channel;
        if (drdy) begin
            if (ch_latched == 5'd22) x <= do_data[15:6];
            if (ch_latched == 5'd30) y <= do_data[15:6];
        end
    end
endmodule
