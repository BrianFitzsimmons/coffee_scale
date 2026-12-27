module weight (
    input clk_i,
    input reset_i,
    input tare_i,
    input dt_i,

    output sck_o,
    output logic signed [15:0] weight_o,
    output logic valid_o
    );
    // Calibration: tenths of a gram per count, times 2^16
    localparam signed [16:0] scale_lp = 17'sd1214;
    
    logic signed [23:0] raw_o;

    logic signed [23:0] tare_offset;
    logic signed [23:0] tare_weight;

    assign weight_o = tare_weight[19:4];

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

    // ----------- Tare Functionality -----------
    always_ff @(posedge clk_i) begin
        if (reset_i | tare_i) tare_offset <= raw_o;
        
        tare_weight <= raw_o - tare_offset;
    end


    // ----------- Calibrate and Smooth Value -----------

endmodule
