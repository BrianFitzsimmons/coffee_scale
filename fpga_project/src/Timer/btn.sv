module btn (
    input clk_i,
    input reset_i,
    input btn_i,

    output logic [0:0] short_press,
    output logic [0:0] long_press
    );

    // Set hold cycles to 1s (27E6 cycles is 1s at 27MHz)
    localparam int hold_cycles_lp = 27_000_000;
    localparam int hold_width_lp = $clog2(hold_cycles_lp) + 1;
    // How many cycles button has been held for
    logic [hold_width_lp - 1 : 0] hold_count;

    logic [0:0] btn_safe, press, unpress;
    logic [1:0] sync_r;

    // ------------ Synchronizer ------------
    // Synchronizes button presses to the posedge of clk, and delay 1 cycle
    // to allow settling in case of metastable first bit.
    always_ff @(posedge clk_i) sync_r <= {sync_r[0], btn_i};

    // ------------ Debounce Button ------------
    debounce btn_debounce (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .button_i(sync_r[1]),
        .button_o(btn_safe)
    );

    // ------------ Press / Unpress ------------
    detect_edge btn_edge (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .button_i(btn_safe),
        .button_o(press),
        .unbutton_o(unpress)
    );

    // ------------ Short / Long Press Timing ------------
    
    counter_sat #(
        .width_p(hold_width_lp),
        .sat_val_p(hold_cycles_lp))
    hold_counter (
        .clk_i(clk_i),
        .reset_i(press),
        .up_i(btn_safe),
        .down_i(1'b0),
        .count_o(hold_count)
    );

    assign long_press = (hold_count == hold_cycles_lp - 1);
    assign short_press = unpress && (hold_count < hold_cycles_lp - 1);


endmodule
