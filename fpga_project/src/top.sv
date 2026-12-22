module top(
    input clk_i,        // 27 MHz on pin 52
    input timer_btn,    // Onboard button S1, active-low, pin 4
    
    inout tm_dio_io,
    
    output tm_clk_o,    // TM1637 CLK, pin 31
    output [5:0] led_o  // Onboard LEDs, active low, pins 10-16
    );

    logic [0:0] timer_rst, timer_en;
    logic [15:0] time_w;
    logic tm_dio_w;

    // ----------- Timer -----------
    timer_ctrl timerfsm (
        .clk_i(clk_i),
        .btn_i(~timer_btn),

        .timer_en(timer_en),
        .timer_rst(timer_rst)
    );

    timer timer_inst (
        .clk_i  (clk_i),
        .reset_i(timer_rst),
        .en_i   (timer_en),
        .time_o (time_w)
    );

    // ----------- Timer Display -----------
    display timer_display (
        .clk_i(clk_i),
        .reset_i (1'b0),
        .digits_i(time_w),
        .colon_i (1'b1),
        .tm_clk_o(tm_clk_o),
        .tm_dio_o(tm_dio_w)
    );
    assign tm_dio_io = tm_dio_w ? 1'bz : 1'b0;   // 1 = release, 0 = pull low


    logic [15:0] weight_o;
    logic [0:0] valid_o;

    // ----------- Scale Reading -----------
    weight scale_read (
        .clk_i(clk_i),
        .reset_i(1'b0),
        .dt_i(dt_i),

        .weight_o(weight_o),
        .valid_o(valid_o)
    );

    // ----------- Scale Display -----------
    

    // ----------- LEDs -----------
    assign led_o = ~time_w[5:0];

endmodule
