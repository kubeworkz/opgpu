// ============================================================================
// Project: Open Photonic GPU (OPGPU-TC1)
// File: rtl/opgpu_tc1_controller.v
// License: CC0 1.0 Universal (Public Domain / Prior Art)
// Version: 1 — TC1 fixture controller register wrapper
// ============================================================================

`timescale 1ns / 1ps

module opgpu_tc1_controller #(
    parameter CLK_FREQ_HZ = 100_000_000
)(
    input  wire        clk,
    input  wire        rst_n,

    // Simple register bus (same timing as the ODD controller v2 BAR0 port)
    input  wire [7:0]  reg_addr,
    input  wire [31:0] reg_wdata,
    input  wire        reg_we,
    output reg  [31:0] reg_rdata,

    // Fixture status inputs
    input  wire        cutoff_trip,
    input  wire        interlock_open,
    input  wire        stage_ready,
    input  wire [15:0] stage_temp_decideg,
    input  wire        stage_at_setpoint,
    input  wire        sensor_fault,
    input  wire [15:0] sensor_adc,

    // Thermal compensation interface
    input  wire        tc_pilot_valid,
    input  wire signed [15:0] tc_cos_in,
    input  wire signed [15:0] tc_sin_in,
    output wire signed [15:0] tc_cos_o,
    output wire signed [15:0] tc_sin_o,
    output wire        tc_manual_en,
    output wire        tc_pilot_en,
    output wire        tc_valid,
    output wire        tc_load,

    // Fixture driver outputs
    output wire [1:0]  state_o,
    output wire        heater_en,
    output wire [15:0] heater_power_mw,
    output wire [15:0] pulse_width_us,
    output wire [3:0]  channel_o,
    output wire [1:0]  mode_o,
    output wire        read_laser_en,
    output wire        laser_vis_en,
    output wire        laser_uv_en,
    output wire [15:0] stage_set_decideg,
    output wire [15:0] sensor_bias_mv,
    output wire        sensor_bias_en
);

    localparam [1:0] ST_INIT          = 2'b00;
    localparam [1:0] ST_ACTIVE        = 2'b01;
    localparam [1:0] ST_SAFETY_CUTOFF = 2'b11;

    localparam integer CYCLES_PER_US_RAW = CLK_FREQ_HZ / 1_000_000;
    localparam integer CYCLES_PER_US = (CYCLES_PER_US_RAW > 0) ? CYCLES_PER_US_RAW : 1;

    reg [1:0]  state;
    reg        cutoff_latched;
    reg        busy_r;

    reg        ctrl_enable;
    reg [1:0]  ctrl_mode;
    reg        ctrl_read_req;

    reg [3:0]  channel;
    reg [15:0] heater_power;
    reg [15:0] pulse_width;
    reg [15:0] train_duty;
    reg [15:0] train_period;
    reg [15:0] stage_set;
    reg [15:0] sensor_bias;
    reg        sensor_bias_en_r;

    reg        tc_ctrl_pilot;
    reg        tc_ctrl_manual;
    reg        tc_valid_r;
    reg [15:0] tc_cos_r;
    reg [15:0] tc_sin_r;
    reg        tc_load_r;

    reg        pulse_active;
    reg        train_active;
    reg [31:0] pulse_cnt;
    reg [31:0] train_cnt;

    wire fault_now = cutoff_trip | interlock_open | sensor_fault;
    wire safety_ok = ~(fault_now | cutoff_latched);

    wire       wr_ctrl = reg_we && (reg_addr == 8'h20);
    wire       start_req = wr_ctrl && reg_wdata[8];
    wire       stop_req  = wr_ctrl && reg_wdata[9];
    wire       enable_eff = wr_ctrl ? reg_wdata[0] : ctrl_enable;
    wire [1:0] mode_eff = wr_ctrl ? reg_wdata[2:1] : ctrl_mode;
    wire       ch_valid = (channel >= 4'd1) && (channel <= 4'd12);

    wire [31:0] train_period_cycles = {16'd0, train_period} * CYCLES_PER_US;
    wire [31:0] train_threshold = train_period_cycles * {16'd0, train_duty};
    wire [31:0] train_phase = train_cnt * 32'd1000;
    wire        train_on_phase = train_active && (train_phase < train_threshold);

    // Pilot update is ignored while manual mode is enabled.
    wire pilot_update = tc_ctrl_pilot && !tc_ctrl_manual && tc_pilot_valid;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_INIT;
            cutoff_latched <= 1'b0;
            busy_r <= 1'b0;
            ctrl_enable <= 1'b0;
            ctrl_mode <= 2'b00;
            ctrl_read_req <= 1'b0;
            channel <= 4'd0;
            heater_power <= 16'd0;
            pulse_width <= 16'd0;
            train_duty <= 16'd0;
            train_period <= 16'd0;
            stage_set <= 16'd250;
            sensor_bias <= 16'd0;
            sensor_bias_en_r <= 1'b0;
            tc_ctrl_pilot <= 1'b0;
            tc_ctrl_manual <= 1'b0;
            tc_valid_r <= 1'b0;
            tc_load_r <= 1'b0;
            tc_cos_r <= 16'd16384;
            tc_sin_r <= 16'd0;
            pulse_active <= 1'b0;
            train_active <= 1'b0;
            pulse_cnt <= 32'd0;
            train_cnt <= 32'd0;
        end else begin
            if (cutoff_trip)
                cutoff_latched <= 1'b1;

            tc_load_r <= 1'b0;

            // Register writes.
            if (reg_we) begin
                case (reg_addr)
                    8'h20: begin
                        ctrl_enable <= reg_wdata[0];
                        ctrl_mode <= reg_wdata[2:1];
                        ctrl_read_req <= reg_wdata[3];
                    end
                    8'h24: begin
                        if ((reg_wdata[3:0] >= 4'd1) && (reg_wdata[3:0] <= 4'd12))
                            channel <= reg_wdata[3:0];
                        else
                            channel <= 4'd0;
                    end
                    8'h28: heater_power <= (reg_wdata[15:0] > 16'd100) ? 16'd100 : reg_wdata[15:0];
                    8'h2C: pulse_width <= (reg_wdata[15:0] > 16'd20) ? 16'd20 : reg_wdata[15:0];
                    8'h30: begin
                        train_duty <= (reg_wdata[15:0] > 16'd500) ? 16'd500 : reg_wdata[15:0];
                        train_period <= (reg_wdata[31:16] > 16'd1000) ? 16'd1000 : reg_wdata[31:16];
                    end
                    8'h34: begin
                        if (reg_wdata[15:0] < 16'd200)
                            stage_set <= 16'd200;
                        else if (reg_wdata[15:0] > 16'd450)
                            stage_set <= 16'd450;
                        else
                            stage_set <= reg_wdata[15:0];
                    end
                    8'h3C: begin
                        sensor_bias <= (reg_wdata[15:0] > 16'd5000) ? 16'd5000 : reg_wdata[15:0];
                        sensor_bias_en_r <= reg_wdata[16];
                    end
                    8'h44: begin
                        tc_ctrl_pilot <= reg_wdata[0];
                        tc_ctrl_manual <= reg_wdata[1];
                    end
                    8'h48: begin
                        if (!pilot_update) begin
                            tc_cos_r <= reg_wdata[15:0];
                            tc_load_r <= 1'b1;
                        end
                    end
                    8'h4C: begin
                        if (!pilot_update) begin
                            tc_sin_r <= reg_wdata[15:0];
                            tc_load_r <= 1'b1;
                        end
                    end
                    default: ; // 0x10 aux control and reserved addresses are ignored.
                endcase
            end

            // Thermal compensation pilot update.
            if (pilot_update) begin
                tc_cos_r <= tc_cos_in;
                tc_sin_r <= tc_sin_in;
                tc_valid_r <= 1'b1;
                tc_load_r <= 1'b1;
            end

            // Pulse and train timing.
            if (pulse_active) begin
                if (pulse_cnt <= 32'd1) begin
                    pulse_active <= 1'b0;
                    pulse_cnt <= 32'd0;
                    busy_r <= 1'b0;
                end else begin
                    pulse_cnt <= pulse_cnt - 32'd1;
                end
            end
            if (train_active) begin
                if (train_cnt + 32'd1 >= train_period_cycles)
                    train_cnt <= 32'd0;
                else
                    train_cnt <= train_cnt + 32'd1;
            end

            // State machine, safety gating, start and stop.
            if (fault_now || cutoff_latched || (state == ST_SAFETY_CUTOFF)) begin
                state <= ST_SAFETY_CUTOFF;
                pulse_active <= 1'b0;
                train_active <= 1'b0;
                busy_r <= 1'b0;
                pulse_cnt <= 32'd0;
                train_cnt <= 32'd0;
            end else if (stop_req) begin
                pulse_active <= 1'b0;
                train_active <= 1'b0;
                busy_r <= 1'b0;
                pulse_cnt <= 32'd0;
                train_cnt <= 32'd0;
                if (!enable_eff)
                    state <= ST_INIT;
            end else if (!enable_eff) begin
                state <= ST_INIT;
                pulse_active <= 1'b0;
                train_active <= 1'b0;
                busy_r <= 1'b0;
                pulse_cnt <= 32'd0;
                train_cnt <= 32'd0;
            end else begin
                if ((state == ST_INIT) && stage_ready)
                    state <= ST_ACTIVE;

                if (start_req && !busy_r && ch_valid && (heater_power != 16'd0) &&
                    ((mode_eff == 2'b01) || (mode_eff == 2'b10))) begin
                    if (mode_eff == 2'b01) begin
                        if (pulse_width != 16'd0) begin
                            state <= ST_ACTIVE;
                            pulse_active <= 1'b1;
                            train_active <= 1'b0;
                            busy_r <= 1'b1;
                            pulse_cnt <= {16'd0, pulse_width} * CYCLES_PER_US;
                            train_cnt <= 32'd0;
                        end
                    end else begin
                        if ((train_duty != 16'd0) && (train_period != 16'd0)) begin
                            state <= ST_ACTIVE;
                            pulse_active <= 1'b0;
                            train_active <= 1'b1;
                            busy_r <= 1'b1;
                            pulse_cnt <= 32'd0;
                            train_cnt <= 32'd0;
                        end
                    end
                end
            end
        end
    end

    always @(*) begin
        case (reg_addr)
            8'h00: reg_rdata = {25'd0, sensor_fault, busy_r, stage_ready,
                                interlock_open, cutoff_latched, state};
            8'h20: reg_rdata = {28'd0, ctrl_read_req, ctrl_mode, ctrl_enable};
            8'h24: reg_rdata = {28'd0, channel};
            8'h28: reg_rdata = {16'd0, heater_power};
            8'h2C: reg_rdata = {16'd0, pulse_width};
            8'h30: reg_rdata = {train_period, train_duty};
            8'h34: reg_rdata = {16'd0, stage_set};
            8'h38: reg_rdata = {15'd0, stage_at_setpoint, stage_temp_decideg};
            8'h3C: reg_rdata = {15'd0, sensor_bias_en_r, sensor_bias};
            8'h40: reg_rdata = {16'd0, sensor_adc};
            8'h44: reg_rdata = {29'd0, tc_valid_r, tc_ctrl_manual, tc_ctrl_pilot};
            8'h48: reg_rdata = {16'd0, tc_cos_r};
            8'h4C: reg_rdata = {16'd0, tc_sin_r};
            default: reg_rdata = 32'h0000_0000;
        endcase
    end

    assign state_o = state;
    assign heater_en = (state == ST_ACTIVE) && ctrl_enable && ch_valid &&
                       (heater_power != 16'd0) && safety_ok &&
                       (pulse_active || train_on_phase);
    assign heater_power_mw = heater_power;
    assign pulse_width_us = pulse_width;
    assign channel_o = channel;
    assign mode_o = ctrl_mode;
    assign read_laser_en = ctrl_read_req && (state == ST_ACTIVE) && ctrl_enable && safety_ok;
    assign laser_vis_en = 1'b0;
    assign laser_uv_en = 1'b0;
    assign stage_set_decideg = stage_set;
    assign sensor_bias_mv = sensor_bias;
    assign sensor_bias_en = sensor_bias_en_r;
    assign tc_cos_o = tc_cos_r;
    assign tc_sin_o = tc_sin_r;
    assign tc_manual_en = tc_ctrl_manual;
    assign tc_pilot_en = tc_ctrl_pilot;
    assign tc_valid = tc_valid_r;
    assign tc_load = tc_load_r;

endmodule
