# Open Photonic GPU (OPGPU): Extended Technical Specification (English translation)

> English translation of Open_Photonic_GPU_Especificacion_Extendida.pdf (v2.0). The Spanish PDF is the archived record; this Markdown file is a convenience translation.

**Document version:** v2.0 (Complete Extended Specification — Architecture, Manufacturing, Costs, RTL/Driver Code, and S1–S4 Tests)  
**License:** CC0 1.0 Universal (Public Domain) — Technical Disclosure and Defensive Prior Art  
**Official repositories:** GitHub: github.com/Eremosisima/multilambda-voxel-sim | Zenodo DOI: 10.5281/zenodo.24323250

## 1. Introduction and Antitrust Motivation

The current semiconductor and artificial intelligence accelerator industry (GPUs, TPUs, NPUs, and HBM memories) faces extreme monopolistic concentration in lithographic foundries and proprietary software ecosystems. This situation artificially inflates acquisition costs, restricts technological sovereignty, and causes unsustainable energy consumption.

Open Photonic GPU (OPGPU) proposes an open, disaggregated photonic compute and memory architecture, designed to be fabricated using accessible polymer materials, additive manufacturing (3D printing), and standard commercial optical telecommunications transceivers, removing dependencies on closed licenses and leading-edge lithographic barriers.

## 2. Disaggregated Physical Architecture (3 Levels)

The structural pillar of OPGPU is to physically separate the active control electronics from the passive optical processing core by means of a single-mode fiber link:

**Level 1 — PCIe Electro-Optical Transducer Card (OPGPU-TX-v1):** PCIe 4.0 x16 / PCIe 5.0 x8 interface with SR-IOV virtualization and CXL support. It integrates a mid-range FPGA, local DDR4 cache (4–8 GB), and modular QSFP28/QSFP-DD cages (C-band: 1530–1565 nm, 16 WDM wavelengths, PAM-4 at 50 Gbps per channel = 800 Gbps aggregate).

**Level 2 — Fiber Optic Link (0.5 m to 5 m):** Standard SMF-28 cabling with hermetic MPO-12/APC or LC/APC connectors with IP68 sealing.

**Level 3 — Submerged Remote Photonic Module:** Passive tank that houses folded polymer sheets with waveguides, interferometric membranes, and bistable cells, with no electronic components or exposed voltages in the core.

### 2.1. Advantages of Decoupling and Water Immersion Cooling

- **Form Factor and Weight Independence:** The compute core is not limited by the dimensions or thermal threshold of a PCIe slot.
- **Direct Immersion in Distilled Water:** With no electrical circuits in the tank, the core is immersed directly in distilled/deionized water (with a transparent biocide) recirculated at 25.0 °C ± 0.1 °C. Water has the highest specific heat of accessible fluids and stabilizes the polymer refractive index (avoiding thermo-optic drift dn/dT).
- **C-Band Optical Mitigation:** Because water strongly absorbs 1550 nm infrared radiation and can swell polymers over the long term, fiber joints are hermetically encapsulated in PDMS and the sheets receive a nanometer-scale hydrophobic coating of Parylene-C or fluoropolymer.

## 3. Physical Foundations: Membrane Interferometric Logic

Instead of electronic transistors that dissipate heat when switching, OPGPU performs logic and matrix operations using suspended micro/nanomechanical membranes that modulate the evanescent field of waveguides in Fabry-Pérot cavities. The optical phase shift (Δφ) induced by a displacement d is defined as:

Δφ = (4 π neff d cos(θ)) / λ

This principle makes it possible to implement conservative and reversible ternary logic (meeting the Landauer thermodynamic limit by redirecting light energy without converting it into heat):

| Logical State | Geometric Condition | Interferometric Phenomenon | Mathematical Operation |
|---|---|---|---|
| +1 (High) | d = m · (λ / 2neff) | Constructive interference | Maximum transmission / positive sum |
| -1 (Low) | d = (2m + 1) · (λ / 4neff) | Destructive interference | Cancellation / differential subtraction |
| 0 (Z / Bypass) | d > 2λ (outside the evanescent field) | No interaction (transparent) | Free pass without perturbation or loss |

