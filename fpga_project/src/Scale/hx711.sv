// Reads one 24-bit signed sample at a time from the HX711 (channel A, gain 128)

module hx711 #(parameter half_period_p = 27)    // clk cycles per SCK half period, 27 = 1 us at 27 MHz
    (
    input clk_i,
    input reset_i,
    input dt_i,                         // HX711 DT, asynchronous, low = sample ready

    output logic sck_o,                 // HX711 SCK, idles low
    output logic signed [23:0] data_o,  // latest raw sample, held until the next one
    output logic valid_o                // one-cycle pulse when data_o updates
    );

    typedef enum logic [1:0] {WAIT = 2'b00, LOW, HIGH, DONE} state_t;
    state_t curr_S = WAIT, next_S;
    logic [23:0] shift_r = '0;

    // ----------- Synchronizer -----------
    // DT is asynchronous, so pass it through two flops
    logic dt_meta = 1'b1, dt_sync = 1'b1;
    always_ff @(posedge clk_i) begin
        dt_meta <= dt_i;
        dt_sync <= dt_meta;
    end

    // Counts out each SCK half period
    logic [7:0] half_cnt = '0;
    wire half_done = (half_cnt == half_period_p - 1);
    always_ff @(posedge clk_i) begin
        if (reset_i | half_done | (curr_S == WAIT)) half_cnt <= '0;
        else half_cnt <= half_cnt + 1'b1;
    end

    // ----------- FSM -----------
     logic [4:0] bit_cnt = '0;   // SCK pulses finished so far

    always_ff @(posedge clk_i) begin
        if (reset_i) curr_S <= WAIT;
        else         curr_S <= next_S;
        sck_o <= ~reset_i & (next_S == HIGH);   // registered, so SCK can't glitch
    end

    always_comb begin
        next_S = curr_S;
        case (curr_S)
            WAIT: if (~dt_sync)  next_S = LOW;
            LOW:  if (half_done) next_S = (bit_cnt == 5'd25) ? DONE : HIGH;
            HIGH: if (half_done) next_S = LOW;
            DONE: next_S = WAIT;
        endcase
    end

    // ----------- Counter / Shift Reg / Outputs -----------
    always_ff @(posedge clk_i) begin
        if (reset_i | (curr_S == WAIT)) bit_cnt <= '0;
        else if ((curr_S == HIGH) & half_done) bit_cnt <= bit_cnt + 1;

        if ((curr_S == HIGH) & half_done & (bit_cnt < 24)) begin
            shift_r <= {shift_r[22:0], dt_sync};
        end

        if (curr_S == DONE) begin
            data_o <= shift_r;
            valid_o <= 1'b1;
        end
        else valid_o <= 1'b0;
    end

endmodule