module debounce #(parameter int min_delay_p = 270_000) (
    input [0:0] clk_i,
    input [0:0] reset_i,
    input [0:0] button_i,
    output [0:0] button_o
    );

    localparam C_WIDTH = ($clog2(min_delay_p) + 1);

    logic [C_WIDTH - 1 : 0] curr_count;
    counter_sat #(.width_p(C_WIDTH), .sat_val_p(min_delay_p)) count_delay (
      .clk_i(clk_i),
      .reset_i(reset_i | ~button_i),
      .up_i(button_i),
      .down_i(1'b0),
      .count_o(curr_count)
    );

    assign button_o = (curr_count == min_delay_p[C_WIDTH - 1 : 0]);
   
endmodule
