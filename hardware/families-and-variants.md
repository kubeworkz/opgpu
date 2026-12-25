# OPGPU architecture families and variants (fast response and interference)

> Conceptual exploration document (v0.8). It defines design **families** and variants derived from the OPGPU concept so that implementers can choose paths by speed, efficiency, manufacturing maturity, and cost. Emphasis on **fast response** and on the explicit use of **additive and destructive interactions (interference)** for compute and switching. Status: open reference (not experimentally validated).  
> **Public domain (stated goal):** free use for everyone; published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).

## 1. Common optical principles

### 1.1 Additive and destructive interference as a compute primitive
- **Coherent optical sum/subtraction:** in a coupler or MZI, the fields $E$ combine as $E_{out}\propto E_1 \pm E_2 e^{i\Delta\phi}$; the power/intensity reflects constructive (additive) or destructive (subtractive) interference depending on the relative phase $\Delta\phi$.
- **Product and MAC (multiply–accumulate):** a weight is encoded as transmittance/phase $w_i$ (attenuation + phase shift); the input as amplitude $x_i$. Coherent or interferometric detection produces terms proportional to $w_i x_i$, and the sum is done by superposition in waveguides/couplers (optical accumulation).
- **Subtraction and sign:** obtained by a phase shift of $\pi$ (inversion), by complementary outputs of an MZI (bar/cross ports), or by **balanced detection** ($I_+ - I_-$), canceling common-mode terms and noise.
- **Unitary/non-unitary matrices:** MZI networks (Clements/Reck) implement linear transformations by programmable interference; combined with attenuation (e.g. optical SVD) they cover general linear operations.
- **Coherence condition:** additive/destructive operations depend on phase coherence and path stability; they require phase control (trim), coherent lasers, or self-reference depending on the variant.

### 1.2 Design axes
| Axis | Options | Impact |
|---|---|---|
| Tuning/switching mechanism | PCM, thermo-optic, electro-optic (Pockels/Kerr), carriers (Si), mechanical/MEMS, liquid/photochemical | Speed, energy, non-volatility |
| Detection | Direct, coherent, balanced | Sign/subtraction, SNR, complexity |
| Encoding | Intensity, phase, complex (I/Q), WDM | Density, robustness, arithmetic |
| Weight volatility | Non-volatile (PCM/ferroelectric) vs volatile (EO/carriers) | Reconfiguration cost, load latency |
| **Capacity** | Compute (TOPS), optical memory/weights (bits/cell, MB/module), bandwidth (TB/s), 2D vs 3D | Model/kernel scale, data locality, effective throughput |

## 2. Architecture families

### 2.1 Family A — Programmable coherent interferometric (OPGPU base, evolution)
- **Principle:** MZI meshes/crossbar where each cell applies phase/attenuation; the output is the interferometric sum (constructive/destructive) of weighted contributions.
- **Elements:** splitters/combiners, phase shifters, balanced detectors for sign.
- **Variants:**
  - **A1 (non-volatile PCM, reference):** weights in Sb₂S₃ (M1), VO₂/spiropyran control; optimized for inference and stationary weights. *Inference* speed is high (optical propagation) but *reprogramming* is slow/expensive (PCM thermal/optical).
  - **A2 (hybrid PCM + EO):** coarse/persistent weights in PCM and fast fine correction/tuning in EO modulators (phase) for dynamic calibration and incremental update.
  - **A3 (coherent I/Q):** phase and quadrature encoding for complex arithmetic and higher density per carrier.
- **Strengths:** direct mapping to MVM/GEMM, native subtraction by interference/balanced detection. **Challenges:** phase stability, accumulated losses, calibration (OMCC).

### 2.2 Family B — High-$Q$ resonant (BIC / microrings / crystal photonics)
- **Principle:** tunable resonators that control coupling and phase; interference between the resonant and direct path (Fano/EIT type) produces sharp transmission/reflection transitions (constructive/destructive in narrow bands).
- **Elements:** rings/microdisks, BIC/quasi-BIC cavities, bus waveguides.
- **Variants:**
  - **B1 (PCM-BIC):** PCM patch in a BIC cavity for large contrast with low switching energy (strong field confinement).
  - **B2 (EO-resonant):** electro-optic index tuning in the resonator for fast response.
  - **B3 (massive WDM):** resonator bank per wavelength for spectral parallelism (sum over $\lambda$).
