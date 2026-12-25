## 1. Physical limit: attenuation budget (Light Attenuation Budget)
- Polymer loss (0.1–0.5 dB/cm), optical budget 15 dB → max line: 150 cm (best, 0.1 dB/cm), 30 cm (worst, 0.5 dB/cm).
- Architectural solution: transverse passes of 10–15 cm → very long sheets without total attenuation. ≤ 30 cm? (25–30 cm average).

## 2. Sheet v1: geometry and capacity
- Footprint: 10 × 100 cm → area 1000 cm² (1,000 cm² expected).
- Parallel channels: pitch 0 µm → 2000 channels (2,000 expected).
- Useful linear length per channel: 68.6 cm (100 cm - fold bends ≈ 31 cm).
- Nodes per channel: 3430 (3,430 expected) [spacing 200 µm].
- **Total optical nodes per sheet: 6.86 M (≈6.86M expected)**
- Check: 3430 nodes/channel × 2000 channels = 6.86M ≈ 6.86M (ratio 1.000).

## 3. Performance regimes (TOPS simulation)
- Conservative (1 λ, 100 MHz, 2 ops/node): **1,372 TOPS** (expected ≈1,370) [ratio 1.001].
- Optimized (16 λ, 1 GHz, 31.9 implicit ops/node): **219,000 TOPS** (expected ≈219,000) [ratio 1.000].
- Real bottleneck: PCIe 5.0 x16 (800 Gbps) ≈ 100–400 effective TOPS (specification). The sheet processes >> in the core; PCIe limits it.

## 4. Sheet scalability in the system (estimated hydraulic flow)
- Desktop (5 L tank): 4 sheets in parallel (area ≈ 0.4 m²). Pump load: 6.0 L/min → within useful capacity of PC pump.
- 4U rack: 32 sheets (4 banks × 8): area = 3.20 m² (≈3.2 m², expected ≈ 3.2 m² ✓).
- Hydraulic limit: beyond ~32 sheets, inter-sheet ΔP requires industrial pumps (2× typical pump); pressure drop (f · L/D · ρ · v²/2, L≈32 cm, D≈0.5 mm, 3 mm spacers).
