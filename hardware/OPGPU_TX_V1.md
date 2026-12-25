# OPGPU-TX-V1 — PCIe Electro-Optical Transducer (Level 1, FPGA + QSFP28/QSFP-DD)

> **Version:** 1.0 — 2026-11-19
> **Status:** conceptual specification. Not a design ready for fabrication.
> **Project license:** CC0 1.0 — defensive prior art.
> **Status:** accessible components, BOM ~$280–590 USD (easy to replicate: FPGA + standard telecommunications transceivers).

Accessible, low-cost architecture: mid-range FPGA + standard optical transceivers (QSFP28/QSFP-DD). It allows emulating/accelerating RAM, GPU, TPU, and NPU with OpenCL 3.0 + OpenVINO (Apache 2.0).

---

## 1. Internal transducer architecture (OPGPU-TX-v1)

Internal design in 4 logical blocks inside the FPGA:

### 1.1 Host Interface and PCIe Virtualization (Chameleon)
- PCIe 4.0 x16 or PCIe 5.0 x8 controller exposes **multiple virtual functions (SR-IOV)**:
  - Function 0 (CXL / Memory BAR): maps the remote optical module as a **byte-addressable extended RAM** block (CXL over PCIe).
  - Function 1 (OpenCL / GPU accelerator): exposes parallel command queues (SIMT) for graphics and general compute.
  - Function 2 (OpenVINO / NPU-TPU device): exposes a systolic engine for neural network inference and tensor multiplication.

### 1.2 Optical Micro-sequence Engine (OMCC) + Bit-Slicing
- Translates data types (FP16, INT8, INT4 from OpenVINO/OpenCL) into optical pulse trains (PAM-4 or NRZ) split by wavelengths (WDM).
- Dynamic calibration loop (digital PID): reads the optical fiber return power and automatically adjusts biases to compensate for analog noise (see `hardware/OPGPU_BITSLICING_WDM_OPTICO.md`).

### 1.3 Local Cache Buffer (low-cost SRAM / DDR4-DDR5)
- Standard electronic memory on the card (e.g. 4 GB or 8 GB of cheap DDR4/DDR5): L1/L2 buffer to absorb bursts before sending over fiber, hiding link latency.

### 1.4 Modular Optical Front-End (QSFP28 / QSFP-DD cages)
-Standard QSFP28 ports (100 Gbps each) or QSFP-DD (400 Gbps) instead of soldering expensive lasers/photodetectors.
- Commercial telecommunications optical modules (CWDM4 / LR4, 1550 nm) manufactured by the millions ($30–80 each).
- E/O-O/E optical transceivers in the cage (integrated lasers + photodetectors).

---

## 2. OpenCL and OpenVINO support without monopolies

### OpenCL 3.0 (GPU and General Compute)
- Compiler: PoCL (Portable Computing Language) or Rusticl (from Mesa 3D), open source.
- Flow: OpenCL C/C++ → LLVM → SPIR-V → custom OPGPU backend (binary commands to the FPGA).

### OpenVINO (NPU and TPU)
- OpenVINO (Apache 2.0): third-party hardware plugin via the OpenVINO Extensibility API / Plugin Interface.
- OPGPU plugin: intercepts heavy layers (convolutions, MatMul), quantizes to INT8/INT4, and sends them over fiber to the interferometric membranes; light layers (ReLU/Softmax) stay in the FPGA or CPU.

---

## 3. Estimated Bill of Materials (BOM) (Accessible Prototype)

| Component | Recommended specification (Accessible) | Role in the Transducer | Estimated cost (USD) |
|---|---|---|---|
| Main Chip (FPGA) | AMD Xilinx Kintex UltraScale+ or Intel Agilex / Stratix (or Lattice Avant for low end) | PCIe control, OMCC engine, DSPs, and calibration | $150 – $350 |
| Local Cache Memory | 2x DDR4 chips (4 GB – 8 GB total) | Fast buffer for RAM / GPU mode | $20 – $35 |
| Optical Ports | 2x QSFP28 cages (200 Gbps aggregate) | Mechanical/electrical interface to fiber | $10 – $15 |
| Optical Transceivers | 2x QSFP28 100G CWDM4 / LR4 modules (1310–1550 nm) | E/O and O/E conversion | $60 – $120 (the pair) |
| PCB and Power | 10–12 layer PCB, controlled impedance + VRM | Standard PCIe card | $40 – $70 |
| **Total BOM (Batch production)** | — | **Complete card ready to connect fiber** | **~$280 – $590 USD** |

