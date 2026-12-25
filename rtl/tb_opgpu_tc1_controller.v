// ============================================================================
// Project: Open Photonic GPU (OPGPU-TC1)
// File: rtl/tb_opgpu_tc1_controller.v
// License: CC0 1.0 Universal (Public Domain / Prior Art)
// Version: 1 — Self-checking testbench for opgpu_tc1_controller.v
// ============================================================================

`timescale 1ns / 1ps

module tb_opgpu_tc1_controller;

    reg         clk;
    reg         rst_n;

    reg  [7:0]  reg_addr;
    reg  [31:0] reg_wdata;
    reg         reg_we;
    wire [31:0] reg_rdata;

    reg         cutoff_trip;
    reg         interlock_open;
    reg         stage_ready;
    reg  [15:0] stage_temp_decideg;
    reg         stage_at_setpoint;
    reg         sensor_fault;
    reg  [15:0] sensor_adc;

    reg                tc_pilot_valid;
    reg  signed [15:0] tc_cos_in;
    reg  signed [15:0] tc_sin_in;
    wire signed [15:0] tc_cos_o;
    wire signed [15:0] tc_sin_o;
    wire               tc_manual_en;
    wire               tc_pilot_en;
    wire               tc_valid;

    wire [1:0]  state_o;
    wire        heater_en;
    wire [15:0] heater_power_mw;
    wire [15:0] pulse_width_us;
    wire [3:0]  channel_o;
    wire [1:0]  mode_o;
    wire        read_laser_en;
    wire        laser_vis_en;
    wire        laser_uv_en;
    wire [15:0] stage_set_decideg;
    wire [15:0] sensor_bias_mv;
    wire        sensor_bias_en;

    integer fail_count;
    reg [31:0] rd;

    task check;
        input condition;
        input [8*80-1:0] label;
        begin
            if (condition) begin
                $display("[PASS] %0s", label);
            end else begin
                $display("[FAIL] %0s", label);
                fail_count = fail_count + 1;
            end
        end
    endtask

    task reg_write;
        input [7:0] addr;
        input [31:0] data;
        begin
            @(negedge clk);
            reg_addr = addr;
            reg_wdata = data;
            reg_we = 1'b1;
            @(negedge clk);
            reg_we = 1'b0;
        end
    endtask

    task reg_read;
        input [7:0] addr;
        output [31:0] data;
        begin
            reg_addr = addr;
            #1;
            data = reg_rdata;
        end
    endtask

    task do_reset;
        begin
            rst_n = 1'b0;
            reg_addr = 8'h00;
            reg_wdata = 32'd0;
            reg_we = 1'b0;
            cutoff_trip = 1'b0;
            interlock_open = 1'b0;
            stage_ready = 1'b1;
            stage_temp_decideg = 16'd250;
            stage_at_setpoint = 1'b1;
            sensor_fault = 1'b0;
            sensor_adc = 16'h0000;
            tc_pilot_valid = 1'b0;
            tc_cos_in = 16'sd0;
            tc_sin_in = 16'sd0;
            #22 rst_n = 1'b1;
            #10;
        end
    endtask

    opgpu_tc1_controller dut (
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
        .tc_cos_o(tc_cos_o),
        .tc_sin_o(tc_sin_o),
        .tc_manual_en(tc_manual_en),
        .tc_pilot_en(tc_pilot_en),
        .tc_valid(tc_valid),
        .state_o(state_o),
        .heater_en(heater_en),
        .heater_power_mw(heater_power_mw),
        .pulse_width_us(pulse_width_us),
        .channel_o(channel_o),
        .mode_o(mode_o),
        .read_laser_en(read_laser_en),
        .laser_vis_en(laser_vis_en),
        .laser_uv_en(laser_uv_en),
        .stage_set_decideg(stage_set_decideg),
        .sensor_bias_mv(sensor_bias_mv),
        .sensor_bias_en(sensor_bias_en)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("opgpu_tc1_controller_tb.vcd");
        $dumpvars(0, tb_opgpu_tc1_controller);
        fail_count = 0;
        clk = 0;
        rst_n = 0;
        reg_addr = 0; reg_wdata = 0; reg_we = 0;
        cutoff_trip = 0; interlock_open = 0; stage_ready = 1;
        stage_temp_decideg = 16'd250; stage_at_setpoint = 1;
        sensor_fault = 0; sensor_adc = 16'h0000;
        tc_pilot_valid = 0; tc_cos_in = 0; tc_sin_in = 0;

        $display("=== START OPGPU-TC1 CONTROLLER SIMULATION ===");

        // --- TEST 1: Reset values and reserved reads ---
        do_reset;
        reg_read(8'h00, rd);
        check((rd == 32'h0000_0010) && (state_o == 2'b00), "Reset: state INIT, stage_ready status = 1");
        check((heater_en == 1'b0) && (read_laser_en == 1'b0), "Reset: heater and read laser off");
        reg_read(8'h34, rd);
        check((rd[15:0] == 16'd250) && (stage_set_decideg == 16'd250), "Reset: stage setpoint = 25.0 C");
        reg_read(8'h48, rd);
        check((rd == 32'h0000_4000) && (tc_cos_o == 16'sd16384), "Reset: TC cos = 0x4000 (1.0 Q2.14)");
        reg_read(8'h4C, rd);
        check((rd == 32'h0000_0000) && (tc_sin_o == 16'sd0), "Reset: TC sin = 0");
        reg_read(8'h04, rd);
        check(rd == 32'h0000_0000, "REG_ODD_DESC reads 0");
        reg_read(8'h10, rd);
        check(rd == 32'h0000_0000, "REG_AUX_CTRL reads 0");
        reg_write(8'h10, 32'hFFFF_FFFF);
        reg_read(8'h10, rd);
        check((rd == 32'h0000_0000) && (laser_vis_en == 1'b0) && (laser_uv_en == 1'b0),
              "Aux laser bits stay off after write");

        // --- TEST 2: Clamps and range checks ---
        reg_write(8'h28, 32'd999);
        reg_read(8'h28, rd);
        check((rd[15:0] == 16'd100) && (heater_power_mw == 16'd100), "Heater power clamps to 100 mW");
        reg_write(8'h2C, 32'd999);
        reg_read(8'h2C, rd);
        check((rd[15:0] == 16'd20) && (pulse_width_us == 16'd20), "Pulse width clamps to 20 us");
        reg_write(8'h24, 32'd13);
        reg_read(8'h24, rd);
        check((rd[3:0] == 4'd0) && (channel_o == 4'd0), "Channel 13 is rejected");
        reg_write(8'h24, 32'd12);
        reg_read(8'h24, rd);
        check(rd[3:0] == 4'd12, "Channel 12 is accepted");
        reg_write(8'h24, 32'd1);
        reg_write(8'h3C, 32'h0001_FFFF);
        reg_read(8'h3C, rd);
        check((rd[15:0] == 16'd5000) && (rd[16] == 1'b1) &&
              (sensor_bias_mv == 16'd5000) && (sensor_bias_en == 1'b1),
              "Sensor bias clamps to 5000 mV and enables");
        reg_write(8'h34, 32'd999);
        reg_read(8'h34, rd);
        check((rd[15:0] == 16'd450) && (stage_set_decideg == 16'd450),
              "Stage setpoint clamps to 45.0 C");
        reg_write(8'h34, 32'd10);
        reg_read(8'h34, rd);
        check(rd[15:0] == 16'd200, "Stage setpoint clamps to 20.0 C");
        reg_write(8'h34, 32'd250);
        reg_write(8'h30, 32'h1388_03E7);
        reg_read(8'h30, rd);
        check((rd[31:16] == 16'd1000) && (rd[15:0] == 16'd500),
              "Train period and duty clamp");

        // --- TEST 3: Enable, stage ready, and single pulse ---
        do_reset;
        stage_ready = 1'b0;
        reg_write(8'h20, 32'h0000_0001);
        #20;
        check(state_o == 2'b00, "Enable waits for stage_ready in INIT");
        stage_ready = 1'b1;
        #20;
        check(state_o == 2'b01, "Stage ready moves state to ACTIVE");

        reg_write(8'h24, 32'd1);
        reg_write(8'h28, 32'd100);
        reg_write(8'h2C, 32'd5);
        reg_write(8'h20, 32'h0000_010B);
        check(state_o == 2'b01, "Single pulse: state is ACTIVE");
        reg_read(8'h00, rd);
        check(rd[5] == 1'b1, "Single pulse: busy = 1");
        check((heater_en == 1'b1) && (read_laser_en == 1'b1),
              "Single pulse: heater and read laser enabled");
        check((heater_power_mw == 16'd100) && (pulse_width_us == 16'd5),
              "Single pulse: 100 mW, 5 us");
        #6000;
        check(heater_en == 1'b0, "Single pulse ends after pulse width");
        reg_read(8'h00, rd);
        check((rd[5] == 1'b0) && (rd[1:0] == 2'b01), "Busy clears, state stays ACTIVE");
        check(read_laser_en == 1'b1, "Read laser stays on");

        // --- TEST 4: Duty train and stop ---
        reg_write(8'h30, (32'd10 << 16) | 32'd30);
        reg_write(8'h20, 32'h0000_0105);
        check(heater_en == 1'b1, "Duty train starts in on phase");
        #500;
        check(heater_en == 1'b0, "Duty train is off outside the on time");
        reg_read(8'h00, rd);
        check(rd[5] == 1'b1, "Duty train busy = 1");
        reg_write(8'h20, 32'h0000_0205);
        reg_read(8'h00, rd);
        check(rd[5] == 1'b0, "Stop clears busy");
        check((heater_en == 1'b0) && (state_o == 2'b01), "Stop turns heater off, stays ACTIVE");

        // --- TEST 5: Interlock gating and latched state ---
        interlock_open = 1'b1;
        #1;
        check((heater_en == 1'b0) && (read_laser_en == 1'b0), "Interlock gates outputs at once");
        #20;
        check(state_o == 2'b11, "Interlock enters SAFETY_CUTOFF");
        reg_read(8'h00, rd);
        check((rd[1:0] == 2'b11) && (rd[3] == 1'b1), "Status shows SAFETY_CUTOFF and interlock_open");
        interlock_open = 1'b0;
        #20;
        check(state_o == 2'b11, "Interlock state stays latched");
        reg_write(8'h20, 32'h0000_0001);
        #20;
        check(state_o == 2'b11, "Register write cannot leave SAFETY_CUTOFF");

        // --- TEST 6: Cut-off trip gating and latch ---
        do_reset;
        reg_write(8'h24, 32'd1);
        reg_write(8'h28, 32'd100);
        reg_write(8'h2C, 32'd20);
        reg_write(8'h20, 32'h0000_010B);
        #20;
        check(heater_en == 1'b1, "Single pulse active before cut-off");
        cutoff_trip = 1'b1;
        #1;
        check((heater_en == 1'b0) && (read_laser_en == 1'b0), "Cut-off gates outputs at once");
        #20;
        check(state_o == 2'b11, "Cut-off enters SAFETY_CUTOFF");
        reg_read(8'h00, rd);
        check((rd[1:0] == 2'b11) && (rd[2] == 1'b1) && (rd[5] == 1'b0),
              "Status shows cut-off latch, busy clears");
        cutoff_trip = 1'b0;
        #40;
        reg_read(8'h00, rd);
        check((rd[1:0] == 2'b11) && (rd[2] == 1'b1),
              "Cut-off state and trip bit stay latched after input clears");
        reg_write(8'h20, 32'h0000_0000);
        #20;
        check(state_o == 2'b11, "Disable write cannot clear latched cut-off");
        reg_read(8'h00, rd);
        check(rd[2] == 1'b1, "Cut-off trip bit stays set");

        // --- TEST 7: Sensor fault latch ---
        do_reset;
        reg_write(8'h20, 32'h0000_0001);
        #20;
        sensor_fault = 1'b1;
        #20;
        reg_read(8'h00, rd);
        check((rd[1:0] == 2'b11) && (rd[6] == 1'b1), "Sensor fault enters SAFETY_CUTOFF");
        sensor_fault = 1'b0;
        #20;
        check(state_o == 2'b11, "Sensor fault state stays latched");

        // --- TEST 8: Start gating with invalid channel or mode ---
        do_reset;
        reg_write(8'h24, 32'd0);
        reg_write(8'h28, 32'd100);
        reg_write(8'h2C, 32'd5);
        reg_write(8'h20, 32'h0000_010B);
        reg_read(8'h00, rd);
        check((heater_en == 1'b0) && (rd[5] == 1'b0), "Start ignored with no valid channel");
        reg_write(8'h24, 32'd1);
        reg_write(8'h20, 32'h0000_0101);
        reg_read(8'h00, rd);
        check((heater_en == 1'b0) && (rd[5] == 1'b0), "Start ignored in idle mode");

        // --- TEST 9: Stage and sensor readback ---
        stage_temp_decideg = 16'd300;
        stage_at_setpoint = 1'b1;
        sensor_adc = 16'hABCD;
        reg_read(8'h38, rd);
        check(rd == 32'h0001_012C, "REG_STAGE_TEMP = 30.0 C, at_setpoint = 1");
        reg_read(8'h40, rd);
        check(rd == 32'h0000_ABCD, "REG_SENSOR_DATA reads sensor ADC code");
        stage_at_setpoint = 1'b0;
        reg_read(8'h38, rd);
        check(rd[16] == 1'b0, "REG_STAGE_TEMP at_setpoint follows input");

        // --- TEST 10: Thermal compensation registers ---
        do_reset;
        reg_write(8'h48, 32'h0000_2000);
        reg_write(8'h4C, 32'h0000_1000);
        check((tc_cos_o == 16'sd8192) && (tc_sin_o == 16'sd4096),
              "Software TC coefficients load in non-manual mode");
        reg_write(8'h44, 32'h0000_0001);
        tc_cos_in = 16'sd11585;
        tc_sin_in = 16'sd11585;
        @(negedge clk);
        tc_pilot_valid = 1'b1;
        @(negedge clk);
        tc_pilot_valid = 1'b0;
        reg_read(8'h48, rd);
        check((rd[15:0] == 16'd11585) && (tc_cos_o == 16'sd11585),
              "Pilot update writes TC cos");
        reg_read(8'h4C, rd);
        check((rd[15:0] == 16'd11585) && (tc_sin_o == 16'sd11585),
              "Pilot update writes TC sin");
        check((tc_valid == 1'b1) && (tc_pilot_en == 1'b1) && (tc_manual_en == 1'b0),
              "TC valid and control flags set");
        reg_write(8'h44, 32'h0000_0003);
        tc_cos_in = 16'sd16384;
        tc_sin_in = 16'sd0;
        @(negedge clk);
        tc_pilot_valid = 1'b1;
        @(negedge clk);
        tc_pilot_valid = 1'b0;
        check((tc_cos_o == 16'sd11585) && (tc_sin_o == 16'sd11585),
              "Manual mode ignores pilot update");
        reg_write(8'h48, 32'h0000_1234);
        reg_write(8'h4C, 32'h0000_4321);
        check((tc_cos_o == 16'sd4660) && (tc_sin_o == 16'sd17185),
              "Software writes work in manual mode");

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
