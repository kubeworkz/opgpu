// ============================================================================
// Project: Open Photonic GPU (OPGPU-TC1)
// File: rtl/tb_opgpu_tc1_thermal_top.v
// License: CC0 1.0 Universal (Public Domain / Prior Art)
// Version: 1 — End-to-end testbench for opgpu_tc1_thermal_top.v
// ============================================================================

`timescale 1ns / 1ps

module tb_opgpu_tc1_thermal_top;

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

    reg                s_axis_valid;
    reg  signed [15:0] s_axis_w_real;
    reg  signed [15:0] s_axis_w_imag;
    wire               m_axis_valid;
    wire signed [15:0] m_axis_w_comp;

    wire [1:0]  state_o;
    wire        heater_en;
    wire        read_laser_en;
    wire        laser_vis_en;
    wire        laser_uv_en;

    integer fail_count;
    reg [31:0] rd;

    task check;
        input condition;
        input [8*84-1:0] label;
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

    task pilot_update;
        input signed [15:0] cos_value;
        input signed [15:0] sin_value;
        begin
            tc_cos_in = cos_value;
            tc_sin_in = sin_value;
            @(negedge clk);
            tc_pilot_valid = 1'b1;
            @(negedge clk);
            tc_pilot_valid = 1'b0;
        end
    endtask

    task send_sample;
        input signed [15:0] re;
        input signed [15:0] im;
        begin
            @(negedge clk);
            s_axis_valid = 1'b1;
            s_axis_w_real = re;
            s_axis_w_imag = im;
            @(negedge clk);
            s_axis_valid = 1'b0;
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
            s_axis_valid = 1'b0;
            s_axis_w_real = 16'sd0;
            s_axis_w_imag = 16'sd0;
            #22 rst_n = 1'b1;
            #10;
        end
    endtask

    opgpu_tc1_thermal_top dut (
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
        .s_axis_valid(s_axis_valid),
        .s_axis_w_real(s_axis_w_real),
        .s_axis_w_imag(s_axis_w_imag),
        .m_axis_valid(m_axis_valid),
        .m_axis_w_comp(m_axis_w_comp),
        .state_o(state_o),
        .heater_en(heater_en),
        .read_laser_en(read_laser_en),
        .laser_vis_en(laser_vis_en),
        .laser_uv_en(laser_uv_en)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("opgpu_tc1_thermal_top_tb.vcd");
        $dumpvars(0, tb_opgpu_tc1_thermal_top);
        fail_count = 0;
        clk = 0;
        rst_n = 0;
        reg_addr = 0; reg_wdata = 0; reg_we = 0;
        cutoff_trip = 0; interlock_open = 0; stage_ready = 1;
        stage_temp_decideg = 16'd250; stage_at_setpoint = 1;
        sensor_fault = 0; sensor_adc = 16'h0000;
        tc_pilot_valid = 0; tc_cos_in = 0; tc_sin_in = 0;
        s_axis_valid = 0; s_axis_w_real = 0; s_axis_w_imag = 0;

        $display("=== START OPGPU-TC1 THERMAL TOP SIMULATION ===");

        // --- TEST 1: Reset identity coefficients drive the datapath ---
        do_reset;
        reg_read(8'h48, rd);
        check(rd == 32'h0000_4000, "Reset: REG_TC_COS = 0x4000");
        send_sample(16'sd16384, 16'sd0);
        check(m_axis_valid == 1'b1, "Reset: m_axis_valid = 1");
        check(m_axis_w_comp == 16'sd16384, "Reset identity: output = +1.0 Q2.14");
        @(negedge clk);
        check(m_axis_valid == 1'b0, "m_axis_valid clears after one cycle");

        // --- TEST 2: Software cos/sin registers drive the datapath ---
        reg_write(8'h48, 32'h0000_2D41);
        reg_write(8'h4C, 32'h0000_2D41);
        send_sample(16'sd16384, 16'sd0);
        check(m_axis_w_comp == 16'sd11585, "Register cos=0.707: output = 11585");
        send_sample(16'sd16384, 16'sd16384);
        check(m_axis_w_comp == 16'sd23170, "Register cos=sin=0.707: output = 23170");

        // --- TEST 3: Pilot update loads registers and datapath ---
        reg_write(8'h44, 32'h0000_0001);
        pilot_update(16'sd0, 16'sd16384);
        reg_read(8'h48, rd);
        check(rd[15:0] == 16'd0, "Pilot update: REG_TC_COS = 0");
        reg_read(8'h4C, rd);
        check(rd[15:0] == 16'd16384, "Pilot update: REG_TC_SIN = 16384");
        send_sample(16'sd4096, 16'sd8192);
        check(m_axis_w_comp == 16'sd8192, "Pilot sin=1.0 input: imag 8192 -> 8192");

        // --- TEST 4: Manual mode software writes drive the datapath ---
        reg_write(8'h44, 32'h0000_0003);
        reg_write(8'h48, 32'h0000_4000);
        reg_write(8'h4C, 32'h0000_0000);
        send_sample(16'sd8192, 16'sd8192);
        check(m_axis_w_comp == 16'sd8192, "Manual cos=1.0, sin=0: real 8192 -> 8192");
        pilot_update(16'sd0, 16'sd0);
        send_sample(16'sd8192, 16'sd0);
        check(m_axis_w_comp == 16'sd8192, "Manual mode ignores pilot update in datapath");

        // --- TEST 5: Saturation still holds through the integrated top ---
        reg_write(8'h48, 32'h0000_4000);
        reg_write(8'h4C, 32'h0000_4000);
        send_sample(16'sd16384, 16'sd16384);
        check(m_axis_w_comp == 16'sd32767, "Integrated saturation clamps to +32767");

        // --- TEST 6: Safety gating through the top ---
        reg_write(8'h24, 32'd1);
        reg_write(8'h28, 32'd100);
        reg_write(8'h2C, 32'd5);
        reg_write(8'h20, 32'h0000_010B);
        check((heater_en == 1'b1) && (read_laser_en == 1'b1), "Top: heater and read laser enabled");
        check((laser_vis_en == 1'b0) && (laser_uv_en == 1'b0), "Top: auxiliary lasers stay off");
        cutoff_trip = 1'b1;
        #1;
        check((heater_en == 1'b0) && (read_laser_en == 1'b0), "Top: cut-off gates outputs at once");
        #20;
        check(state_o == 2'b11, "Top: cut-off enters SAFETY_CUTOFF");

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