> **Note:** Range originally projected at $400–$600; now buildable 100% with accessible commercial parts.

---

## 4. Manufacturing and Use Diagnostics

- **No ASIC is fabricated from scratch:** the cost of an ASIC chip is usually millions; the FPGA reduces it to a few hundred.
- **Replanetary capability:** the same card acts as RAM, GPU, TPU, or NPU according to what the software requests.
- **Commercial transceiver:** QSFP28/QSFP-DD cages are designed for internet networks; repurposing them for analog/quantized tensors is part of the design (see section 4.1).

---

## 5. Shielding in the defensive documentation (Prior Art)

1. **Standard QSFP28/QSFP-DD cages decoupled from their original Ethernet protocol:** use telecommunications optical transceivers to transmit analog/quantized mathematical tensors and CXL memory addresses directly to a passive polymer-sheet processor.
2. **Multi-function PCIe virtualization (SR-IOV + CXL):** dynamic partitioning of optical bandwidth so the operating system simultaneously sees a memory device (RAM), an OpenCL device (GPU), and an OpenVINO device (NPU/TPU).
3. **Free-software bridge (SPIR-V → OMCC and OpenVINO plugin):** open compiler architecture that translates neural network graphs into optical modulation sequences.

---

## 6. System data
- Transceiver: PCIe 5.0 x8/x16, 800 Gbps aggregate (see `DISAGGREGATED_ARCHITECTURE.md`).
- Remote module: OEM Brush machines (H1) + Continuous Folded Sheets; C-band 1530–1565 nm.
- Software: OpenCL 3.0 base; OpenVINO as an AI complement.

## 4. Transducer Block Diagram (OPGPU-TX-v1)

```text
====================================================================================================
                                    HOST PC / SERVER (CPU + RAM)
====================================================================================================
                                                 \u25b2
                                                 \u2502  PCIe 4.0 x16 / 5.0 x8 bus (CXL + SR-IOV)
                                                 \u25bc
+--------------------------------------------------------------------------------------------------+
|  ELECTRO-OPTICAL TRANSDUCER CARD (OPGPU-TX-v1)                                               |
|                                                                                                  |
|  +--------------------------------------------------------------------------------------------+  |
|  | BLOCK A: VIRTUALIZATION AND LOCAL MEMORY                                                   |  |
|  |  [ PCIe / CXL Controller ] \u2500\u2500\u25b2\u2500\u2500\u2500\u2500\u2500\u2500\u25b6 Function 0: Extended RAM (CXL.mem)                      |  |
|  |                               \u251c\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u25b6 Function 1: OpenCL 3.0 GPU (SPIR-V -> OMCC)              |  |
|  |                               \u2514\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u25b6 Function 2: OpenVINO NPU/TPU (Plugin Extensibility)      |  |
|  |                                        \u2502                                                   |  |
|  |  [ Local DDR4 Cache (4-8 GB) ] \u25c4\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u25b6 [ DMA Engine & Queue Arbiter ]               |  |
|  +--------------------------------------------------------------------------------------------+  |
|                                                 \u2502                                                |
|                                                 \u25bc (Internal AXI-Stream Bus)                       |  |
|  +--------------------------------------------------------------------------------------------+  |
|  | BLOCK B: OPTICAL SIGNAL PROCESSING (FPGA)                                                  |  |
|  |  [ OMCC Sequencer ] \u2500\u2500\u25b6 [ WDM Bit-Slicing Encoder ] \u2500\u2500\u25b6 [ 25G/50G PAM-4 SerDes ]    |  |
|  |         \u25b2                                                                                    \u2502            |  |
|  |         \u2502 (PID Calibration Loop and Self-Test)                                             |  |
|  |  [ Decoder & Error Correction ] \u25c4\u2500\u2500 [ Analog Comparator/ADC ] \u25c4\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u25b6 \u2502  |  |
|  +----------------------------------------------------------------------------------------\u2500\u2500\u2500\u2500\u25b6          |  |
|                                                                                                  |
|                                    (High-Speed Lanes - PAM-4)                                    |
|  +--------------------------------------------------------------------------------------------+  |
|  | BLOCK C: MODULAR OPTICAL FRONT-END (Standard Cages)                                        |  |
|  |                                                                                            |  |
|  |   [ QSFP28 Port #1 ] (TX1 / RX1)                  [ QSFP28 Port #2 ] (TX2 / RX2)           |  |
|  +--------------------------------------------------------------------------------------------+  |
|                                                                                                  |
|  BLOCK D: INTERNAL OPTICAL SWITCH MATRIX (Cross-Connect & Loopback)                             |
|                                                                                                  |
|     \u25b6\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2510 (Internal Sample Attenuation x10%)                                            |
|     \u2502           \u25bc                                                                            |
|     \u2502 \u250c\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2510                                                    |
|     \u2502 \u2502  2x2 OPTICAL SWITCH (Normal Mode vs Test Mode)          \u2502                                               |
|     \u2502 \u2502  \u2502                                                         \u2502                                               |
|     \u2502 \u2502  \u2502  * NORMAL STATE (External Module Detected):            \u2502                                               |
|     \u2502 \u2502  \u2502    TX1 \u2500\u2500\u2500\u2500\u25b6 External Port A | External Port B \u2500\u2500\u2500\u2500\u25b6 RX1    \u2502                                               |
|     \u2502 \u2502  \u2502    TX2 \u2500\u2500\u2500\u2500\u25b6 External Port C | External Port D \u2500\u2500\u2500\u2500\u25b6 RX2    \u2502                                               |
|     \u2502 \u2502  \u2502                                                         \u2502                                               |
|     \u2502 \u2502  \u2502  * TEST STATE (No Module / Self-Test):                 \u2502                                               |
|     \u2502 \u2502  \u2502    TX1 \u2550\u2550(Internal Cross-Loopback + Attenuator)\u2550\u2550\u25b6 RX2     \u2502                                               |
|     \u2502 \u2502  \u2502    TX2 \u2550\u2550(Internal Cross-Loopback + Attenuator)\u2550\u2550\u25b6 RX1     \u2502                                               |
|     \u2502 \u2502  \u2514\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2518                                               |
|     \u2502 \u2514\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2518  |
|     \u2514\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2500\u2518  |
|                                                                                                  |
|            (SMF-28 fiber to/from OEM Brush - Level 3, accordion of folded sheets)              |
+--------------------------------------------------------------------------------------------------+
```


