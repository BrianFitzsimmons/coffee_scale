module tm1637 #(
    parameter int clk_freq_p = 27_000_000,  // board clock (Hz)
    parameter int bit_rate_p = 100_000      // TM1637 CLK rate (Hz)
    )(
    input clk_i,
    input reset_i,
    input on_i,
    input [31:0] data_i,    // 4 segment bytes, leftmost digit in [31:24]
    output tm_clk_o,
    output tm_dio_o         // 0 = pull low, 1 = release
    );
    // ------------ State + Helper Declarations -------------
    // Declared up here because the counters below use them
    typedef enum logic [1:0] {
        START, BIT, STOP, IDLE
    } state_k;

    state_k curr_S, next_S;

    logic [0:0] last_bit;       // On the ACK clock
    logic [0:0] stop_byte;      // Current byte is followed by a STOP (bytes 0, 5, 6)
    logic [0:0] last_byte;      // In STOP: the whole update has been sent

    // ------------ Phase Tick Generator -------------
    // Produces a 1-cycle high signal 4 times per bit
    localparam int phase_cycles_lp = clk_freq_p / (4 * bit_rate_p);   // 67 at 27 MHz
    localparam int phase_width_lp  = $clog2(phase_cycles_lp);

    logic [phase_width_lp - 1:0] phase_tick_count;  // Cycles elapsed in the current phase
    logic [0:0] phase_tick;                          // High for 1 clk cycle at the end of each phase

    counter_roll #(
        .max_val_p(phase_cycles_lp - 1),
        .width_p(phase_width_lp))
    phase_tick_counter (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .up_i(1'b1),
        .down_i(1'b0),
        .count_o(phase_tick_count)
    );

    assign phase_tick = (phase_tick_count == phase_cycles_lp - 1);

    // ------------ Phase Counter (0-3) -------------
    // Which quarter of the current chunk we are in
    logic [1:0] phase;
    logic [0:0] phase_done;     // High for 1 clk cycle at the end of each chunk (START, BIT, STOP, IDLE)

    counter_roll #(
        .max_val_p(3),
        .width_p(2))
    phase_counter (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .up_i(phase_tick),
        .down_i(1'b0),
        .count_o(phase)
    );

    assign phase_done = phase_tick & (phase == 2'd3);

    // ------------ Bit Counter (0-8) -------------
    // Which bit of the current byte; 8 = ACK clock
    logic [3:0] bit_count;
    logic [0:0] bit_done;       // High at the end of each bit while sending

    assign bit_done = phase_done & (curr_S == BIT);

    counter_roll #(
        .max_val_p(8),
        .width_p(4))
    bit_counter (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .up_i(bit_done),
        .down_i(1'b0),
        .count_o(bit_count)
    );

    // ------------ Byte Counter (0-6) -------------
    // Which of the 7 bytes in a full update we are sending
    logic [2:0] byte_count;
    logic [0:0] byte_done;      // High at the end of each ACK clock

    assign byte_done = bit_done & last_bit;

    counter_roll #(
        .max_val_p(6),
        .width_p(3))
    byte_counter (
        .clk_i(clk_i),
        .reset_i(reset_i),
        .up_i(byte_done),
        .down_i(1'b0),
        .count_o(byte_count)
    );

    // ------------ FSM Helper Signals -------------
    assign last_bit  = (bit_count == 4'd8);
    assign stop_byte = (byte_count == 3'd0) | (byte_count == 3'd5) | (byte_count == 3'd6);
    // byte_count advances at the end of each ACK, so by the time we reach STOP
    // it already points at the NEXT byte. After byte 6 it wraps to 0.
    assign last_byte = (byte_count == 3'd0);

    // --------- Moore Machine ----------

    always_ff @(posedge clk_i) begin
        if (reset_i) curr_S <= IDLE;
        else curr_S <= next_S;
    end

    always_comb begin
        next_S = curr_S;

        case (curr_S)
            IDLE: if (phase_done) next_S = START;

            START: if (phase_done) next_S = BIT;

            BIT: begin
                if (phase_done & last_bit & stop_byte) next_S = STOP;
            end

            STOP: begin
                if (phase_done & last_byte) next_S = IDLE;
                else if (phase_done) next_S = START;
            end

            default: next_S = IDLE;
        endcase
    end

    // ------------ Data Latch -------------
    // Copy data_i once per update (while IDLE) so a frame never mixes old and new digits
    logic [31:0] data_r;
    logic [0:0] on_r;

    always_ff @(posedge clk_i) begin
        if (reset_i) begin
            data_r <= '0;
            on_r <= 1'b0;
        end
        else if (curr_S == IDLE) begin
            data_r <= data_i;
            on_r <= on_i;
        end
    end

    // ------------ Byte Lookup -------------
    // Which byte to send, based on byte_count
    logic [7:0] curr_byte;

    always_comb begin
        case (byte_count)
            3'd0 : curr_byte = 8'h40;                   // data command: write, auto-increment
            3'd1 : curr_byte = 8'hC0;                   // address command: start at digit 0
            3'd2 : curr_byte = data_r[31:24];           // digit 0 (leftmost)
            3'd3 : curr_byte = data_r[23:16];           // digit 1
            3'd4 : curr_byte = data_r[15:8];            // digit 2
            3'd5 : curr_byte = data_r[7:0];             // digit 3 (rightmost)
            3'd6 : curr_byte = on_r ? 8'h8F : 8'h80;    // display on, max brightness
            default : curr_byte = 8'h00;
        endcase
    end

    // ------------ Output Logic -------------
    // CLK and DIO come straight from registers so the pins never glitch.
    // DIO only ever changes in phase 1 (CLK low), except in START/STOP where
    // it changes while CLK is high on purpose.
    logic [0:0] clk_r, dio_r;

    always_ff @(posedge clk_i) begin
        if (reset_i) begin
            clk_r <= 1'b1;
            dio_r <= 1'b1;
        end
        else begin
            case (curr_S)
                IDLE: begin
                    clk_r <= 1'b1;
                    dio_r <= 1'b1;
                end

                START: begin                            // DIO falls while CLK high
                    clk_r <= 1'b1;
                    dio_r <= (phase < 2'd2);
                end

                BIT: begin                              // set DIO while low, chip reads on rise
                    clk_r <= (phase >= 2'd2);
                    if (phase == 2'd1) dio_r <= last_bit ? 1'b1 : curr_byte[bit_count[2:0]];
                end

                STOP: begin                             // DIO rises while CLK high
                    clk_r <= (phase >= 2'd2);
                    if (phase == 2'd1) dio_r <= 1'b0;
                    else if (phase == 2'd3) dio_r <= 1'b1;
                end

                default: begin
                    clk_r <= 1'b1;
                    dio_r <= 1'b1;
                end
            endcase
        end
    end

    assign tm_clk_o = clk_r;
    assign tm_dio_o = dio_r;

endmodule