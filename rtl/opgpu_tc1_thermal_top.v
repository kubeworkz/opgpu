// ============================================================================
// Project: Open Photonic GPU (OPGPU-TC1)
// File: rtl/opgpu_tc1_thermal_top.v
// License: CC0 1.0 Universal (Public Domain / Prior Art)
// Version: 1 — TC1 register wrapper plus thermal compensation datapath
// ============================================================================

`timescale 1ns / 1ps

module opgpu_tc1_thermal_top #(
    parameter CLK_FREQ_HZ = 100_000_000
)(
    input  wire        clk,
    input  wire        rst_n,

    input  wire [7:0]  reg_addr,
    input  wire [31:0] reg_wdata,
    input  wire        reg_we,
    output wire [31:0] reg_rdata,

    input  wire        cutoff_trip,
    input  wire        interlock_open,
    input  wire        stage_ready,
    input  wire [15:0] stage_temp_decideg,
    input  wire        stage_at_setpoint,
    input  wire        sensor_fault,
    input  wire [15:0] sensor_adc,

    input  wire        tc_pilot_valid,
    input  wire signed [15:0] tc_cos_in,
    input  wire signed [15:0] tc_sin_in,

    input  wire               s_axis_valid,
    input  wire signed [15:0] s_axis_w_real,
    input  wire signed [15:0] s_axis_w_imag,
    output wire               m_axis_valid,
    output wire signed [15:0] m_axis_w_comp,

    output wire [1:0]  state_o,
    output wire        heater_en,
    output wire        read_laser_en,
    output wire        laser_vis_en,
    output wire        laser_uv_en
);

    wire signed [15:0] tc_cos;
    wire signed [15:0] tc_sin;
    wire               tc_load;

    wire               tc_manual_en_unused;
    wire               tc_pilot_en_unused;
    wire               tc_valid_unused;
    wire [15:0]        heater_power_unused;
    wire [15:0]        pulse_width_unused;
    wire [3:0]         channel_unused;
    wire [1:0]         mode_unused;
    wire [15:0]        stage_set_unused;
    wire [15:0]        sensor_bias_unused;
    wire               sensor_bias_en_unused;

    opgpu_tc1_controller #(
        .CLK_FREQ_HZ(CLK_FREQ_HZ)
    ) u_ctrl (
        .clk(clk),
        .rst_n(rst_n),
        .reg_addr(reg_addr),
        .reg_wdata(reg_wdata),
        .reg_we(reg_we),
        .reg_rdata(reg_rdata),
        .cutoff_trip(cutoff_trip),
        .interlock_open(interlock_open),
        .stage_ready(stage_ready),
        .stage_temp_decideg(stage_temp_decideg),
        .stage_at_setpoint(stage_at_setpoint),
        .sensor_fault(sensor_fault),
        .sensor_adc(sensor_adc),
        .tc_pilot_valid(tc_pilot_valid),
        .tc_cos_in(tc_cos_in),
        .tc_sin_in(tc_sin_in),
        .tc_cos_o(tc_cos),
        .tc_sin_o(tc_sin),
        .tc_manual_en(tc_manual_en_unused),
        .tc_pilot_en(tc_pilot_en_unused),
        .tc_valid(tc_valid_unused),
        .tc_load(tc_load),
        .state_o(state_o),
        .heater_en(heater_en),
        .heater_power_mw(heater_power_unused),
        .pulse_width_us(pulse_width_unused),
        .channel_o(channel_unused),
        .mode_o(mode_unused),
        .read_laser_en(read_laser_en),
        .laser_vis_en(laser_vis_en),
        .laser_uv_en(laser_uv_en),
        .stage_set_decideg(stage_set_unused),
        .sensor_bias_mv(sensor_bias_unused),
        .sensor_bias_en(sensor_bias_en_unused)
    );

    opgpu_thermal_comp u_thermal (
        .clk(clk),
        .rst_n(rst_n),
        .pilot_valid(tc_load),
        .cos_dphi(tc_cos),
        .sin_dphi(tc_sin),
        .s_axis_valid(s_axis_valid),
        .s_axis_w_real(s_axis_w_real),
        .s_axis_w_imag(s_axis_w_imag),
        .m_axis_valid(m_axis_valid),
        .m_axis_w_comp(m_axis_w_comp)
    );

endmodule
