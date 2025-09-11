module seven_seg_mux (
    input  logic       reset,
    input  logic [3:0] s0, // Input data for digit 0
    input  logic [3:0] s1, // Input data for digit 1

    output logic [6:0] seg_out,   // Segment outputs (shared by both digits)
    // output logic       an_out[1:0]  // Anode enables for each digit (common anode)
	output logic [1:0] an_out  // Anode enables for each digit (common anode)
);

    logic clk;
    logic clk_mux;
    logic [15:0] mux_counter;
    logic [3:0] s_mux;

    // Instantiate HSOSC to get the system clock
    HSOSC osc (.CLKHFPU(1'b1), .CLKHFEN(1'b1), .CLKHF(clk));

    // Create a slower clock for multiplexing.
    // 4.8 MHz / 4800 = 1 kHz refresh rate.
    // This value is arbitrary but ensures a high enough refresh rate.
    always_ff @(posedge clk or posedge reset) begin
        if (reset) mux_counter <= 16'b0;
        else mux_counter <= mux_counter + 1'b1;
    end

    // The most significant bit of the counter acts as the multiplexing select bit
    assign clk_mux = mux_counter[15];

    // Mux selects the input data to be decoded
    always_comb begin
        if (clk_mux) begin
            s_mux = s1; // Display digit 1
            an_out = 2'b10; // an_out[1] low (active)
        end else begin
            s_mux = s0; // Display digit 0
            an_out = 2'b01; // an_out[0] low (active)
        end
    end

    // Instantiate the single seven-segment decoder
    seven_seg_dec #(.ACTIVE_LOW(1'b1)) dec (
        .s(s_mux),
        .seg(seg_out)
    );

endmodule

module seven_seg_dec #(parameter ACTIVE_LOW = 1'b1) (
    input  logic [3:0] s,
    output logic [6:0] seg
);
    logic [6:0] seg_int;

    always_comb
        case (s)
            4'h0:    seg_int = 7'b0111111;
            4'h1:    seg_int = 7'b0000110;
            4'h2:    seg_int = 7'b1011011;
            4'h3:    seg_int = 7'b1001111;
            4'h4:    seg_int = 7'b1100110;
            4'h5:    seg_int = 7'b1101101;
            4'h6:    seg_int = 7'b1111101;
            4'h7:    seg_int = 7'b0000111;
            4'h8:    seg_int = 7'b1111111;
            4'h9:    seg_int = 7'b1100111;
            4'ha:    seg_int = 7'b1110111;
            4'hb:    seg_int = 7'b1111100;
            4'hc:    seg_int = 7'b0111001;
            4'hd:    seg_int = 7'b1011110;
            4'he:    seg_int = 7'b1111001;
            4'hf:    seg_int = 7'b1110001;
            default: seg_int = 7'bx; // shouldn't happen
        endcase
    
    // if ACTIVE_LOW param is set, zeros turn on the segments, so invert the bits
    if (ACTIVE_LOW) 
        assign seg = ~seg_int;
    else
        assign seg = seg_int; 

endmodule

/*
module seven_seg_multiplexer (
    input  logic         clk,          // System clock
    input  logic [3:0]   data1,        // 4-bit data for display 1
    input  logic [3:0]   data2,        // 4-bit data for display 2
    output logic [6:0]   segments_out, // Shared 7-segment outputs
    output logic         anode1,       // Enable for display 1 (active-low for common-anode)
    output logic         anode2        // Enable for display 2 (active-low for common-anode)
);

    logic slow_clk;
    logic [3:0] decoder_input;

    // Instantiate the clock divider to get a slower clock for multiplexing
    clk_divider #(
        .CLK_FREQ_HZ(50_000_000),
        .REFRESH_RATE_HZ(1000),
        .COUNTER_WIDTH(16)
    ) clk_div_inst (
        .clk(clk),
        .slow_clk(slow_clk)
    );

    // Instantiate the 7-segment decoder
    seven_seg_decoder decoder_inst (
        .data(decoder_input),
        .segments(segments_out)
    );

    // Time-multiplexing logic
    always_comb begin
        if (slow_clk == 1'b0) begin
            // Drive display 1
            anode1 = 1'b0;  // Active-low enable
            anode2 = 1'b1;  // Disable
            decoder_input = data1;
        end else begin
            // Drive display 2
            anode1 = 1'b1;  // Disable
            anode2 = 1'b0;  // Active-low enable
            decoder_input = data2;
        end
    end

endmodule

module clk_divider #(
    parameter CLK_FREQ_HZ = 50_000_000,
    parameter REFRESH_RATE_HZ = 1000,
    parameter COUNTER_WIDTH = 16
) (
    input  logic clk,
    output logic slow_clk
);

    localparam MAX_COUNT = (CLK_FREQ_HZ / REFRESH_RATE_HZ) / 2;
    logic [COUNTER_WIDTH-1:0] counter = 0;

    always_ff @(posedge clk) begin
        if (counter == MAX_COUNT - 1) begin
            counter <= 0;
            slow_clk <= ~slow_clk;
        end else begin
            counter <= counter + 1;
        end
    end

endmodule

module seven_seg_decoder (
    input  logic [3:0]  data,
    output logic [6:0]  segments
);

    // Common anode display: '0' turns on the segment
    always_comb begin
        case (data)
            4'h0: segments = 7'b1000000; // 0
            4'h1: segments = 7'b1111001; // 1
            4'h2: segments = 7'b0100100; // 2
            4'h3: segments = 7'b0110000; // 3
            4'h4: segments = 7'b0011001; // 4
            4'h5: segments = 7'b0010010; // 5
            4'h6: segments = 7'b0000010; // 6
            4'h7: segments = 7'b1111000; // 7
            4'h8: segments = 7'b0000000; // 8
            4'h9: segments = 7'b0010000; // 9
            4'hA: segments = 7'b0001000; // A
            4'hB: segments = 7'b0000011; // B
            4'hC: segments = 7'b1000110; // C
            4'hD: segments = 7'b0100001; // D
            4'hE: segments = 7'b0000110; // E
            4'hF: segments = 7'b0001110; // F
            default: segments = 7'b1111111; // Off for all other cases
        endcase
    end

endmodule
*/

