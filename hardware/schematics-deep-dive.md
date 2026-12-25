# Schematics and detailed design — OPGPU v0.8 (optical GPU/NPU/TPU, current strategies)

> Conceptual schematics (blocks, signals, and flows). They do not replace final netlists/GDS/PCB; they serve as a base for simulation and prototyping.  
> **Public domain (stated goal):** free use for everyone, published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).  
> **v0.8 update (current strategies):** aligned with families **A–G**, combinations **H1–H5**, and prioritized candidates **H3, G2, G3, H1, H4**; it includes manufacturable thermal control, **M0–M3/OMCC** hierarchy, and modular interfaces (C&D isolation). See the integrator document: [`current-strategies-schematics-and-instructions.md`](current-strategies-schematics-and-instructions.md), [`manufacturable-dimensions-and-ai-accelerators.md`](manufacturable-dimensions-and-ai-accelerators.md), [`optical-memory-hierarchy-l1l2l3.md`](optical-memory-hierarchy-l1l2l3.md), and [`../CANDIDATE_REPOS_STRATEGY.md`](../CANDIDATE_REPOS_STRATEGY.md).

## 0. Strategy selection (swappable photonic plane)

```text
[OMCC + E/O-O/E edge + module interface]
                 |
    +------------+------------+------------+------------+
    v            v            v            v            v
 [H3 A1+G1+B3] [G2 EO-FP] [G3 PCM+EO] [H1 3D NV] [H4 Tensor 3D]
 feasible/     fast/      NV+fast     vol. NV    max. capacity
 open          high BW    balanced    (3D/isol.) (3D/high therm.)

Module = {optical core, local M0-M3, actuators (EO/thermal/PCM), sensing, thermal path}
Common interface: λ/WDM ports, control/telemetry map, thermal/power budget, OMCC protocol
Rule: candidate/block swappable or removable without affecting the others (modular/C&D)
```

## 1. System view (PCIe card + photonic module)

```text
┌─────────────────────────────────────────────────────────────────────────────┐
│ HOST: CPU + OpenCL Runtime/Driver + Memory                                  │
└───────────────────────────────┬─────────────────────────────────────────────┘
                                │ PCIe (x16, Gen4/5 target)
┌───────────────────────────────▼─────────────────────────────────────────────┐
│ CARD (MINIMAL ELECTRONIC EDGE)                                              │
│                                                                             │
│  [PCIe Edge]─[Retimers/SI]─[PCIe Endpoint + DMA Engine]                     │
│                                   │                                         │
│                         ┌─────────┴─────────┐                               │
│                         │ BAR0 CSRs/DB      │  BAR1 Optical memory aperture │
│                         │ IRQ/MSI-X         │                               │
│                         └─────────┬─────────┘                               │
│                                   │                                         │
│                         [Command Processor / Scheduler]                     │
│                                   │                                         │
│                         [Pulse micro-sequencer]                             │
│                           │    │    │    │    │                             │
│                        [TX λs][TX650][TX800][TX365/450/520]  [RX PD/TIA/ADC]│
│                           │    │    │    │    │                 ▲           │
└───────────────────────────┼────┼────┼────┼────┼─────────────────┼───────────┘
                            │    │    │    │    │    coupler/fiber/interposer
┌───────────────────────────▼────▼────▼────▼────▼─────────────────┴───────────┐
│ PHOTONIC MODULE (BASE PLANE + EXTRUDED BRUSH)                               │
│  [WDM/waveguide distribution] -> [Optical control network] -> [Optical tiles/CU]  │
│                                      │                        │             │
│                               [M0 Spiropyran]          [M1 Sb2S3 weights]   │
│                                      │                        │             │
│                               [VO2 switches] <--------> [M2 VO2 buffers]    │
│                                      │                        │             │
│                               [M3 delays/Azobenzene] -> [MVM/MAC array]    │
│                                                               │             │
│                                                        [Edge O/E output]    │
└─────────────────────────────────────────────────────────────────────────────┘
```

## 2. PCIe/transducer edge schematic (logical detail)

```text
PCIe lanes <==> [PHY/SerDes] <==> [Controller/Endpoint]
                                      |
                     +----------------+----------------+
                     |                                 |
              [DMA Engine]                      [Register File]
           (RD/WR host mem)                    (doorbell,status,cap,
                     |                          queue ptrs, config)
                     +----------------+----------------+
                                      |
                              [Command Processor]
                               |      |       |
                        fetch desc  sched  completion
                               |      |       |
                           [Queue Manager] [IRQ/MSI-X gen]
                                      |
                          [Optical Micro-sequencer]
                                      |
                 +----------+---------+---------+----------+
                 |          |         |         |          |
            [DAC/Drv]  [DAC/Drv] [DAC/Drv] [DAC/Drv]   [ADC/TIA]
                 |          |         |         |          ^
             Laser λs   Laser 650  Laser 800  UV/Vis    Photodiodes
           (E/O data)   (Sb2S3)     (VO2)    365/450/520  (O/E data)
                 \          \         \         /          /
                  \          \         \       /          /
                   +------ [Optical Multiplexer/Coupler] --+
                                      |
                               to the photonic plane
```

