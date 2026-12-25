// ============================================================================
// Project: Open Photonic GPU (OPGPU-TX-v1)
// File: rtl/opgpu_thermal_comp.v
// License: CC0 1.0 Universal (Public Domain / Prior Art)
// Version: 1
// ============================================================================

`timescale 1ns / 1ps

module opgpu_thermal_comp (
    input  wire               clk,
    input  wire               rst_n,
    
    // WDM pilot tone inputs (sampled every 10-100 us from ADC)
    input  wire               pilot_valid,
    input  wire signed [15:0] cos_dphi,      // cos(Delta_Phi) in Q2.14 format (1.0 = 16384)
    input  wire signed [15:0] sin_dphi,      // sin(Delta_Phi) in Q2.14 format

    // Incoming tensor data stream (simplified AXI-Stream)
    input  wire               s_axis_valid,
    input  wire signed [15:0] s_axis_w_real, // In-phase component (weight / data)
    input  wire signed [15:0] s_axis_w_imag, // Quadrature component (0 for pure intensity)

    // Compensated stream to PAM-4 / WDM modulators
    output reg                m_axis_valid,
    output reg  signed [15:0] m_axis_w_comp
);

    // Retention registers for the inverse matrix coefficients C^-1(dphi)
    reg signed [15:0] reg_cos;
    reg signed [15:0] reg_sin;

    // 32-bit intermediate products (Q2.14 * Q2.14 = Q4.28)
    wire signed [31:0] prod_cos;
    wire signed [31:0] prod_sin;
    wire signed [31:0] sum_comp;
    wire signed [31:0] sum_shifted;
    reg  signed [15:0] comp_sat;

    // 1. Update thermal drift state from PID loop / pilot tone
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            reg_cos <= 16'sd16384; // cos(0) = 1.0 (initial identity)
            reg_sin <= 16'sd0;     // sin(0) = 0.0
        end else if (pilot_valid) begin
            reg_cos <= cos_dphi;
            reg_sin <= sin_dphi;
        end
    end

    // 2. Inverse matrix multiplication (pre-distortion in complex domain)
    //    m = W_r * cos + W_i * sin  (inverse rotation by Delta_Phi, preserving +1/-1)
    assign prod_cos = s_axis_w_real * reg_cos;
    assign prod_sin = s_axis_w_imag * reg_sin;
    assign sum_comp = prod_cos + prod_sin;

    // 3. Truncation and saturation from Q4.28 back to Q2.14 (16 bits)
    assign sum_shifted = $signed(sum_comp) >>> 14;

    always @(*) begin
        if (sum_shifted > 32'sd32767)
            comp_sat = 16'sd32767;
        else if (sum_shifted < -32'sd32768)
            comp_sat = 16'sh8000;
        else
            comp_sat = sum_shifted[15:0];
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            m_axis_valid  <= 1'b0;
            m_axis_w_comp <= 16'sd0;
        end else begin
            m_axis_valid <= s_axis_valid;
            if (s_axis_valid) begin
                // Saturated Q2.14 result (clamped to the signed 16-bit range)
                m_axis_w_comp <= comp_sat;
            end
        end
    end

endmodule