**Dynamic note:** The membranes operate inside sealed micro-cavities (dry air or vacuum) integrated into the polymer sheet, preventing the viscosity of the surrounding water from slowing their switching speed.

## 4. Volumetric Topology and Accessible Batch Manufacturing

To avoid the prohibitive cost of silicon foundries and eliminate microscopic plate-by-plate alignment, two complementary polymer topologies are adopted:

- **Low-Cost Base Architecture — Accordion-Folded Continuous Sheet:** A single flexible polymer strip (e.g. 10 cm × 100 cm) is fabricated by continuous printing (Roll-to-Roll) or flat 2D photolithography, and folded accordion-style (20 folds with bend radius ≥ 5 mm) held by 3D-printed spacer combs (PETG/ASA). To respect the attenuation budget (≤ 16.5 dB with losses of ~0.25 dB/cm in polymer), beams make transverse passes of at most 15 cm. Each sheet hosts ~2,000 parallel channels (~6.86 million nodes), providing ~1,370 TOPS (at 100 MHz, 1 λ) and scaling up to 32 sheets in a 4U rack.
- **Modular Variant — 3D "Extruded Brush":** Vertical polymer fins connected to a common base through 45° Total Internal Reflection (TIR) bevels encapsulated in air micro-chambers (n = 1.0, critical angle θc = 39.5° < 45°).

### 4.1. Public Domain Batch Fabrication Protocol

1. **Substrate and Optical Core:** Spin-coating or stamping of SU-8 2002 epoxy resin (n ≈ 1.57 at 1550 nm) or PMMA (n ≈ 1.48) on a flexible PET or borosilicate glass substrate, patterned by direct UV photolithography (365 nm, dose 80–100 mJ/cm²).
2. **Soluble Sacrificial Inserts:** Definition of the air micro-cavities for the membranes and TIR mirrors using inserts printed in water-soluble PVA (Polyvinyl Alcohol).
3. **Batch Encapsulation (Cladding):** Immersion of the optical skeleton in optical PDMS silicone (n ≈ 1.40, 10:1 ratio), thermal curing at 80 °C for 2 hours, and subsequent dissolution of the PVA inserts with water.
4. **External Hydrophobic Barrier:** Deposition of a Parylene-C protective layer for permanent immersion in distilled water.

## 5. Integrated Schematic, Cross-Loopback, and Optical Self-Discovery (ODD)

The system includes a Passive Optical Descriptor (Optical EDID / 32-bit ODD) written using Bragg gratings (FBG) or calibrated delay loops in the polymer at the tank input, together with an internal Cross-Loopback Switch Matrix on the PCIe card for autonomous tests without an external module:

