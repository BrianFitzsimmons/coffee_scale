// This module takes raw 16-bit inputs from timing logic and converts it into signals usable by the TM1637 Displays

module display (
    input clk_i,
    input reset_i,
    input on_i,
    input [15:0] digits_i,  // raw hex digits to be converted
    input colon_i,          // 1 = colon on

    output tm_clk_o,   // to TM1637 CLK
    output tm_dio_o    // 0 = pull DIO low, 1 = release (top turns this into 0/z)
    );

    logic [6:0] seg [3:0];

    // Converts Hex values to usable seven segment display values
    hex2ssd dig_zero ( .hex_i(digits_i[3:0]), .ssd_o(seg[0]) );
    hex2ssd dig_one ( .hex_i(digits_i[7:4]), .ssd_o(seg[1]) );
    hex2ssd dig_two ( .hex_i(digits_i[11:8]), .ssd_o(seg[2]) );
    hex2ssd dig_three ( .hex_i(digits_i[15:12]), .ssd_o(seg[3]) );


    // Enters the received hex values into the 4x8 array readable by the TM display
    logic [7:0] tm_byte [3:0];

    assign tm_byte[0] = {1'b0, seg[3]};     // minutes tens
    assign tm_byte[1] = {colon_i, seg[2]};  // minutes ones + colon
    assign tm_byte[2] = {1'b0, seg[1]};     // seconds tens
    assign tm_byte[3] = {1'b0, seg[0]};     // seconds ones

    // Wire the display
    tm1637 tm1637_inst (
        .clk_i  (clk_i),
        .reset_i(reset_i),
        .on_i(on_i),
        .data_i ({tm_byte[0], tm_byte[1], tm_byte[2], tm_byte[3]}),  // 32 bits
        .tm_clk_o(tm_clk_o),
        .tm_dio_o(tm_dio_o)
    );

endmodule
