// lab2_top.sv
// written: Corey Hickson chickson@hmc.edu 9/7/2025
// Purpose: time divison multiplex two 4-bit inputs, displaying both on 7-segment displays using a single decoder and the sum on 5 LEDs

module lab2_top #(parameted P = 24'd42) (
    input  logic       rstn,
    input  logic [3:0] s0, s1,
    output logic [4:0] sum,
    output logic [6:0] seg,
    output logic       p0, p1
);

    logic        clk, sel;
    logic [6:0]  preSeg;
    logic [4:0]  preSum;
    logic [3:0]  sMuxed;
    logic [23:0] count;

    HSOSC osc (.CLKHFPU(1'b1), .CLKHFEN(1'b1), .CLKHF(clk));

    always_ff @(posedge clk, negedge rstn) begin
        if (~rstn) count = 32'b0;
        else begin
            count = count + P;
        end
    end
    
    assign clk = count[23];
    assign sel = count[22];

    assign sMuxed = sel ? s1 : s0;
    assign preSum = s0 + s1;
    seven_seg_dec #(ACTIVE_LOW = 1'b1) dec (.s(sMuxed), .seg(preSeg));

    always_ff @(posedge clk) begin
        seg <= preseg;
        sum <= preSum;
    end

    assign p0 = sel;
    assign p1 = ~sel

endmodule