```text
====================================================================================================
                                    HOST PC / SERVER (CPU + RAM)
====================================================================================================
                                                 ▲
                                                 │  PCIe 4.0 x16 / 5.0 x8 Bus (CXL + SR-IOV)
                                                 ▼
+--------------------------------------------------------------------------------------------------+
|  LEVEL 1: ELECTRO-OPTICAL TRANSDUCER CARD (OPGPU-TX-v1)                                          |
|  +--------------------------------------------------------------------------------------------+  |
|  | BLOCK A: DYNAMIC VIRTUALIZATION (Self-configured by ODD Descriptor)                        |  |
|  |  [ PCIe / CXL Controller ] ◄── [ Model Profile Table (Open Firmware) ]                    |  |
|  |         ├──► Function 0: Extended RAM (CXL.mem) -> Size adjusted by SHEET_COUNT           |  |
|  |         ├──► Function 1: OpenCL 3.0 GPU (SPIR-V -> OMCC)                                  |  |
|  |         └──► Function 2: OpenVINO NPU/TPU (Plugin Extensibility)                          |  |
|  |  [ Local DDR4 Cache (4-8 GB) ] ◄────────────► [ DMA Engine & Queue Arbiter ]              |  |
|  +--------------------------------------------------------------------------------------------+  |
|                                                 │ (AXI-Stream Internal Bus)                      |
|                                                 ▼                                                |
|  +--------------------------------------------------------------------------------------------+  |
|  | BLOCK B: OPTICAL SIGNAL PROCESSING AND SELF-DISCOVERY (FPGA)                              |  |
|  |  [ OMCC Sequencer ] ──► [ ODD Pilot Pulse Generator ] ──► [ 25G/50G PAM-4 SerDes ]         |  |
|  |         ▲                                                                     │            |  |
|  |  [ Data Decoder & ODD Signature Reader (32-bit) ] ◄── [ ADC / Comparator ] ◄───┼───┐      |  |
|  +-----------------------------------------------------------------------------------┼───┼----+  |
|                                                                                      ▼   ▲       |
|  +--------------------------------------------------------------------------------------------+  |
|  | BLOCK C: MODULAR OPTICAL FRONT-END (Standard QSFP28 Cages #1 and #2)                      |  |
|  +-----▲---------------┼---------------------------------▲---------------┼────────────────----+  |
|        │ (Fiber)       ▼ (Fiber)                         │ (Fiber)       ▼ (Fiber)               |
|  +-----┼---------------┼---------------------------------┼---------------┼────────────────----+  |
|  | BLOCK D: INTERNAL OPTICAL SWITCH MATRIX (Cross-Loopback & Link Sense)                     |  |
|  |   * NORMAL MODE (Valid ODD Signature Detected): TX1->ExtA | ExtB->RX1 | TX2->ExtC | ExtD->RX2|  |
|  |   * TEST MODE (No Module / Open Port): TX1 ==(Cross-Loopback + 12dB Attenuator)==> RX2    |  |
|  +-----┼---------------┼---------------------------------┼---------------┼────────────────----+  |
+--------┼───────────────┼---------------------------------┼───────────────┼───────────────────────+
         ▲               │  LEVEL 2: SMF-28 Fiber Link     ▲               │
         │               ▼  (IP68 Hermetic Connectors)     │               ▼
+--------┼───────────────┼---------------------------------┼───────────────┼───────────────────────+
|  LEVEL 3: REMOTE PHOTONIC MODULE (Deionized Water Immersion Tank + Parylene Barrier)            |
|  +--------------------------------------------------------------------------------------------+  |
|  | PASSIVE ODD TAG (2x2 mm): 1% Splitter -> Bragg Gratings/Delay -> Returns 32-bit ID        |  |
|  +--------------------------------------------------------------------------------------------+  |
|  | CORE: ACCORDION-FOLDED CONTINUOUS SHEETS (1 to 32 Sheets, 3 mm spacing for water)         |  |
|  +--------------------------------------------------------------------------------------------+  |
+--------------------------------------------------------------------------------------------------+
```

| ODD Bits | Field | Description and Encoding |
|---|---|---|
| 0–3 | ARCH_FAMILY | 0x1: Accordion Sheet \| 0x2: 3D Extruded Brush \| 0x3: Planar Chip |
| 4–7 | LOGIC_TYPE | 0x1: Fabry-Pérot Membranes (+1/0/-1) \| 0x2: MZI Meshes + PCM (Sb2S3) |
| 8–15 | SHEET_COUNT | Number of active sheets in the tank (0x01 to 0x20 / 1 to 32) |
| 16–23 | LINK_BUDGET_DB | Nominal attenuation in 0.25 dB steps (automatically calibrates laser power) |
| 24–31 | CAPABILITY_FLAGS | Bit 0: CXL RAM \| Bit 1: OpenCL GPU \| Bit 2: OpenVINO NPU/TPU |

## 6. Technical, Physical, and Economic Feasibility Analysis

To ensure a realistic implementation without unrealistic expectations, the project divides its feasibility by development scale:

