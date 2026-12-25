# G2 Thin-film Membrane Stack (EO-tuned) — Focused design

## Principle
Stacked F–P membranes/cavities with optical thickness $n d$ tunable by electro-optic index: $\delta \approx \frac{4\pi n(E) d \cos\theta}{\lambda} + \phi_r$. Switching/weighting is done by **constructive/destructive interference** conditions per layer and wavelength (vertical WDM).

## Composition
- Dielectric multilayer (e.g. SiN/SiO2/TiO2, or open EO polymers (PMMA/PS/Zeonex/Topas) + EO material/structure (TFLN/BTO or other platforms) to control $n$.
- Integration in bristles/cores of the 3D array (brush) for high density per mm³.
- Coupling to waveguides/WDM buses and differential/balanced detection where applicable.

## Reference parameters
- 5.5 TOPS/tile, 192 MB, 3.2 TB/s, 3 ps inference, 1e-11 s reconfig, 2 effective bits/cell, cost idx 1.85, feas 2/5.

## Role in the hierarchy
- L1/L2: fast buffers/compute by resonant retention and EO tuning. L3: limited NV capacity, combine with M1 polymer PCM (diarylethene/spiropyran, A1/H3) for stationary weights.

## Replaceable interfaces
- EO platform replaceable (TFLN, BTO, EO polymers, etc.) according to availability/FTO. Standard dielectric materials for the base passive stack. Documented OMCC control/calibration interface.

## Suggested validation
1. Multilayer TMM (R/T, IL, tolerances ±nm, thermal/angular sensitivity). 2. Δn(E) model and speed/energy. 3. WDM link budget and MB/TOPS density per cm³. 4. Tunable cavity prototype.
