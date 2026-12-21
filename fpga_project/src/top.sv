module top(
    input [0:0] clk_i,          // 27 MHz on pin 52
    input [0:0] rst_btn_i,    // Onboard button S2, active-low, pin 4

    output [5:0] led_o          // Onboard LEDs, active low, pins 10-16
    );

    logic [0:0] reset;
    logic [15:0] time_w;

    assign reset = ~rst_btn_i;

    timer timer_inst (
        .clk_i  (clk_i),
        .reset_i(reset),
        .en_i   (1'b1),      // Always running for now
        .time_o (time_w)
    );

    assign led_o = ~time_w[5:0];

endmodule