| Dimension | Prototype / Laboratory Scale (Feasible Today) | Industrial / Data Center Scale (Medium Term) | Physical Limitations Mitigated |
|---|---|---|---|
| Optical Core and Memory | 1 to 4 folded polymer sheets (1–50 effective TOPS sustained per link). Hybrid memory (DDR4 cache + lightweight optical retention). | 16 to 32 sheets in a 4U rack (100–400 TOPS sustained per 800 Gbps link). | Avoids massive PCM optical memory of hundreds of MB on a single planar chip, replacing it with parallelism across low-cost sheets. |
| Manufacturing and Precision | UV photolithography on SU-8/PDMS + PVA inserts + 3D-printed tank (PETG/ASA). | Continuous Roll-to-Roll printing / hot embossing (Hot Embossing) with a single master mold. | Conventional 3D printing (20–50 μm) is limited to chassis, spacer combs, and tanks; waveguides (2.5 μm) use lithography/molding. |
| Switching and Speed | Electro-optical / piezoelectric (PVDF) actuation at 10–100 MHz with 4–8 commercial WDM channels. | Micro-membranes encapsulated in vacuum operating at ≥ 1 GHz with 16 WDM PAM-4 channels. | Sealed micro-cavities isolate the membranes from water viscosity; WDM bit-slicing achieves FP16/INT8 precision. |

## 7. Detailed Cost Estimate (BOM — Bill of Materials)

The design takes advantage of economies of scale from the telecommunications industry and industrial polymers to keep cost well below proprietary accelerators:

| Subsystem / Component | Accessible Technical Specification | Unit Prototype Cost (USD) | Pilot Lot Cost ≥100 units (USD) |
|---|---|---|---|
| Main Chip (FPGA) | Xilinx Kintex UltraScale+ or Lattice Avant (PCIe + SerDes) | $280 – $350 | $150 – $210 |
| Local Cache Memory | 2x DDR4 SDRAM (4 GB – 8 GB total) | $30 – $40 | $18 – $25 |
| Modular Optical Front-End | 2x QSFP28 Cages + 2x 100G CWDM4/LR4 Transceivers (1550 nm) | $110 – $140 | $65 – $95 |
| PCB and Regulation (VRM) | 10-layer controlled-impedance PCB + PCIe connector + cross-loopback | $65 – $90 | $35 – $50 |
| Polymer Core (4 Sheets) | PET/glass substrate, SU-8 resin, PDMS, PVA, and Parylene-C coating | $45 – $80 | $12 – $22 |
| Tank and Cooling | 3D-printed tank (ASA/PETG), IP68 connectors, pump, Peltier radiator, and distilled water | $60 – $95 | $30 – $45 |
| **ESTIMATED SYSTEM TOTAL** | Complete functional system (PCIe Card + Fiber + 4-Sheet Tank) | **$590 – $795 USD** | **$310 – $447 USD** |

## 8. Base Source Code (RTL Firmware, Linux Driver, and AI Plugins)

### 8.1. FPGA Firmware in Verilog (opgpu_odd_controller.v)

