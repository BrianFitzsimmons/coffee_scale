// This module takes the timer button as input and
// Controls the enable and reset functions for the timer
module timer_ctrl (
    input clk_i,
    input btn_i,

    output timer_en,
    output timer_rst
    );

    // ------------ Inputs ------------
    logic [0:0] short_press, long_press;

    btn press_logic (
        .clk_i(clk_i),
        .reset_i(1'b0),
        .btn_i(btn_i),

        .short_press(short_press),
        .long_press(long_press)
    );

    // ------------ FSM ------------

    typedef enum logic [1:0] {
        ZERO, RUN, PAUSE
    } state_k;

    state_k curr_S = ZERO;
    state_k next_S;

    always_ff @(posedge clk_i) begin
        curr_S <= next_S;
    end

    always_comb begin
        next_S = curr_S;

        case (curr_S)
            ZERO: if (short_press) next_S = RUN;

            RUN: begin
                if (long_press) next_S = ZERO;
                else if (short_press) next_S = PAUSE;
            end

            PAUSE: begin
                if (long_press) next_S = ZERO;
                else if (short_press) next_S = RUN;
            end

            default: next_S = ZERO;
        endcase
    end

    // ------------ Outputs ------------
    assign timer_en = (curr_S == RUN);
    assign timer_rst = (curr_S == ZERO);

endmodule