## 5. How the Internal Cross-Loopback Test Mode Works

This feature turns the card into a standalone development tool and facilitates quality control in the factory or lab without needing the liquid tank:

**A. Automatic Presence Detection (Optical Link Sense):**
1. At power-up, the OMCC Sequencer sends a low-power pilot pulse on TX1 and TX2.
2. If the external tank (Level 3) is connected, light travels over external fiber, passes through the polymer sheets, and returns on RX1/RX2. The FPGA detects the return signature and activates Normal Operating Mode.
3. If the external ports are disconnected (or there is no return within 5 ms), the FPGA automatically activates Cross-Loopback Test Mode.

**B. How the Internal Cross-Loopback is done (two low-cost options):**
- **Option 1 — Passive Loopback Plug:** plastic connector that plugs into the front ports, physically crossing TX1 → RX2 and TX2 → RX1, with a coiled fiber section with fixed attenuation ($5 USD).
- **Option 2 — Internal 2x2 Optical Switch (On-Board):** MEMS or solid-state optical switch (public domain) between QSFP28 outputs and rear panel; crosses TX1 → RX2 and TX2 → RX1 with fixed integrated attenuation of 12–15 dB.

**C. What does this Test Mode allow validating?**
1. **Laser and photodetector integrity (BER Test):** BER at 50/100 Gbps to verify QSFP28 transceivers and the PCB's optical-electrical channels.
2. **PID Loop and Bit-Slicing Calibration:** adjust WDM laser power levels before connecting sheet modules; save calibration profiles.
3. **Hardware Emulation (HIL):** run OpenCL/OpenVINO with real data going to the optical domain, without a photonic core yet.

## 6. Defensive Shielding of this Architecture (Prior Art)

1. **Cross-Loopback Switching Topology with Simulated Attenuation:** internal cross-loopback optical loop (TX_A → RX_B) with calibrated attenuation to emulate the insertion loss of a remote passive photonic coprocessor during tests without load.
2. **Protocol Decoupling in QSFP Transceivers:** standard telecommunications optical transceivers operating outside the Ethernet MAC layer, injecting analog/multilevel frames (PAM-4) generated by OMCC.
3. **PCIe Role Multiplexing (CXL + OpenCL + OpenVINO):** simultaneous exposure of the same optical link as addressable memory (RAM/CXL) and a vector/matrix accelerator (GPU/NPU) via dynamic queue arbitration in the FPGA.
