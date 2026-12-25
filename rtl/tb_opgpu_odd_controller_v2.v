// ============================================================================
// Project: Open Photonic GPU (OPGPU-TX-v1)
// File: rtl/tb_opgpu_odd_controller_v2.tb
// License: CC0 1.0 Universal (Public Domain / Prior Art)
// Version: 2 — Testbench for opgpu_odd_controller_v2.v
// ============================================================================

`timescale 1ns / 1ps

module tb_opgpu_odd_controller_v2;

    reg         clk;
    reg         rst_n;
    reg  [7:0]  bar0_addr;
    reg  [31:0] bar0_wdata;
    reg         bar0_we;
    wire [31:0] bar0_rdata;

    wire        odd_pilot_pulse;
    reg         odd_rx_valid;
    reg  [31:0] odd_rx_descriptor;
    wire        cross_loopback_en;
    wire        laser_main_en;
    wire        laser_vis_en;
    wire        laser_uv_en;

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

    // Instance with accelerated timeout (100 cycles) for fast simulation
    opgpu_odd_controller_v2 #(
        .CLK_FREQ_HZ(100_000),
        .TIMEOUT_MS(1)         // 100 clock cycles
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .bar0_addr(bar0_addr),
        .bar0_wdata(bar0_wdata),
        .bar0_we(bar0_we),
        .bar0_rdata(bar0_rdata),
        .odd_pilot_pulse(odd_pilot_pulse),
        .odd_rx_valid(odd_rx_valid),
        .odd_rx_descriptor(odd_rx_descriptor),
        .cross_loopback_en(cross_loopback_en),
        .laser_main_en(laser_main_en),
        .laser_vis_en(laser_vis_en),
        .laser_uv_en(laser_uv_en)
    );

    // 100 MHz clock generator (10 ns period)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("opgpu_sim.vcd");
        $dumpvars(0, tb_opgpu_odd_controller_v2);
        fail_count = 0;

        // Initialization
        clk = 0; rst_n = 0;
        bar0_addr = 0; bar0_wdata = 0; bar0_we = 0;
        odd_rx_valid = 0; odd_rx_descriptor = 32'd0;

        $display("=== START OPGPU-TX FIRMWARE SIMULATION ===");

        // --- SCENARIO A: Boot with no tank connected ---
        #20 rst_n = 1;
        #1200; // Wait for the timeout to expire (1000 ns)
        bar0_addr = 8'h00; #10;
        $display("[SCENARIO A - No Tank] REG_SYS_STATUS = 2'b%b | CrossLoopback = %b",
                 bar0_rdata[1:0], cross_loopback_en);
        check(bar0_rdata[1:0] == 2'b10, "Scenario A: REG_SYS_STATUS = 2'b10");
        check(cross_loopback_en == 1'b1, "Scenario A: CrossLoopback = 1");
        check(laser_main_en == 1'b1, "Scenario A: laser_main_en = 1");

        // --- SCENARIO B: Reset with an 8-sheet tank connected ---
        rst_n = 0; #20; rst_n = 1;
        wait(odd_pilot_pulse == 1'b1);
        #50; // Simulate fiber flight time (50 ns)
        // ODD frame: Flags=0x07, LinkBudget=16.5dB (0x42), Sheets=8 (0x08), Logic=FP(1), Arch=Accordion(1)
        odd_rx_descriptor = 32'h0742_0811;
        odd_rx_valid = 1'b1;
        #30;

        // Read ODD descriptor via BAR0 (0x04)
        bar0_addr = 8'h04; #10;
        $display("[SCENARIO B - Tank OK]  REG_ODD_DESC   = 0x%h | Sheets = %0d",
                 bar0_rdata, bar0_rdata[15:8]);
        check(bar0_rdata == 32'h0742_0811, "Scenario B: REG_ODD_DESC = 0x07420811");
        check(bar0_rdata[15:8] == 8'd8, "Scenario B: Sheets = 8");
        check(bar0_rdata[1:0] == 2'b01, "Scenario B: REG_SYS_STATUS = 2'b01");

        // Enable auxiliary Sb2S3 write laser (Bit 0 at 0x10)
        bar0_addr = 8'h10; bar0_wdata = 32'h0000_0001; bar0_we = 1'b1; #10;
        bar0_we = 1'b0; #10;
        $display("[SCENARIO B - M1 Memory] Main Laser = %b | Laser 638nm (Sb2S3) = %b",
                 laser_main_en, laser_vis_en);
        check(bar0_rdata == 32'h0000_0001, "Scenario B: REG_MEM_AUX_CTRL readback = 0x1");
        check(laser_main_en == 1'b1, "Scenario B: Main Laser = 1");
        check(laser_vis_en == 1'b1, "Scenario B: Laser 638nm (Sb2S3) = 1");

        // --- SCENARIO C: Sudden fiber disconnect (Hot-Unplug) ---
        odd_rx_valid = 1'b0;
        #20;
        bar0_addr = 8'h00; #10;
        $display("[SCENARIO C - Fiber Cut] REG_SYS_STATUS = 2'b%b | Main Laser = %b | Laser 638nm = %b",
                 bar0_rdata[1:0], laser_main_en, laser_vis_en);
        check(bar0_rdata[1:0] == 2'b11, "Scenario C: REG_SYS_STATUS = 2'b11");
        check(laser_main_en == 1'b0, "Scenario C: Main Laser = 0");
        check(laser_vis_en == 1'b0, "Scenario C: Laser 638nm = 0");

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
