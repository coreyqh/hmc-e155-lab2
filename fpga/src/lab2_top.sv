// lab2_top.sv
// written: Corey Hickson chickson@hmc.edu 9/7/2025
// Purpose: time divison multiplex two 4-bit inputs, displaying both on 7-segment displays using a single decoder and the sum on 5 LEDs

module lab2_top #(parameter P = 42, parameter CNT_WIDTH = 24) (
`ifdef FORMAL
    input  logic       clk,    // external clock for formal verification only
`endif
    input  logic       rstn,
    input  logic [3:0] s0, s1,
    output logic [4:0] sum,
    output logic [6:0] seg,
    output logic       pwr0, pwr1
);

    logic                 sel;
    logic [6:0]           preSeg;
    logic [4:0]           preSum;
    logic [3:0]           sMuxed;
    logic [CNT_WIDTH-1:0] count;

`ifndef FORMAL
    logic preClk, clk;
    HSOSC osc (.CLKHFPU(1'b1), .CLKHFEN(1'b1), .CLKHF(preClk));
    always_ff @(posedge preClk, negedge rstn) begin
        if (~rstn) count = {CNT_WIDTH{1'b0}};
        else begin
            count = count + P[CNT_WIDTH-1:0];
        end
    end
    assign clk = count[CNT_WIDTH-1];
`endif
    
    always @(posedge clk, negedge rstn) begin
       if (~rstn) sel <= 1'b0; 
       else       sel <= ~sel;
    end

    assign sMuxed = sel ? s1 : s0;
    assign preSum = s0 + s1;
    seven_seg_dec #(.ACTIVE_LOW(1'b1)) dec (.s(sMuxed), .seg(preSeg));

    always_ff @(posedge clk, negedge rstn) begin
        if(~rstn) begin
            seg <= 7'h40; // display 0 by default
            sum <= 7'b0;
        end else begin
            seg <= preSeg;
            sum <= preSum;
        end
    end

    assign pwr0 = ~sel;
    assign pwr1 = sel;

endmodule