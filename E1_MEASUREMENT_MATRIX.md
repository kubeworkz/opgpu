# E1 — Measurable parameter matrix and experimental preparation

> **Goal:** define what to measure per family/candidate to recalibrate S1–S4 models and enable the simulation→experiment transition (roadmap E1–E4). Conceptual/preparatory (does not replace laboratory or safety protocols).

## 1. Common measurable parameters (per device/cell/module)

| Domain | Parameter | Symbol/unit | Typical method/instrumentation | Conditions to sweep | Feeds model |
|---|---|---|---|---|---|
| Optical/passive | Insertion loss | IL (dB) | OSA, power meter, swept-lambda | λ (C/L band), polarization, temperature | S1 link, `spectral_beer_lambert.py` |
| Optical/passive | Extinction ratio / contrast | ER (dB) | OSA/power in ON/OFF states | λ, power, state | S1/S4, `snr_budget.py` |
| Optical/actuation | Index/effective change | Δn, Δn_eff | Interferometry, resonance/F–P spectrum | level/state, T, voltage/field | A1/G2/G3, `mzi_sim.py`, `model_pcm_multilevel.py` |
| Optical/phase | Phase shift | Δφ (rad) | MZI/balanced detection, reconstruction | PCM level, λ, T | P1/P3, S1 |
| Resonance | Q, FSR, λ_res | — | Swept laser + detector, OSA | T, tuning, power | B3/G1/G2/G3 |
| PCM memory | Distinguishable levels, retention | levels, time (s) | Cyclic write/read, temporal drift | pulses, T, time | P1/P2/S4, `model_pcm_multilevel.py` |
| PCM memory | Write energy/cycle | E (pJ–nJ) | Electrical/optical pulse measurement | amplitude, width, rate | S2, thermal |
| Switching | Switching time | t (ps–µs depending on technology) | Pump-probe, fast oscilloscope | state, T | G2/G3/VO₂ |
| Thermal | Temperature map / transient | T(x,y,z,t) (°C) | IR thermography, integrated sensors | duty cycle, power, OMCC sequence | S1, `model_thermal_brush.py` |
| Crosstalk | Optical/thermal between cells | dB, °C | Neighbor ON/OFF measurement, pitch sweep | pitch, activation pattern | S1/S4 |
| Noise/detection | SNR, equivalent noise | dB, NEP | Balanced PD, ESA/time | power, BW, λ | S1/S3, `snr_budget.py` |
| Endurance/fatigue | Cycles to degradation | N cycles, ΔIL/ΔER | Automated cycling | regime, T | P2/S4, `model_reliability_p2.py` |

## 2. Matrix per prioritized candidate

| Candidate | Critical elements to measure | Priority parameters (E1) | Target/model reference (conceptual) | Main risk to close |
|---|---|---|---|---|
| **H3 (A1+G1+B3)** | Sb₂S₃ MZI-PCM cells, passive G1 filters/membranes, WDM rings, 2.5D integration | Δn_eff/Δφ per PCM level, path IL, ER, PCM retention, ring thermal drift, thermal crosstalk (OMCC duty), cycles | Path IL ~10.4 dB (S1 model), nominal thermal margin feasible with sequencing; 4–5 bits/cell target | Worst-case thermal margin and resonance stability under PCM writing |
| **G2 (EO membrane)** | Stacked F–P cavities, EO tuning, drivers | Δn(V), spectral shift, IL, ER, reconfiguration speed, EO power consumption, thermal drift | ps–ns reconfiguration, high BW, path IL ~6.7 dB; no 300°C PCM write | EO dependence, loss/coupling, and thermal/RF stability |
| **G3 (PCM+EO)** | Hybrid membrane (PCM state + EO trim), isolation | Δφ/Δn per PCM and EO state, IL, EO speed, PCM energy/retention, localized thermal crosstalk | IL ~7.1 dB, NV+trim balance; nominal thermal feasibility with duty-cycle | PCM/EO thermal co-integration and multilevel repeatability |
| **H1 (A1+G3+3D)** | 3D stack, vertical waveguides, PCM cells and membranes per plane | IL per plane/via, inter-plane alignment/coupling, Δφ, 3D thermal map, crosstalk, yield per plane | IL ~11.1 dB, high NV capacity; thermal feasibility with sequencing/manifold (nominal and worst-case modeled) | 3D yield/alignment and heat extraction |
| **H4 (G2/G3+F2+A1)** | 3D membranes, F2 diffractive stage, local PCM | Diffractive efficiency/function, total IL, phase uniformity, 3D alignment, distributed thermal, yield | IL ~12.4 dB, capacity ceiling; high process sensitivity | 3D integration/alignment, accumulated losses, and variability |

## 3. Test conditions and recommended sweeps (E1→E2)

- **Optical:** λ in the operating band (and margins), input power (linear regime), polarization, fiber-chip/waveguide coupling.
- **Thermal:** ambient/controlled temperature, write duty cycle (OMCC), pulse sequences, steady state vs transient.
- **Electrical/EO:** voltage/field, pulse width, repetition, power consumption.
- **Reliability:** cycling (PCM/EO endurance), retention at different T, temporal drift, closed-loop calibration.
- **Variability:** sampling per lot/wafer/position, cell-to-cell repeatability (feed S4 σ).

## 4. E1 exit criteria (to recalibrate and move to E2)
- Measured parameters (IL, Δn/Δφ, ER, times, energy, retention, transient T) within the ranges used in S1–S4 **or** a model updated with measured values and recalculated margins.
- Identification of the dominant limiter per candidate (thermal, loss, variability, alignment) and a mitigation plan validated in simulation.
- Traceable data (conditions, uncertainty) stored in `outputs/`/`data/` with provenance for prior-art closure and reproducibility.

## 5. Mapping measurement → model recalibration
- **S1 (`model_s1_link_thermal.py`):** IL per element, couplings, T(t) maps, effective isolation → link and VO₂ margins.
- **S2 (`model_s2_system_profiles.py`, `simulate_opgpu_system.py`):** real latencies, throughput, control/ECC overhead, E/O-O/E efficiency.
- **S3 (`model_s3_pcie_openvino.py`):** queue/DMA times, jitter, effective BW, partition/fallback cost.
- **S4 (`model_s4_variability_yield.py`, `model_s4_cost_overhead.py`):** σ(n,d,coupling,IL,thermal), failure rates, re-mapping/calibration effectiveness → real yield and cost.
- **P1–P3:** PCM levels, noise/precision, retention/endurance, M2 refresh.

## 6. Safety and compliance (reminder)
Lasers (UV/visible/NIR), localized high temperature (PCM ~300 °C), and high voltage/RF in EO require safety controls, PPE, and regulatory compliance in the laboratory/fabrication. Do not perform experiments without a risk assessment.