- **Strengths:** small footprint, high selectivity, energy efficiency by confinement. **Challenges:** thermal/manufacturing sensitivity, limited bandwidth, coupling control.

### 2.3 Family C — Ultrafast electro-optic (Pockels / integrated modulators)
- **Principle:** Pockels effect (index change $\propto$ electric field, response almost instant at device scale) in MZI/ring to modulate phase/amplitude at tens to hundreds of GHz.
- **Typical platforms/materials:** thin-film LiNbO₃ (TFLN), BaTiO₃ (BTO), PZT/PLZT, EO polymers, Si–organic hybrids (used as platform options for implementers).
- **Variants:**
  - **C1 (high-speed volatile EO mesh):** dynamic weights/operations in EO modulators; ideal for fast kernel reload and high-rate signals (real-time GPU/NPU). Requires external/optical memory for persistence.
  - **C2 (emerging non-volatile EO, e.g. ferroelectric/topological):** combines EO switching speed and retention (fast reconfigurable weights), a bridge between A1 and C1.
  - **C3 (optical DAC / fast weighting):** high-speed encoding of $x_i$ or $w_i$ for streaming.
- **Strengths:** very low reconfiguration latency, large bandwidth. **Challenges:** persistence (except C2), RF driver consumption, integration and platform cost.

### 2.4 Family D — Plasmonic / ENZ / near-field (compact and nonlinear)
- **Principle:** plasmonic modes or epsilon-near-zero regimes concentrate the field in sub-lambda volumes, boosting index changes, absorption, and nonlinearity; interference between localized and propagating modes enables switching/mixing.
- **Elements:** nanoantennas, hybrid dielectric–metal waveguides, TCO/ENZ layers (e.g. ITO/CdO), integration with PCM/2D.
- **Variants:**
  - **D1 (plasmonic-PCM):** hotspot for low-energy/area PCM switching.
  - **D2 (ENZ for activation/modulation):** nonlinearity and fast tuning for NPU activation functions or mixing.
  - **D3 (programmable metasurface):** local wavefront/phase control in dense arrays.
- **Strengths:** extreme compactness, strong interaction, potentially ultrafast response. **Challenges:** ohmic losses, coupling to waveguides, thermal management.

### 2.5 Family E — All-optical nonlinear (Kerr / carriers / 2D materials)
- **Principle:** light controls light via nonlinearity $\chi^{(3)}$ (Kerr, carriers, saturation) or $\chi^{(2)}$ in suitable materials; interference converts nonlinear phase changes into intensity modulation.
- **Elements:** high-nonlinearity SOI/SiN waveguides, cavities, 3R-MoS₂/TMDs, semiconductors.
- **Variants:**
  - **E1 (Kerr/MZI switching):** self/cross-phase switch in an interferometer.
  - **E2 (ultrafast 2D/TMD):** modulation/polarization at fs–ps scales in resonant structures.
  - **E3 (nonlinear logic/interference):** gates based on interference thresholds (constructive→"1", destructive→"0").
- **Strengths:** no O-E-O conversion in the control loop, potentially ultrafast. **Challenges:** required optical power, crosstalk, stability, and cascadability.

### 2.6 Family F — Free space / diffractive / metasurface (massive parallelism)
- **Principle:** propagation and interference/diffraction in 2D/3D (optical Fourier, diffractive layers) perform linear transformations and correlations with high parallelism; the sum is interference at the detection plane.
- **Variants:**
  - **F1 (programmable metasurface in waveguide/plane):** reconfigurable (PCM/EO) for tensor front-end.
  - **F2 (hybrid brush + diffractive):** the 3D array (brush) as a weight/voxel bank and a diffractive stage for global mixing.
- **Strengths:** throughput and spatial parallelism. **Challenges:** alignment, analog precision, integration with PCIe/addressable optical memory.

### 2.7 Family G — Stacked thin-film membranes / Fabry–Pérot cavities (interference by thickness)