**Key functions:**
- **Doorbell → execution:** the MMIO write wakes the CP; there is no instruction interpretation in the photonic plane, only deterministic micro-sequences.
- **Domain isolation:** the electrical domain handles protocol/reliability (TLPs, retries, PCIe-level CRC); the optical domain handles data/control-signal transport with its own integrity scheme (frames, optional optical CRC at the edge, read verification).
- **Clock/timing:** common reference (PLL) for the sequencer and ADC sampling; fine alignment in the optical domain is adjusted with M3/Azobenzene.

## 3. Schematic of an optical Compute Unit (tile)

```text
                 +------------------- M0 (Spiropyran) -------------------+
                 |  route register | bank mask | GPU/NPU/TPU mode         |
                 +------------------------------+-------------------------+
                                                | configures
   λs input (vector/block)                      v
        |                         [VO2 switches / routing crossbar]
        v                                     |
 [M3/Azobenzene pre-buffer]                   +--> to selected bank
        |                                     |
        v                                     v
 [Row/column injector] ----λs----> [MVM/MAC core]
                                              |   \
                                              |    \ weights (evanescent readout)
                                       partials     [M1 bank: Sb2S3 matrix]
                                          |                 (non-volatile)
                                          v
                                   [M2 accumulator: VO2]
                                          |
                                   (optional) [VO2 nonlinearity]
                                          |
                                   [Tile output] -> return network -> O/E
```

**Tile parameters (conceptual example):** MVM block size (e.g. 64×64 or 256×256 effective cells), M2 depth for $k$ accumulations, WDM channels per tile, and pipeline latency (propagation + switching + conversion).

## 4. "Extruded brush" bristle (channel/voxel)

```text
Longitudinal section of a bristle (isolated channel):

   Base plane ======┓  (horizontal waveguide, λs/λc distribution)
                    ╲ 45°
                     ╲  micro-mirror/facet
                      ▼
                    ┌───┐  z3  [VO2 voxel]      (latch/switching, 800 nm)
                    ├───┤  z2  [Sb2S3 voxel]    (NV weight/memory, 650 nm)
                    ├───┤  z1  [Spiropyran voxel] (mask/config, 365/520 nm)
                    ├───┤  z0  [Azobenzene voxel] (trim/delay, 365/450 nm)
                    └─┬─┘
                      │ return/readout (45° reflection or drop waveguide)
                      ▼
   Base plane <======┛

Lateral isolation: low-index cladding / absorbing barrier (anti-crosstalk).
Thermal confinement: micro-barriers around 300 °C regions (Sb2S3 write).
```

## 5. Signal and wavelength map

| Signal | λ / stimulus | Direction | Function |
|---|---|---|---|
| Data $\lambda_s$ | Operating band (e.g. NIR, stable) | Host→module→host (loop) | Vectors/activations/results |
| Sb₂S₃ prog. | 650 nm (optical) / 300 °C (thermal) | Control → M1 | NV weight/memory write |
| VO₂ control | 800 nm / 68 °C | Control → M2/switches | Switching, latches, threshold |
| Spiropyran control | 365 nm (open) / 520 nm (close) | Control → M0 | Routes, masks, configuration |
| Azobenzene control | 365 nm (t→c) / 450 nm (c→t) | Control → M3/trim | Phase/delay calibration |

## 6. Temporal pipeline (kernel execution)

```text
Time →
[DMA in / fetch desc] [cfg M0/M1] [inject λs] [propagate+MAC] [accumulate M2] [O/E + DMA out] [IRQ]
        |                  |            |              |              |             |
      edge              control       data         optical         optical        edge
                         (pulses)       in                             out

Overlap: double buffering (while tile A computes, tile B loads the next data/weights).
```

## 7. Considerations for optimal implementation
- **Partitioning:** maximize locality in M1/M2 to reduce Sb₂S₃ reprogramming and O/E conversions.
- **WDM:** multiplex $\lambda_s$ channels to increase throughput per bristle/tile.
- **Thermal:** schedule 300 °C writes and VO₂ operation to avoid drift; thermal sensors at the edge with feedback to the scheduler.
- **Calibration:** startup routine that sweeps Azobenzene/gains and stores correction coefficients per tile.
- **Reliability:** error detection (CRC in frames, post-write verification reads in Sb₂S₃/Spiropyran) and reporting via status registers.
