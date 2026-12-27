module weight (
    input clk_i,
    input reset_i,
    input tare_i,
    input dt_i,

    output sck_o,
    output logic signed [15:0] weight_o,
    output logic valid_o
    );

    logic signed [23:0] raw_o;

    assign weight_o = raw_o[19:4];

    // ----------- Sample Raw Value -----------
    hx711 #(
        .half_period_p(27)
    ) sample_scale (
        .clk_i  (clk_i),
        .reset_i(reset_i),
        .dt_i   (dt_i),
        .sck_o  (sck_o),
        .data_o (raw_o),
        .valid_o(valid_o)
    );

endmodule
