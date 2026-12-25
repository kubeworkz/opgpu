# Integrated operating envelope and architecture suggestions (S1–S4, conceptual)

> Combines S1 (link/thermal, duty/layout), S2 (profiles), S3 (OpenVINO queues/partition) and S4 (yield/cost). Planning, not measurements or signoff.

## Summary by candidate and profile

| Candidate | Profile | Fit | Score | Layout | Max duty nom | Max duty worst | Module eff. TOPS | Target TOPS | Est. modules | Retention | Write/reconfig budget | OpenVINO route |
|---|---|---|---:|---|---:|---:|---:|---:|---:|---:|---|---|
| H3 | edge | high | 0.796 | baseline | 0.18 | 0.12 | 3.01 | 8 | 3 | 0.86 | high | C/D (heterogeneous/compiled) |
| H3 | ws | high | 0.776 | baseline | 0.18 | 0.12 | 3.01 | 20 | 7 | 0.86 | high | C/D initial → B/A with maturity |
| H3 | dc | medium | 0.746 | baseline | 0.18 | 0.12 | 3.01 | 80 | 27 | 0.86 | high | B/A target (with C fallback in mixed subgraphs) |
| G2 | edge | high | 0.8 | baseline | 0.0 | 0.0 | 4.933 | 8 | 2 | 0.8968 | n/a | C/D (heterogeneous/compiled) |
| G2 | ws | medium | 0.68 | baseline | 0.0 | 0.0 | 4.933 | 20 | 5 | 0.8968 | n/a | C/D initial → B/A with maturity |
| G2 | dc | medium | 0.65 | baseline | 0.0 | 0.0 | 4.933 | 80 | 17 | 0.8968 | n/a | B/A target (with C fallback in mixed subgraphs) |
| G3 | edge | high | 0.899 | compact | 0.18 | 0.12 | 4.45 | 8 | 2 | 0.89 | high | C/D (heterogeneous/compiled) |
| G3 | ws | high | 0.779 | compact | 0.18 | 0.12 | 4.45 | 20 | 5 | 0.89 | high | C/D initial → B/A with maturity |
| G3 | dc | high | 0.799 | compact | 0.18 | 0.12 | 4.45 | 80 | 18 | 0.89 | high | B/A target (with C fallback in mixed subgraphs) |
| H1 | edge | high | 0.837 | compact | 0.18 | 0.12 | 7.02 | 8 | 2 | 0.78 | high | C/D (heterogeneous/compiled) |
| H1 | ws | high | 0.967 | compact | 0.18 | 0.12 | 7.02 | 20 | 3 | 0.78 | high | C/D initial → B/A with maturity |
| H1 | dc | high | 0.987 | compact | 0.18 | 0.12 | 7.02 | 80 | 12 | 0.78 | high | B/A target (with C fallback in mixed subgraphs) |
| H4 | edge | high | 0.832 | spread_out | 0.25 | 0.18 | 7.399 | 8 | 2 | 0.7399 | high | C/D (heterogeneous/compiled) |
| H4 | ws | high | 0.932 | spread_out | 0.25 | 0.18 | 7.399 | 20 | 3 | 0.7399 | high | C/D initial → B/A with maturity |
| H4 | dc | high | 0.982 | spread_out | 0.25 | 0.18 | 7.399 | 80 | 11 | 0.7399 | high | B/A target (with C fallback in mixed subgraphs) |

## OpenVINO coverage per graph (key routes, S3)

| Graph | A (native, target) | C (heterogeneous, near term) | D (compiled, near term) |
|---|---:|---:|---:|
| CNN_inference | 0.8384 | 0.6178 | 0.6619 |
| Transformer_encoder_block | 0.7363 | 0.5425 | 0.5813 |
| MLP_classifier | 0.8645 | 0.637 | 0.6825 |

## Architecture suggestions based on calculations

### **Recommended base (lowest risk, open): H3 2.5D (A1+G1+B3)**
Edge/workstation: 1 H3-class module (3.01 eff. TOPS, 138 MB eff.) covers S2 targets with margin; use baseline/spread-out layout and OMCC with write duty ≤0.12 (safe worst case)–0.18 (nominal) to respect VO₂. NV persistence in PCM + G1 passives favor open access and stability; initial OpenVINO C/D route.

### **Performance/BW with NV balance: G3 2.5D (PCM+EO)**
When higher BW/TOPS (workstation/datacenter) with NV is required: G3 offers 4.45 eff. TOPS and better density (0.125 eff. TOPS/cm²) with low overhead; requires PCM/EO thermal co-management and spread-out layout for duty headroom. Evolve to B/A routes.

### **Fast reconfiguration (no strong NV): G2 EO**
For dynamic workloads where reconfiguration speed matters more than persistence, use G2 with M2–M3 buffers/refresh and heterogeneous partitioning (fallback for persistent state if applicable).

### **Capacity/scaling (high risk, controlled): H1/H4 3D**
For datacenter/capacity: H1/H4 reach higher effective TOPS/Mem per module after optimization but require hierarchical partitioning, spread-out layout, manifold/thermal vias, 22–26% redundancy, and OMCC remapping. Introduce gradually on a validated 2.5D base (E2→E4).

### **Common platform and software**
Keep a common PCIe/DMA/MSI-X + OpenCL ICD interface; partition graphs (CNN/MLP favorable in C/D, transformer with more fallback until A/B matures). Use deep queues, batching, and coalescing to sustain throughput (S3).

### **Thermal/reliability (enabling condition)**
OMCC sequencing and per-layout duty limits are mandatory in PCM candidates; co-optimize redundancy with effective retention (S4) and closed-loop calibration.

## Additional feasible simulations (no new measurements)

- **Transient 3D thermal FEM** (external tool) calibrated with real layout: close VO₂/ring margins and write density.
- **Noise/E-O-O/E and quantization model** coupled to S1 margins: estimate effective accuracy vs bit-depth and optical power.
- **OpenCL/ICD runtime functional simulator + real graph partitioning** (traces): validate fallback, queue latency, and effective BW (extends S3).
- **Temporal reliability/endurance sweep** with M2 refresh rates and write-rate limited by thermal duty (extends P2/S4).
- **Multi-objective optimization (Pareto cost/TOPS/W/retention)** using `objective_combo_analysis` + S4 cost for per-profile configuration selection.

