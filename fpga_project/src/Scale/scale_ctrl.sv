/*
This module Consists of a call to press logic, which returns
short_press and long_press signals, which go high for 1 clk cycle.
There is then a 3-State Moore Machine, which determines the values
of on and tare outputs
*/

module scale_ctrl (
    input clk_i,
    input btn_i,

    output scale_on_o,
    output tare_o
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
        OFF, ON, TARE
    } state_k;

    state_k curr_S = OFF;
    state_k next_S;

    always_ff @(posedge clk_i) begin
        curr_S <= next_S;
    end

    always_comb begin
        next_S = curr_S;

        case (curr_S)
            OFF: if (long_press) next_S = TARE;

            ON: begin
                if (long_press) next_S = OFF;
                else if (short_press) next_S = TARE;
            end
            
            TARE: next_S = ON;

            default: next_S = OFF;
        endcase
    end

    // ------------ Outputs ------------
    assign scale_on_o = (curr_S != OFF);
    assign tare_o = (curr_S == TARE);

endmodule
