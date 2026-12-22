module counter_sat #(
    parameter width_p = 4,
    parameter [width_p-1:0] reset_val_p = '0,
    // sat_val will always be greater than reset_val_p, and less than (1<< (width_p - 1))
    parameter [width_p-1:0] sat_val_p = '0
    ) (
    input [0:0] clk_i,
    input [0:0] reset_i,
    input [0:0] up_i,
    input [0:0] down_i,
    output logic [width_p-1:0] count_o);

    logic [0:0] high_limit, low_limit;

    assign high_limit = (count_o == sat_val_p);
    assign low_limit = (count_o == '0);

    always_ff @(posedge clk_i) begin
        if (reset_i) count_o <= reset_val_p;

        else if (up_i & ~down_i & ~high_limit) count_o <= count_o + 1'b1;

        else if (~up_i & down_i & ~low_limit) count_o <= count_o - 1'b1;
    end

endmodule