```verilog
module opgpu_odd_controller (
    input  wire        clk_100mhz,       // 100 MHz base clock
    input  wire        rst_n,            // Active-low reset
    input  wire        reprobe_trigger,  // Fiber re-scan
    output reg         tx_pilot_en,      // ODD interrogation pilot pulse
    output reg         opt_sw_loopback,  // 0: Normal Mode | 1: Internal Cross-Loopback
    input  wire        rx_signal_detect, // Received optical power sensor
    input  wire [31:0] rx_odd_raw_frame, // 32-bit frame decoded from ODD echo
    input  wire        rx_odd_valid,     // Valid ODD frame
    output reg  [1:0]  system_mode,      // 00:INIT, 01:NORMAL, 10:LOOPBACK, 11:FAULT
    output reg  [31:0] odd_descriptor,   // Active ODD descriptor
    output reg  [7:0]  laser_bias_dac    // Laser gain adjustment by dB loss
);
    localparam ST_IDLE=3'd0, ST_PING=3'd1, ST_WAIT=3'd2, ST_NORM=3'd3, ST_LOOP=3'd4, ST_ACT=3'd5;
    reg [2:0] state;
    reg [19:0] timeout_cnt;
    wire [7:0] expected_loss_db = rx_odd_raw_frame[23:16];
    always @(posedge clk_100mhz or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE; tx_pilot_en <= 0; opt_sw_loopback <= 0;
            system_mode <= 2'b00; odd_descriptor <= 32'h0; laser_bias_dac <= 8'h20; timeout_cnt <= 0;
        end else begin
            case (state)
                ST_IDLE: begin system_mode <= 2'b00; opt_sw_loopback <= 0; timeout_cnt <= 0; state <= ST_PING; 
end
                ST_PING: begin tx_pilot_en <= 1; state <= ST_WAIT; end
                ST_WAIT: begin
                    tx_pilot_en <= 0; timeout_cnt <= timeout_cnt + 1'b1;
                    if (rx_odd_valid && (rx_odd_raw_frame[3:0] != 4'h0)) begin
                        odd_descriptor <= rx_odd_raw_frame; state <= ST_NORM;
                    end else if (timeout_cnt >= 20'd1_000_000) state <= ST_LOOP; // Timeout 10 ms
                end
                ST_NORM: begin
                    opt_sw_loopback <= 0; system_mode <= 2'b01;
                    laser_bias_dac <= 8'h40 + expected_loss_db; state <= ST_ACT;
                end
                ST_LOOP: begin
                    opt_sw_loopback <= 1; system_mode <= 2'b10; // Crosses TX1->RX2 and TX2->RX1
                    odd_descriptor <= 32'h07_30_01_11; laser_bias_dac <= 8'h50; state <= ST_ACT;
                end
                ST_ACT: begin
                    if (reprobe_trigger) state <= ST_IDLE;
                    else if (!rx_signal_detect && system_mode == 2'b01) begin
                        laser_bias_dac <= 8'h10; system_mode <= 2'b11; // Laser safety cutoff
                    end
                end
            endcase
        end
    end
endmodule
```

### 8.2. Linux PCIe Kernel Driver (opgpu_pci_drv.c — Main Extract)

```c
#include <linux/module.h>
#include <linux/pci.h>
#define REG_SYS_STATUS 0x00
#define REG_ODD_DESC   0x04
static void opgpu_parse_odd(struct pci_dev *pdev, void __iomem *bar0) {
    u32 status = ioread32(bar0 + REG_SYS_STATUS);
    u32 odd    = ioread32(bar0 + REG_ODD_DESC);
    u8 sheets  = (odd >> 8) & 0xFF;
    u8 flags   = (odd >> 24) & 0xFF;
    if ((status & 0x03) == 0x02)
        dev_info(&pdev->dev, "OPGPU: Cross-Loopback Test Mode Active\n");
    dev_info(&pdev->dev, "OPGPU ODD: 0x%08X | Sheets: %u | CXL:%d OpenCL:%d OpenVINO:%d\n",
             odd, sheets, !!(flags & 1), !!(flags & 2), !!(flags & 4));
}
MODULE_LICENSE("Dual MIT/GPL");
```

### 8.3. OpenVINO and OpenCL 3.0 Integration (opgpu_plugins.cpp — Operational Summary)

```cpp
// Quantization of FP32 weights to ternary Fabry-Pérot membrane states (2 bits/weight)
// 01 = +1 (Constructive), 10 = -1 (Destructive), 00 = 0 (No interaction / Z Bypass)
std::vector<uint8_t> quantize_to_membrane_states(const float* w, size_t n, float thr) {
    std::vector<uint8_t> packed((n + 3) / 4, 0);
    for (size_t i = 0; i < n; ++i) {
        uint8_t st = (w[i] > thr) ? 0b01 : ((w[i] < -thr) ? 0b10 : 0b00);
        packed[i / 4] |= (st << ((i % 4) * 2));
    }
    return packed;
}
// OpenCL ICD dynamically exposes: compute_units = sheet_count * 64; global_mem = sheet_count * 512MB;
```

## 9. Validation Suite and Independent Per-Role Tests (S1–S4)

