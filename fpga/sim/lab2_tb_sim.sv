// lab2_tb_sim.sv
// written: Corey Hickson chickson@hmc.edu 9/10/2025
// purpose: simulation based testbench for verifying clock functionality of a TDM based 7 segment display driver

`timescale 1ns / 1ns

module lab2_tb_sim;

    logic       rstn;
    logic [3:0] s0, s1;
    logic [4:0] sum;
    logic [6:0] seg;
    logic       pwr0, pwr1;

    lab2_top dut (.*);

    initial begin
        rstn = 1;
        #1;
        rstn = 0;
        #5;
        rstn = 1;

        assert(pwr0 == 1'b1) else $error("FAIL: pwr0 is initially off, expecting on!");
        #8_333_333;
        assert(pwr1 == 1'b1) else $error("FAIL: pwr1 is off after ~1/2 clk, expecting on!");
        #8_333_333;
        #8_333_333;
        #8_333_333;
        #8_333_333;
        $stop;

    end


endmodule