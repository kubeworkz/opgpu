# OPGPU - Mechanical and Parametric CAD Design Package (CC0 1.0) (English translation)

> English rendering of `README_CAD.md` inside `OPGPU_Diseno_3D_Parametrico.zip`. The Spanish ZIP is the archived record.

This package contains the parametric **OpenSCAD** models (`.scad`) ready to export to **STL / STEP** format and 3D print (using technical filament **PETG** or **ASA** with 100% infill for watertightness).

The archive contains `README_CAD.md`, `opgpu_accordion_comb.scad`, `opgpu_immersion_tank.scad`, and `opgpu_vgroove_coupler.scad`.

## Included files

1. `opgpu_accordion_comb.scad`: Upper and lower separator combs. They keep a hydraulic pitch of 3.0 mm between folds and guarantee a minimum bend radius `R >= 5.0 mm` to avoid optical losses from macro-bending.
2. `opgpu_immersion_tank.scad`: Modular liquid immersion tank (deionized water at 25.0 °C) with capacity for 4 folded sheets in parallel, laminar-flow nozzles, internal rails, and 4 hermetic optical feedthroughs (IP68).
3. `opgpu_vgroove_coupler.scad`: Passive alignment block with V-grooves (500 µm pitch) to hold SMF-28 fiber arrays in front of the inverse tapers of the polymer sheet.

## How to generate print-ready STL files

1. Download and install **OpenSCAD** (free and open-source software at `openscad.org`).
2. Open any of the `.scad` files.
3. Press **F6** (Render) and then **F7** (Export as STL).
4. You can change variables such as `num_folds` (number of folds) or `channels` (fiber channels) in the first lines of each file to scale the design to your needs.

Note: the comments inside the archived `.scad` files remain in Spanish. The archive is kept unchanged as the archived design record; the variable names, dimensions, and numbers are the same as described above.
