// ============================================================================
// Project: Open Photonic GPU (OPGPU-TX-v1)
// File: rtl/tb_opgpu_thermal_comp.v
// License: CC0 1.0 Universal (Public Domain / Prior Art)
// Version: 1 — Self-checking testbench for opgpu_thermal_comp.v
// ============================================================================

`timescale 1ns / 1ps

module tb_opgpu_thermal_comp;

    reg                clk;
    reg                rst_n;

    reg                pilot_valid;
    reg  signed [15:0] cos_dphi;
    reg  signed [15:0] sin_dphi;

    reg                s_axis_valid;
    reg  signed [15:0] s_axis_w_real;
    reg  signed [15:0] s_axis_w_imag;

    wire               m_axis_valid;
    wire signed [15:0] m_axis_w_comp;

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

    opgpu_thermal_comp dut (
        .clk(clk),
        .rst_n(rst_n),
        .pilot_valid(pilot_valid),
        .cos_dphi(cos_dphi),
        .sin_dphi(sin_dphi),
        .s_axis_valid(s_axis_valid),
        .s_axis_w_real(s_axis_w_real),
        .s_axis_w_imag(s_axis_w_imag),
        .m_axis_valid(m_axis_valid),
        .m_axis_w_comp(m_axis_w_comp)
    );

    // 100 MHz clock generator (10 ns period)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("opgpu_thermal_tb.vcd");
        $dumpvars(0, tb_opgpu_thermal_comp);
        fail_count = 0;

        clk = 0; rst_n = 0;
        pilot_valid = 0; cos_dphi = 0; sin_dphi = 0;
        s_axis_valid = 0; s_axis_w_real = 0; s_axis_w_imag = 0;

        $display("=== START OPGPU THERMAL COMPENSATION SIMULATION ===");

        #12 rst_n = 1;
        @(negedge clk);
        check(m_axis_valid == 1'b0, "Reset: m_axis_valid = 0");
        check(m_axis_w_comp == 16'sd0, "Reset: m_axis_w_comp = 0");

        // --- TEST 1: Identity coefficients (cos=1.0, sin=0.0) ---
        pilot_valid = 1; cos_dphi = 16'sd16384; sin_dphi = 16'sd0;
        @(negedge clk);
        pilot_valid = 0;
        s_axis_valid = 1; s_axis_w_real = 16'sd16384; s_axis_w_imag = 16'sd0;
        @(negedge clk);
        s_axis_valid = 0;
        $display("[TEST 1 - Identity] m_axis_valid = %b | m_axis_w_comp = %0d",
                 m_axis_valid, m_axis_w_comp);
        check(m_axis_valid == 1'b1, "Test 1: m_axis_valid = 1");
        check(m_axis_w_comp == 16'sd16384, "Test 1: m_axis_w_comp = 16384 (+1.0)");
        @(negedge clk);
        check(m_axis_valid == 1'b0, "Test 1: m_axis_valid clears after one cycle");
        check(m_axis_w_comp == 16'sd16384, "Test 1: output holds when input is invalid");

        // --- TEST 2: Rotation coefficients (cos = sin = 0.707) with real input ---
        pilot_valid = 1; cos_dphi = 16'sd11585; sin_dphi = 16'sd11585;
        @(negedge clk);
        pilot_valid = 0;
        s_axis_valid = 1; s_axis_w_real = 16'sd16384; s_axis_w_imag = 16'sd0;
        @(negedge clk);
        s_axis_valid = 0;
        $display("[TEST 2 - Rotation, real input] m_axis_w_comp = %0d", m_axis_w_comp);
        check(m_axis_valid == 1'b1, "Test 2: m_axis_valid = 1");
        check(m_axis_w_comp == 16'sd11585, "Test 2: m_axis_w_comp = 11585 (+0.707)");

        // --- TEST 3: Rotation coefficients with real and imaginary inputs ---
        s_axis_valid = 1; s_axis_w_real = 16'sd16384; s_axis_w_imag = 16'sd16384;
        @(negedge clk);
        s_axis_valid = 0;
        $display("[TEST 3 - Rotation, real + imaginary input] m_axis_w_comp = %0d",
                 m_axis_w_comp);
        check(m_axis_valid == 1'b1, "Test 3: m_axis_valid = 1");
        check(m_axis_w_comp == 16'sd23170, "Test 3: m_axis_w_comp = 23170 (+1.414)");

        // --- TEST 4: Negative input with identity coefficients ---
        pilot_valid = 1; cos_dphi = 16'sd16384; sin_dphi = 16'sd0;
        @(negedge clk);
        pilot_valid = 0;
        s_axis_valid = 1; s_axis_w_real = -16'sd16384; s_axis_w_imag = 16'sd0;
        @(negedge clk);
        s_axis_valid = 0;
        $display("[TEST 4 - Negative input] m_axis_w_comp = %0d", m_axis_w_comp);
        check(m_axis_valid == 1'b1, "Test 4: m_axis_valid = 1");
        check(m_axis_w_comp == -16'sd16384, "Test 4: m_axis_w_comp = -16384 (-1.0)");

        // --- TEST 5: Q4.28 sum overflows the 16-bit output slice (+2.0) ---
        pilot_valid = 1; cos_dphi = 16'sd16384; sin_dphi = 16'sd16384;
        @(negedge clk);
        pilot_valid = 0;
        s_axis_valid = 1; s_axis_w_real = 16'sd16384; s_axis_w_imag = 16'sd16384;
        @(negedge clk);
        s_axis_valid = 0;
        $display("[TEST 5 - Positive overflow] m_axis_w_comp = %0d", m_axis_w_comp);
        check(m_axis_valid == 1'b1, "Test 5: m_axis_valid = 1");
        check(m_axis_w_comp == 16'sd32767, "Test 5: saturation clamps to +32767");

        // --- TEST 6: Q4.28 sum underflows the 16-bit output slice (-4.0) ---
        pilot_valid = 1; cos_dphi = 16'sd16384; sin_dphi = 16'sd16384;
        @(negedge clk);
        pilot_valid = 0;
        s_axis_valid = 1; s_axis_w_real = 16'sh8000; s_axis_w_imag = 16'sh8000;
        @(negedge clk);
        s_axis_valid = 0;
        $display("[TEST 6 - Negative overflow] m_axis_w_comp = %0d", m_axis_w_comp);
        check(m_axis_valid == 1'b1, "Test 6: m_axis_valid = 1");
        check(m_axis_w_comp == 16'sh8000, "Test 6: saturation clamps to -32768");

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