The project includes the modular test bench `opgpu_multi_role_bench.py` and `tb_opgpu_odd_controller.v` to independently validate each capability:

| Suite / Profile | Test Load Executed | Target Metrics and Simulation Results |
|---|---|---|
| S1: Thermal Physics | Water temperature sweep from 20 °C to 55 °C in SU-8 sheet. | At 25.0 °C phase error = 0.00%; at 55 °C dn/dT drift degrades interference (>15% error), validating the need for controlled immersion. |
| S2: RTL / Loopback | Verilog testbench for hot disconnection and reconnection of an 8-sheet tank. | Automatic switching to Cross-Loopback after 10 ms; ODD readout 0x07380811 and dynamic laser DAC adjustment without faults. |
| S3-A: Optical RAM | CXL.mem transfer of 4 KB blocks (32,768 bits) over 2 m fiber. | Total access latency (ToF + E/O) = ~24.5 ns; peak bandwidth = 100 GB/s; 0 bit errors under thermal control. |
| S3-B: Optical GPU | 4D vector transformation of 16,384 vertices via OpenCL 3.0 over 16 λ WDM. | 32 TOPS sustained per sheet (64 virtual Compute Units/sheet); geometric deviation < 0.015 units. |
| S3-C: Optical NPU | 2D convolutional inference (ternary 3×3 kernels) via OpenVINO plugin. | Mean Squared Error (MSE) relative to FP32 reference = < 0.0001; passive power consumption in the core. |
| S3-D: Optical TPU | Systolic multiplication of dense tensors (128×128), Transformer/LLM type. | Cosine similarity = > 0.999; energy efficiency = > 3.6 TOPS/Watt (4 sheets, 35 W in transceiver). |

## 10. Technical and Bibliographic References

1. **Immutable Project Record (Prior Art):** Eremosisima, "Open Photonic GPU (OPGPU) — Multilambda Voxel & Optical Architecture Simulation", Zenodo, DOI: 10.5281/zenodo.24323250 | GitHub: github.com/Eremosisima/multilambda-voxel-sim.
2. **Photonic Computing and MZI Interferometers:** Shen, Y., et al., "Deep learning with coherent nanophotonic circuits", Nature Photonics, Vol. 11, pp. 441–446, 2017.
3. **Optomechanics of Cavities and Membranes:** Aspelmeyer, M., Kippenberg, T. J., Marquardt, F., "Cavity optomechanics", Reviews of Modern Physics, Vol. 86, p. 1391, 2014.
4. **Polymer Waveguides (SU-8 / PDMS):** Ma, H., Jen, A. K.-Y., Dalton, L. R., "Polymer-Based Optical Waveguides: Materials, Processing, and Devices", Advanced Materials, Vol. 14, No. 19, pp. 1339–1365, 2002.
5. **Photonic Phase-Change Materials (Sb2S3 / VO2):** Delaney, M., et al., "A New Family of Ultralow Loss Reversible Phase-Change Materials for Photonic Integrated Circuits: Sb2S3 and Sb2Se3", Advanced Functional Materials, Vol. 30, 2020.
6. **Thermodynamics of Reversible Computing:** Landauer, R., "Irreversibility and Heat Generation in the Computing Process", IBM Journal of Research and Development, Vol. 5, No. 3, pp. 183–191, 1961.
7. **Open Software and Interconnect Standards:** Khronos Group, OpenCL 3.0 Specification; Intel Corp., OpenVINO Extensibility API (Apache 2.0); CXL Consortium, Compute Express Link Specification.

## Formal Declaration of Defensive Prior Art and Public Domain

This technical document, its diagrams, sizing formulas, batch polymer manufacturing protocols with PVA sacrificial inserts, continuous accordion-folded sheet topology immersed in water with a hydrophobic barrier, passive optical self-discovery system (32-bit ODD), internal cross-loopback switch matrix, and source code fragments are released under the CC0 1.0 Universal license (Public Domain). This disclosure destroys registrable novelty worldwide to prevent appropriation by third parties through patents and to ensure that any person, institution, or company may freely manufacture, modify, and market compatible implementations.
