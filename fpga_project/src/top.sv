module top(
    input clk_i,        // 27 MHz on pin 52
    input timer_btn,    // Onboard button S1, active-low, pin 4
    input scale_btn,    // Onboard button S2, active-low, pin 3
    
    inout tm1_dio_io,   // Timer Display DIO, pin 32
    inout tm2_dio_io,   // Scale Display DIO, pin 49
    
    output tm1_clk_o,   // Timer Display CLK, pin 31
    output tm2_clk_o,   // Scale Display CLK, pin 48

    input  hx_dt_i,     // HX711 DT, pin 76
    output hx_sck_o,    // HX711 SCK, pin 77

    output [5:0] led_o  // Onboard LEDs, active low, pins 10-16
    );

    logic [0:0] scale_on;

    // ----------- Timer -----------
    
    logic [0:0] timer_rst, timer_en;
    logic [15:0] time_w;
    logic tm1_dio_w;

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
        .on_i(scale_on),
        .digits_i(time_w),
        .colon_i (1'b1),
        .tm_clk_o(tm1_clk_o),
        .tm_dio_o(tm1_dio_w)
    );
    assign tm1_dio_io = tm1_dio_w ? 1'bz : 1'b0;   // 1 = release, 0 = pull low


    // ----------- Scale -----------
    
    logic signed [15:0] weight_bin;
    logic [15:0] weight_BCD;
    logic [0:0] valid_o, tare, colon;
    logic tm2_dio_w;

    weight scale_read (
        .clk_i(clk_i),
        .reset_i(1'b0),
        .tare_i(tare),
        .dt_i(hx_dt_i),

        .sck_o(hx_sck_o),
        .weight_o(weight_bin),
        .valid_o(valid_o)
    );

    scale_ctrl scale_fsm (
        .clk_i(clk_i),
        .btn_i(~scale_btn),

        .scale_on_o(scale_on),
        .tare_o(tare)
    );

    bin2BCD value_conversion (
        .weight_bin_i(weight_bin),
        .weight_BCD_o(weight_BCD)
    );

    // ----------- Scale Display -----------
    display scale_display (
        .clk_i(clk_i),
        .reset_i(1'b0),
        .on_i(scale_on),
        .digits_i(weight_BCD),
        .colon_i(weight_bin[15]),   // Uses msb of signed binary value

        .tm_clk_o(tm2_clk_o),
        .tm_dio_o(tm2_dio_w)
    );
    assign tm2_dio_io = tm2_dio_w ? 1'bz : 1'b0;   // 1 = release, 0 = pull low

    // ----------- LEDs -----------
    assign led_o = ~time_w[5:0];

endmodule