- **Physical principle (everyday analogues):** the same thin-film interference that produces colors in **soapy water** or fringes in **Young/hair**-type experiments depends on the optical thickness $n d$ and the wavelength $\lambda$. For a sheet/membrane, the phase difference between reflections (or transmissions) is $\delta \approx \frac{4\pi n d \cos\theta}{\lambda} + \phi_r$, giving **constructive maxima** and **destructive minima** selective in $\lambda$. Stacking membranes of different thicknesses yields spectral/functional responses programmable per layer.
- **Translation to compute in "cores"/bristles:** inside each bristle or voxel of the 3D brush, dielectric membranes (or Fabry–Pérot/etalon cavities) are stacked with calibrated thicknesses. Each layer acts as an interferometric selector/weighter (pass/block/attenuation/phase per $\lambda$), allowing:
  - **WDM parallelism in a small volume:** multiple $\lambda$ channels processed in the same lateral footprint through vertical stacking (nm–µm per membrane, many layers per "core").
  - **Compute by constructive/destructive interference:** sum/subtraction and filtering when combining layer/cavity outputs (e.g. differential detection, coupled etalon networks), analogous to the observable maxima/minima on the wall or in the soap film.
  - **High density/capacity:** more functional elements per mm³ by using the vertical axis (complementary to the extruded brush).
- **Elements:** multilayer membranes (SiN/SiO₂/TiO₂/Ta₂O₅ or compatible oxides/dielectrics), F–P cavities, thickness-controlled spacers, waveguide/fiber couplers, optionally pixels per bristle.
- **Tuning (for speed):**
  - **Index $n$ (fast):** electro-optic (Pockels), carriers, or tunable materials to shift the interference condition without moving mass.
  - **Phase/state (non-volatile or latching):** PCM in selective layers for persistent weights.
  - **Thickness $d$ (MEMS/deformable membrane):** mechanical cavity adjustment; larger travel but typically slower than EO.
- **Variants:**
  - **G1 (passive WDM stack by thickness):** fixed-thickness membranes for compact spectral filter/weighting banks (high capacity per volume, no fast reconfiguration).
  - **G2 (index-tunable stack, EO):** membranes/cavities with EO control for **fast** reconfiguration (ps–ns) and dynamic compute in a small space.
  - **G3 (PCM+EO hybrid in membranes):** persistent base weights (PCM/layer) and fast fine tuning (EO) per channel/layer.
  - **G4 (F–P/MEMS):** cavities tunable by effective thickness for calibration or lower-rate switching.
- **Strengths:** very high volumetric density, natural spectral parallelism, direct use of constructive/destructive interference by thickness design, potential for vertical integration in the brush. **Challenges:** nanometer thickness/flatness tolerances, interface losses, angular/thermal sensitivity, uniformity across bristles, and manufacturing/stacking complexity.
- **Link to everyday experiments:** the "bright fringe" equals a constructive condition (reinforced output/weight) and the "dark or black fringe/band" equals destructive cancellation (blocking/subtraction), translated to thicknesses $n d$ and controlled wavelengths inside the core.

## 3. Indicative comparison (families)

| Family | Typical response time (tuning/switching) | Non-volatility | Additive/destructive interference | Integration maturity | Best fit in OPGPU |
|---|---:|---|---|---|---|
| A. Interferometric PCM/mixed | ps–ns (inference); µs–ms (PCM reprog.) | High (A1/A2) | Native (MZI/balanced) | Medium | Stationary weights, MVM, current base |
| B. Resonant BIC/ring | ps–ns (EO/optical); limited by $Q$ | Depends on actuator | Fano/resonant interference | Medium | Dense cells, WDM, efficiency |
| C. Electro-optic (Pockels) | ps (sub-ns) | Low (C1) / medium-high (C2) | MZI/ring | Medium–high (by platform) | Fast reload, streaming, dynamic tiles |
| D. Plasmonic/ENZ | fs–ps (potential) | Depends | Local + coupled | Low–medium | Activations, hotspots, compactness |
| E. All-optical nonlinear | fs–ps | N/A (signal) | Nonlinear threshold/phase | Low–medium | Logic/activation without O-E-O |
| F. Diffractive/metasurface | ps–ns (by actuator) | Depends | Sum in far field/plane | Low–medium | Parallel pre/post-processing |
| G. Stacked thin-film membranes / F–P | ns–µs (MEMS/thermo); ps–ns (EO/index); fixed passive without reconfig. | Depends (PCM yes, EO no, MEMS latching) | Constructive/destructive by thickness $n d$ and $\lambda$ | Low–medium (coatings); MEMS/EO more complex | High volumetric density, WDM in "core", compute in a small space |

