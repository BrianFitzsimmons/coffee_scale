module counter_roll #(
  parameter [31:0] max_val_p = 15,
  parameter width_p = $clog2(max_val_p + 1),
  parameter [width_p-1:0] reset_val_p = '0
  )(
  input [0:0] clk_i,
  input [0:0] reset_i,
  input [0:0] up_i,
  input [0:0] down_i,
  output logic [width_p-1:0] count_o);

  localparam [width_p-1:0] max_val_lp = max_val_p[width_p-1:0];

  always_ff @(posedge clk_i) begin
    if (reset_i) count_o <= reset_val_p;
    else if (up_i & ~down_i) begin
      if (count_o == max_val_lp) count_o <= '0;
      else count_o <= count_o + 1;
    end
    else if (down_i & ~up_i) begin
      if (count_o == 0) count_o <= max_val_lp;
      else count_o <= count_o - 1;
    end
  end

endmodule
