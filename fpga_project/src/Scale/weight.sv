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
    localparam signed [16:0] cal_factor_lp = 17'sd3604;
    
    logic signed [23:0] raw_o;

    logic signed [23:0] tare_offset;
    logic signed [24:0] tare_weight;

    logic signed [41:0] corrected_weight;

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
    assign corrected_weight = tare_weight * cal_factor_lp;

    // Divide by 2^16, rounded to the nearest tenth of a gram
    always_ff @(posedge clk_i) begin
        weight_o <= 16'((corrected_weight + 42'sd32768) >>> 16);
    end

endmodule
