module weight (
    input clk_i(clk_i),
    input reset_i(reset_i),
    input tar_i(tare_i),
    input dt_i(dt_i),

    output sck_o(sck_o)
    output logic [15:0] weight_o(weight_o),
    output logic valid_o(valid_o)
    );

    logic [24:0] raw_o;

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
