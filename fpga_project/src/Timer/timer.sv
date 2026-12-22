// This module takes i enable input, and when high, increments the time_o signal according to the real time
// to be displayed on a 4 - digit digital clock.

module timer (
    input [0:0] clk_i,
    input [0:0] reset_i,
    input [0:0] en_i,
    
    output [15:0] time_o
    );
    
    localparam int clk_freq_lp  = 27_000_000;
    localparam int tick_width_lp = $clog2(clk_freq_lp);   // 25 bits

    logic [tick_width_lp - 1:0] tick_count;    // Cycles elapsed in the current second (0 .. clk_freq_lp-1)
    logic [0:0] one_sec_tick;           // High for 1 clk cycle once per second
    logic [0:0] ten_sec_tick;
    logic [0:0] one_min_tick;
    logic [0:0] ten_min_tick;

    // ------------ Second Tick Generator -------------
    // Produces a 1-cycle high signal on tick once per second
    counter_roll #(
        .max_val_p(clk_freq_lp - 1),
        .width_p(tick_width_lp))
    tick_counter (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .up_i(en_i),
        .down_i(1'b0),
        .count_o(tick_count)
    );
    
    assign one_sec_tick = (tick_count == clk_freq_lp - 1) & en_i;

    //  ------------ Seconds Counter --------------
    //  -- One's Place --
    counter_roll #(
        .max_val_p(9),
        .width_p(4))
    second_ones_counter (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .up_i(one_sec_tick),
        .down_i(1'b0),
        .count_o(time_o[3:0])
    );

    assign ten_sec_tick = (time_o[3:0] == 4'b1001) & one_sec_tick; // High once per 10 seconds

    //  -- Ten's Place --
    counter_roll #(
        .max_val_p(5),
        .width_p(4))
    second_tens_counter (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .up_i(ten_sec_tick),
        .down_i(1'b0),
        .count_o(time_o[7:4])
    );

    assign one_min_tick = (time_o[7:4] == 4'b0101) & ten_sec_tick; // High once per minute

    //  ------------ Minutes Counter --------------
    //  -- One's Place --
    counter_roll #(
        .max_val_p(9),
        .width_p(4))
    minute_ones_counter (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .up_i(one_min_tick),
        .down_i(1'b0),
        .count_o(time_o[11:8])
    );

    assign ten_min_tick = (time_o[11:8] == 4'b1001) & one_min_tick; // High once per 10 minutes

    //  -- Ten's Place --
    counter_roll #(
        .max_val_p(5),
        .width_p(4))
    minute_tens_counter (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .up_i(ten_min_tick),
        .down_i(1'b0),
        .count_o(time_o[15:12])
    );

endmodule
