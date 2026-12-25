# Article D (draft): Energy consumption and CO2 footprint scenarios for AI inference with non-volatile memory — parametric analysis

**Type:** scenario analysis (modeling), no system measurements.  
**Own contribution:** transparent kWh/CO2 calculation model and sensitivity to efficiency (TOPS/W), PUE/cooling factor, utilization, and electricity mix, separate from performance claims of specific hardware.

## Abstract
We present a scenario framework to estimate annual energy consumption and emissions associated with inference infrastructure, comparing an illustrative reference case with alternative scenarios of higher computational efficiency. The model makes assumptions explicit (power, hours, number of units, cooling overhead, grid carbon intensity) and reports results as conditional ranges. We discuss the possible qualitative impact of zero-power state-retention mechanisms (non-volatility) at the architecture level, noting that their net benefit depends on the full system implementation.

## 1. Introduction
- Context: growth of energy consumption associated with AI compute and the need for comparable metrics.
- Scope: scenarios; no measurements or guaranteed savings are attributed to a specific technology.

## 2. Calculation methodology
- Energy: `E = P · t · N · f_overhead`.
- Emissions: `CO2 = E · I_grid` (with `I_grid` varying by region/time).
- Efficiency scaling: for the same useful work, `E_alt = E_ref / (η_alt/η_ref)` (proportionality assumption, to be discussed).
- Code/data: `../../sustainability_energy.py`, `../../outputs/sustainability_scenarios.*`.

## 3. Scenarios and results (illustrative)
- Illustrative reference: 700 W/unit, 8760 h/year, 10,000 units, ×2 overhead, 0.4 kgCO2/kWh → 122.64 GWh/year, 49.056 ktCO2/year.
- Relative efficiency scenarios 2×/10×/20×: reductions of 50%/90%/95% under the same-useful-work assumption.
- Partial readout budget (simulated demonstrator): estimated power of readout/control subsystems on the order of low watts in the example, with system-level efficiency depending on ADC/DAC, host, and data movement (not included).

## 4. Discussion
- Sensitivity to PUE, real utilization, time profile, electricity mix, and thermodynamic/practical limits.
- Life-cycle impacts (manufacturing, water, e-waste) are outside the current model and must be treated in specific studies with data.

## 5. Limitations
- Simplified model; results are not extrapolable without system validation and cited sources for reference parameters.

## 6. Conclusions
- The scenarios quantify conditional orders of magnitude and serve to compare efficiency assumptions, not to certify the performance of a specific implementation.

## Availability and declarations
- See `../../README.md`, `../../CITATION.cff`. Include citations to public sources for reference figures in the submission version.