*The ranges are indicative and depend on material, device, and system; they must be validated by implementation.*

## 4. Suggested product/reference variants (for implementers)

| Variant | Composition | Goal | Trade-off |
|---|---|---|---|
| **OPGPU-Ref (A1)** | MZI + Sb₂S₃/VO₂/azobenzene/spiropyran (current base) | Inference with persistent weights, maximum use of the existing open design | Slow reprogramming |
| **OPGPU-FastReload (A2/C2)** | Persistent PCM + fast EO layer (phase/tuning) | Frequent weight update/online correction with retention | More complexity and drivers |
| **OPGPU-RT (C1)** | High-rate interferometric EO core + external optical memory/buffers | Signal processing/streaming and dynamic kernels | No intrinsic weight persistence |
| **OPGPU-Dense (B1/B3)** | BIC/ring resonant cells + dense WDM | Density and efficiency by confinement | Sensitivity and fine calibration |
| **OPGPU-Hybrid-NL (A + D/E)** | Interferometric linear mesh + ENZ/2D/nonlinear blocks | Activations and nonlinear functions in the optical domain (NPU) | Maturity and losses |
| **OPGPU-3D (F2 + brush)** | 3D brush array + diffractive/interferometric stage | Massive volumetric parallelism | Integration/alignment |
| **OPGPU-Membrane (G2/G3)** | Stacked membranes/F–P in bristle/core with EO tuning (and optional PCM) | High speed and high capacity in a small volume by thickness interference $n d$ and vertical WDM | Manufacturing tolerances, losses, and thermal/angular control |

## 5. Use of additive/destructive interference (design patterns)

1. **Coherent MAC:** $\sum_i w_i x_i$ by superposition; subtraction with a $\pi$ phase shift or differential outputs.
2. **Balanced detection:** useful output $I_1-I_2$ cancels offset and common-mode noise, improves dynamic range.
3. **Crosstalk cancellation:** differential paths and destructive coupling in parasitic modes.
4. **Gates/thresholds:** nonlinear (E) or resonant (B) interference where the constructive case exceeds a threshold and the destructive case inhibits it.
5. **Multiplexing:** sum of WDM/spatial channels on a common bus with separation by filter/interference.
6. **Calibration:** measurement of destructive interference nulls to adjust phase (OMCC/azobenzene).

## 6. Recommendations for open adoption
- **Modularity:** define interfaces between the weight plane (A/B), the fast modulation plane (C/D/E), and the interconnect/memory plane (M0–M3) so that implementers can combine families.
- **Document assumptions:** coherence, loss/phase budget, and laser/detection requirements per variant.
- **Incremental path:** start from A1 (current reference) → A2/B1 (efficiency/density) → C1/C2 or D/E (speed/nonlinearity) according to process capability.
- **Cost/accessibility:** prioritize variants with more available platforms and processes (e.g. SiN/SiPh + PCM) and publish BOM/cost models when prototypes exist.

## 7. Conceptual quantitative comparison (development)

The script `../model_families_development.py` generates a reproducible multi-axis comparison for variants of families A–G and combinations H1–H5, with emphasis on **price, feasibility, speed, reliability, dimensions, and capacity** (TOPS compute, effective memory/weights, and bandwidth). Outputs: `../outputs/families_dev_comparison.{md,csv,json}` and `../figures/families_dev_{axes,speed_cost,reliability_feasibility,capacity_speed}.png`.

For creative combinations between families and an openness/IP strategy, see [`family-combinations-openhw.md`](family-combinations-openhw.md).

> The values are conceptual order-of-magnitude estimates (not quotes or measurements); they must be recalibrated with process, prototype, and supply-chain data.

## 8. Future work
- Comparative modeling per family (latency, energy/op, IL, density, phase stability, effective capacity) with calibrated parameters.
- Cell prototypes: MZI-PCM (A1), BIC-PCM resonator (B1), and EO phase modulator (C1) for characterization.
- Evaluation of coherence and balanced detection in the 3D brush array and its impact on accuracy and effective capacity.
