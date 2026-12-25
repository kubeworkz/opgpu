// ============================================================================
// Project: Open Photonic GPU (OPGPU-TX-v1)
// File: rtl/tb_opgpu_odd_controller.v
// License: CC0 1.0 Universal (Public Domain)
// ============================================================================
`timescale 1ns / 1ps

module tb_opgpu_odd_controller;
    reg clk = 0;
    reg rst_n = 0;
    reg reprobe = 0;
    reg rx_sig = 0;
    reg [31:0] rx_frame = 0;
    reg rx_valid = 0;

    wire tx_pilot;
    wire opt_loopback;
    wire [1:0] sys_mode;
    wire [31:0] odd_desc;
    wire [7:0] laser_dac;

    integer fail_count;

    task check;
        input condition;
        input [8*72-1:0] label;
        begin
            if (condition) begin
                $display("[PASS] %0s", label);
            end else begin
                $display("[FAIL] %0s", label);
                fail_count = fail_count + 1;
            end
        end
    endtask

    opgpu_odd_controller dut (
        .clk_100mhz(clk), .rst_n(rst_n), .reprobe_trigger(reprobe),
        .tx_pilot_en(tx_pilot), .opt_sw_loopback(opt_loopback),
        .rx_signal_detect(rx_sig), .rx_odd_raw_frame(rx_frame),
        .rx_odd_valid(rx_valid), .system_mode(sys_mode),
        .odd_descriptor(odd_desc), .laser_bias_dac(laser_dac)
    );

    always #5 clk = ~clk;

    initial begin
        fail_count = 0;
        $display("=== STARTING RTL TESTBENCH (SUITE S2) ===");
        #20 rst_n = 1;
        #10_050_000;
        $display("[TEST 1 - No tank, timeout] system_mode = 2'b%b | Loopback = %b | ODD = 0x%h | Laser DAC = 0x%h",
                 sys_mode, opt_loopback, odd_desc, laser_dac);
        check(sys_mode == 2'b10, "Test 1: system_mode = 2'b10 (cross-loopback)");
        check(opt_loopback == 1'b1, "Test 1: optical loopback = 1");
        check(odd_desc == 32'h0730_0111, "Test 1: ODD descriptor = 0x07300111");
        check(laser_dac == 8'h50, "Test 1: laser DAC = 0x50");

        reprobe = 1; #20; reprobe = 0;
        #100;
        rx_sig = 1;
        rx_frame = 32'h07_38_08_11;
        rx_valid = 1; #10; rx_valid = 0;
        #50;

        $display("[TEST 2 - 8-sheet tank] system_mode = 2'b%b | Loopback = %b | ODD = 0x%h | Laser DAC = 0x%h",
                 sys_mode, opt_loopback, odd_desc, laser_dac);
        check(sys_mode == 2'b01, "Test 2: system_mode = 2'b01 (normal tank)");
        check(opt_loopback == 1'b0, "Test 2: optical loopback = 0");
        check(odd_desc == 32'h0738_0811, "Test 2: ODD descriptor = 0x07380811");
        check(laser_dac == 8'h78, "Test 2: laser DAC = 0x78 (0x40 + 0x38)");

        if (fail_count == 0) begin
            $display("=== ALL CHECKS PASSED ===");
            $display("=== END OF SIMULATION ===");
            $finish;
        end else begin
            $display("=== %0d CHECK(S) FAILED ===", fail_count);
            $fatal(1, "Testbench failed");
        end
    end
endmodule
