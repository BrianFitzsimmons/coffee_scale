/*
This module converts the signed binary values from the scale module
to Binary-Coded Decimal Valiues, more easily readable on the display
*/
module bin2BCD (
    input signed [15:0] weight_bin_i,
    output logic [15:0] weight_BCD_o
    );
    
    logic [15:0] magnitude;

    always_comb begin
        // Remove sign
        if (weight_bin_i[15]) magnitude = -weight_bin_i;
        else magnitude = weight_bin_i;

        // Show 9999 passed max value
        if (magnitude > 9999) magnitude = 9999;

        // Start every bit at zero
        weight_BCD_o = '0;

        for (int i = 15; i >= 0; i--) begin
            // Add 3 to any digit >= 5
            if (weight_BCD_o[3:0] >= 5) weight_BCD_o[3:0] = weight_BCD_o[3:0] + 4'd3;
            if (weight_BCD_o[7:4] >= 5) weight_BCD_o[7:4] = weight_BCD_o[7:4] + 4'd3;
            if (weight_BCD_o[11:8] >= 5) weight_BCD_o[11:8] = weight_BCD_o[11:8] + 4'd3;
            if (weight_BCD_o[15:12] >= 5) weight_BCD_o[15:12] = weight_BCD_o[15:12] + 4'd3;

            // Shift everything left 1 bit
            weight_BCD_o = {weight_BCD_o[14:0], magnitude[i]};
        end

    end

endmodule
