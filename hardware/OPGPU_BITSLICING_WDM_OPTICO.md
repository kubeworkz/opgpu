# OPGPU Optical Bit-Slicing WDM — AI Precision with Ternary Memories (CC0 1.0, public domain)

> **Version:** 1.0 — 2026-11-19
> **Status:** conceptual specification. Not a design ready for fabrication.
> **Public domain:** defensive prior art (defensive disclosure): mapping of bits to WDM channels with calibrated gains and ternary memories (Sb₂S₃ PCM).

## 1. Goal

Enable high-precision AI operations (INT8/FP16-like) using ternary optical memories (MZI + Sb₂S₃ PCM: high states (~+), low (~0), no arrival/Z), by decomposing weights into bits distributed over WDM channels — "optical bit-slicing". The individual ternary cell may not be accurate; the weighted sum over WDM channels (each bit with its calibrated gain β_i = 2^i·β_0) recovers AI weights of precision on par with a 12-bit ADC.

## 2. Mathematical basis

Base optical computation (MVM):

```
y = W · x
```

where W is the weight matrix and x the activation vectors. Each entry w_ij is decomposed into bits:

```
w = Σ_k b_k · β_k        (b_k ∈ {0,1}; β_k = 2^k · β_0)
```

The optical cell of bit k (ternary MZI+PCM cell) adds to the input beam:

- b_k = 1: transmits β_k × x
- b_k = 0: does not transmit (state Z)
- (alternative state 1 for dual bit plane)

The photodetector receives:

```
y ≈ Σ_k b_k · β_k · x
```

Recovering w = Σ b_k·2^k: with a 12-bit ADC and SNR margin ≥ 13 bits per bit.

## 3. Value encoding (effective integer number)

### 3.1 Ternary cells
Cell states (MZI + Sb₂S₃ PCM):
- **1 (high):** calibrated transmission T_i ≈ β_i (per-channel optical reference).
- **0 (low/absent):** no arrival (Z).
- **Z (intermediate):** double absence/state for redundancy (open design).

### 3.2 WDM bit-slicing
- N bits: N WDM channels λ_0..λ_{N-1} in C-band (1530–1565 nm), standard WDM spacing (100/200 GHz).
- Channels for bits: λ_0..λ_{N-2}; λ_sign channel for sign/noise (optional design).
- Calibrated gains: β_i = 2^i·β_0 (β_0 ≈ ADC efficiency unit).
- Control signals: optical writing (650 nm, Arrhenius) + thermal tuning by OMCC to align β_i.

### 3.3 Example: INT8 weight
```
w = b7·128 + b6·64 + b5·32 + b4·16 + b3·8 + b2·4 + b1·2 + b0·1
```
- Cell i: MZI tile i, Sb2S3 PCM, λ_i = 1530 + i·0.04 nm (200 GHz spacing)
- β_i = 2^i · β_0
- Result: ADC measures Σ b_i·2^i·β_0 → w.

## 4. Open pseudocode (open reference, CC0 1.0)

```python
# Pseudocode — open reference, public domain (CC0 1.0)
def encode_weight(w, bits=8, wdm_base=1530, wdm_sp=0.04, beta0=1.0):
    cells = []
    for i in range(bits):
        b = (w >> i) & 1
        cells.append({
            "state": b,                 # 1 = T_i, 0 = Z
            "lambda": wdm_base + i * wdm_sp,
            "gain": 2**i * beta0,
        })
    return cells

def decode_result(measurements, cells):
    total = 0
    for m, c in zip(measurements, cells):
        if c["state"] == 0:
            continue
        d = round(m / c["gain"])  # measured T_i; d ∈ {0,1}
        total += d * c["gain"]
    return total

def calibrate_cell(cell, optical_ref, temp, wdm_chan, ppm):
    # Determine gain beta_i and dependence T(T): Arrhenius
    # Example: optical write (650 nm) + OMCC adjustment
    # Returns (T_i(T), ppm_drift)
    pass
```

Cell pseudocode (MZI → state mapping):
```
write_state(cell, state):
    # OMCC command: set MZI bar/through via PCM programming (650 nm)
    # OMCC: T_i telemetry via ADC; Arrhenius correction
    pass
```

## 5. Precision and tolerance

- 12-bit ADC (≥ 13 bits margin per most significant bit).
- β_i tolerance: ±10% of the least significant bit gain.
- Optional redundancy: 2 cells per MSB bit (Z-state reused as redundancy) → error correction.
- Bandwidth validation: β_i distributed 20–30% above nominal value (safeguard).

## 6. Integration with the OPGPU architecture

- Bit-slicing cells: MZI tiles (section 4.2 of DISAGGREGATED_ARCHITECTURE.md).
- WDM channels: β_i uses 16 λs (8–12 bits of precision).
- OMCC control: optical commands per cell (DISAGGREGATED_ARCHITECTURE.md / OPGPU_TRANSCEIVER_PCIE5_STANDARD.md spec).
- Optical flow: 2 nodes sum λ_i → ADC at RX O/E.
- Compute: thermal action according to Sb₂S₃ (diarylethene/spiropyran, large Δn).

## 7. Verification and open tools (conceptual status)

- **Precision simulation:** pseudocode + Monte Carlo models of β_i with noise distribution + Arrhenius drift; estimate SNR per bit.
- **Open reference:** pseudocode + flow diagrams (optical compute and calibration).
- **Status:** conceptual/simulated (S1–S4); no physical prototype to validate yet.

## 8. License

**CC0 1.0 — public domain.** Defensive disclosure: mapping of bits to WDM channels with calibrated gains (2^i·β_0) and Sb₂S₃ ternary memories is published as prior art to make "around" patents on the design harder.

## 9. Useful references

- Róos et al. (2015) — *Nature Photonics* 9, 725-732, DOI:10.1038/nphoton.2015.182 (integrated photonic memory, multilevel PCM).
- Feldmann et al. (2019) — *Nature* 569, 208-214, DOI:10.1038/s41586-019-1157-8 (integrated optical weights).
- Arbabi & Goddard (2013) — *Optics Letters* 38(19), 3878-3881, DOI:10.1364/OL.38.003878 (dn/dT in SiN/SiOx).
- Meep (GPL-2.0) — EM/FDTD for waveguides; gdstk (BSL-1.0) — GDSII.
- Zenodo: DOI 10.5281/zenodo.24323250 (v0.3.0).
