// ============================================================================
// Project: Open Photonic GPU (OPGPU-TX-v1)
// File: rtl/opgpu_odd_controller_v2.v
// License: CC0 1.0 Universal (Public Domain / Prior Art)
// Version: 2 — Proposed firmware (BAR0 map with 0x18 REG_MULTI_HOST_ARB)
// ============================================================================

`timescale 1ns / 1ps

module opgpu_odd_controller_v2 #(
    parameter CLK_FREQ_HZ = 100_000_000, // 100 MHz base clock
    parameter TIMEOUT_MS  = 10           // 10 ms wait per specification
)(
    input  wire        clk,
    input  wire        rst_n,

    // Simplified PCIe BAR0 register interface
    input  wire [7:0]  bar0_addr,
    input  wire [31:0] bar0_wdata,
    input  wire        bar0_we,
    output reg  [31:0] bar0_rdata,

    // Optical front-end and switch matrix control
    output reg         odd_pilot_pulse,    // FBG interrogation pilot pulse
    input  wire        odd_rx_valid,       // Optical return signal detected
    input  wire [31:0] odd_rx_descriptor,  // 32-bit frame read from the tank
    output reg         cross_loopback_en,  // 0: Normal mode (tank), 1: TX1->RX2
    output reg         laser_main_en,      // C-band laser enable (1550 nm)
    output reg         laser_vis_en,       // Bit 0 REG_MEM_AUX_CTRL (638 nm Sb2S3)
    output reg         laser_uv_en         // Bit 1 REG_MEM_AUX_CTRL (365 nm M3)
);

    // Cycle count for the 10 ms timeout
    localparam integer TIMEOUT_CYCLES = (CLK_FREQ_HZ / 1000) * TIMEOUT_MS;

    // State machine states (REG_SYS_STATUS[1:0])
    localparam [1:0] ST_INIT           = 2'b00;
    localparam [1:0] ST_NORMAL_TANK    = 2'b01;
    localparam [1:0] ST_CROSS_LOOPBACK = 2'b10;
    localparam [1:0] ST_SAFETY_CUTOFF  = 2'b11;

    reg [1:0]  sys_status;
    reg [31:0] reg_odd_desc;
    reg [31:0] reg_omcc_ring;
    reg [31:0] reg_laser_pid;
    reg [31:0] reg_mem_aux_ctrl;
    reg [31:0] reg_multi_host_arb;
    reg [31:0] timeout_cnt;

    // Fast ODD field decode for validation
    wire [7:0] sheet_count = odd_rx_descriptor[15:8];

    // 1. Main state machine and optical safety
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sys_status        <= ST_INIT;
            reg_odd_desc      <= 32'h0000_0000;
            timeout_cnt       <= 32'd0;
            odd_pilot_pulse   <= 1'b0;
            cross_loopback_en <= 1'b0;
            laser_main_en     <= 1'b0;
        end else begin
            case (sys_status)
                ST_INIT: begin
                    // Emit interrogation pilot pulse in the first cycles
                    odd_pilot_pulse <= (timeout_cnt < 32'd10) ? 1'b1 : 1'b0;

                    if (odd_rx_valid && (sheet_count >= 8'd1) && (sheet_count <= 8'd32)) begin
                        // Valid ODD signature detected -> Enter Normal mode
                        reg_odd_desc      <= odd_rx_descriptor;
                        sys_status        <= ST_NORMAL_TANK;
                        cross_loopback_en <= 1'b0;
                        laser_main_en     <= 1'b1;
                    end else if (timeout_cnt >= TIMEOUT_CYCLES) begin
                        // No response after 10 ms -> Switch to Cross-Loopback test mode
                        // Note: 0x04 REG_ODD_DESC is read-only (R) per specification
                        sys_status        <= ST_CROSS_LOOPBACK;
                        cross_loopback_en <= 1'b1;
                        laser_main_en     <= 1'b1; // Attenuated safe power (12 dB)
                    end else begin
                        timeout_cnt <= timeout_cnt + 1'b1;
                    end
                end

                ST_NORMAL_TANK: begin
                    odd_pilot_pulse <= 1'b0;
                    // Continuous link monitoring: immediate cutoff if fiber disconnects
                    if (!odd_rx_valid) begin
                        sys_status    <= ST_SAFETY_CUTOFF;
                        laser_main_en <= 1'b0;
                    end
                end

                ST_CROSS_LOOPBACK: begin
                    odd_pilot_pulse <= 1'b0;
                    // Stays in self-test until reset or BAR0 command
                end

                ST_SAFETY_CUTOFF: begin
                    // Latched eye and thermal safety state
                    laser_main_en     <= 1'b0;
                    cross_loopback_en <= 1'b0;
                end
            endcase
        end
    end

    // 2. PCIe BAR0 register writes
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            reg_omcc_ring      <= 32'd0;
            reg_laser_pid      <= 32'd0;
            reg_mem_aux_ctrl   <= 32'd0;
            reg_multi_host_arb <= 32'd0;
        end else if (bar0_we) begin
            case (bar0_addr)
                8'h08: reg_omcc_ring      <= bar0_wdata;
                8'h0C: reg_laser_pid      <= bar0_wdata;
                8'h10: reg_mem_aux_ctrl   <= bar0_wdata;
                8'h18: reg_multi_host_arb <= bar0_wdata;
                default: ; // Registers 0x00 and 0x04 are read-only (R)
            endcase
        end
    end

    // Auxiliary laser outputs blocked during safety cutoff
    always @(*) begin
        if (sys_status == ST_NORMAL_TANK) begin
            laser_vis_en = reg_mem_aux_ctrl[0]; // 638 nm for Sb2S3 writing
            laser_uv_en  = reg_mem_aux_ctrl[1]; // 365 nm for M3 calibration
        end else begin
            laser_vis_en = 1'b0;
            laser_uv_en  = 1'b0;
        end
    end

    // 3. Combinational read of PCIe BAR0 registers
    always @(*) begin
        case (bar0_addr)
            8'h00: bar0_rdata = {30'd0, sys_status};
            8'h04: bar0_rdata = reg_odd_desc;
            8'h08: bar0_rdata = reg_omcc_ring;
            8'h0C: bar0_rdata = reg_laser_pid;
            8'h10: bar0_rdata = reg_mem_aux_ctrl;
            8'h18: bar0_rdata = reg_multi_host_arb;
            default: bar0_rdata = 32'h0000_0000;
        endcase
    end

endmodule
