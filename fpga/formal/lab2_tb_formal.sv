// lab2_tb_formal.sv
// written: Corey Hickson chickson@hmc.edu 9/7/2025
// purpose: formal verification testbench for lab2_top module
//          assert properties verify design matches expectations
//          cover  properties demonstrate interesting behavior

`define FORMAL

module lab2_tb_formal(input logic clock, reset);

    rand reg [3:0] s0, s1;
    logic    [3:0] s0dly, s1dly;
    logic    [4:0] sum;
    logic    [6:0] seg, seg0ref, seg1ref;
    logic          p0, p1;

    // DUT instance
    lab2_top #(.P(1), .CNT_WIDTH(2)) dut (.rstn(~reset), .s0(s0), .s1(s1), .sum(sum), .seg(seg), .p0(p0), .p1(p1), .clk(clock));

    // auxiliary code
    always @(posedge clock, posedge reset) begin
        if (reset) begin
            s0dly <= 0;
            s1dly <= 0;
        end else begin
            s0dly <= s0;
            s1dly <= s1;
        end
    end
    seven_seg_dec #(.ACTIVE_LOW(1'b1)) reference0 (.s(s0dly), .seg(seg0ref));
    seven_seg_dec #(.ACTIVE_LOW(1'b1)) reference1 (.s(s1dly), .seg(seg1ref));

    // assumes
    always @* assume(reset == $initstate);

    // covers
    for (genvar i = 0; i < 256; i++) begin
        always @(posedge clock)
            cover(i == {s0dly, s1dly});
    end
    
    // assert
    always @(posedge clock) begin
        if (~reset) begin
            prop_sum:          assert(sum == s0dly + s1dly);
            prop_one_power:    assert(!(p0 && p1));
            prop_alw_power:    assert(p0 || p1);
            prop_p0_toggle:    assert(!(p0 && $past(p0)));
            prop_p1_toggle:    assert(!(p1 && $past(p1)));
            if (p0) begin
                prop_seg0_ref: assert(seg == seg0ref);
            end
            if (p1) begin
                prop_seg1_ref: assert(seg == seg1ref);
            end
            prop_one_seg:      assert(seg == seg0ref || seg == seg1ref);
        end
    end

endmodule