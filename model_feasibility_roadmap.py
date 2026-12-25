#!/usr/bin/env python3
"""
Feasibility roadmap model: consolidates existing simulation/analysis outputs
(objective combo, manufacturable dims, system P1-P3 context) into a
simulation-first plan to make prioritized OPGPU candidates feasible.

Conceptual, reproducible from repo outputs. Not a fabrication-ready design.
"""
from __future__ import annotations

import csv
import json
import math
import os
from datetime import datetime, timezone

OUT = "outputs"
FIG = "figures"

PRIORITY = ["H3", "G2", "G3", "H1", "H4"]

# Target envelopes (conceptual) for "make feasible"
TARGETS = {
    "edge": {"tops": 50, "mem_gb": 8, "bw_tbps": 1.0, "power_w": 75, "form": "module/card"},
    "workstation": {"tops": 300, "mem_gb": 48, "bw_tbps": 4.0, "power_w": 300, "form": "PCIe accelerator"},
    "datacenter": {"tops": 800, "mem_gb": 96, "bw_tbps": 8.0, "power_w": 600, "form": "OAM/SXM-class"},
}

# Feasibility axes (0-1, higher = more feasible/mature now), conceptual scoring
# derived/adjusted from repo analyses and known integration burdens
AXES = {
    "H3": {
        "optical_compute": 0.65, "memory_hierarchy": 0.70, "thermal_control": 0.60,
        "manufacturability": 0.65, "yield_packaging_3d": 0.75, "pcie_opencl_openvino": 0.55,
        "cost_access": 0.80, "risk_fto_modularity": 0.80,
        "notes": "Most practical/open path (A1+G1+B3, passive dielectrics + ref A1). Thermal for PCM writes and ring stabilization dominate; 2.5D integration feasible."
    },
    "G2": {
        "optical_compute": 0.75, "memory_hierarchy": 0.45, "thermal_control": 0.75,
        "manufacturability": 0.70, "yield_packaging_3d": 0.80, "pcie_opencl_openvino": 0.55,
        "cost_access": 0.55, "risk_fto_modularity": 0.55,
        "notes": "High speed/BW via EO-tuned membranes; volatile/low NV capacity, EO platform dependence and driver/RF thermal load need management."
    },
    "G3": {
        "optical_compute": 0.72, "memory_hierarchy": 0.75, "thermal_control": 0.55,
        "manufacturability": 0.60, "yield_packaging_3d": 0.70, "pcie_opencl_openvino": 0.55,
        "cost_access": 0.55, "risk_fto_modularity": 0.60,
        "notes": "Balanced NV+fast trim (PCM+EO). Localized PCM write heat (300C) with EO co-integration is the main constraint; good memory density."
    },
    "H1": {
        "optical_compute": 0.70, "memory_hierarchy": 0.85, "thermal_control": 0.45,
        "manufacturability": 0.40, "yield_packaging_3d": 0.35, "pcie_opencl_openvino": 0.50,
        "cost_access": 0.45, "risk_fto_modularity": 0.55,
        "notes": "High NV volumetric capacity (3D brush). Feasibility gated by 3D alignment/yield and heat extraction (segmented heaters, spreader/manifold, sequencing)."
    },
    "H4": {
        "optical_compute": 0.78, "memory_hierarchy": 0.85, "thermal_control": 0.35,
        "manufacturability": 0.35, "yield_packaging_3d": 0.30, "pcie_opencl_openvino": 0.45,
        "cost_access": 0.35, "risk_fto_modularity": 0.40,
        "notes": "Max capacity/throughput potential (tensor volumetric). Highest integration/thermal/alignment burden and FTO sensitivity; requires aggressive 3D packaging/cooling."
    },
}

AXIS_W = {
    "optical_compute": 0.15, "memory_hierarchy": 0.12, "thermal_control": 0.18,
    "manufacturability": 0.15, "yield_packaging_3d": 0.12, "pcie_opencl_openvino": 0.10,
    "cost_access": 0.08, "risk_fto_modularity": 0.10,
}


def load_json(path):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(FIG, exist_ok=True)

    obj = load_json(os.path.join(OUT, "objective_combo_analysis.json"))
    mfg = load_json(os.path.join(OUT, "manufacturable_dimensions.json"))

    variants = {v["key"]: v for v in obj["variants"]}
    fab = {p["key"]: p for p in mfg["proposals"]}
    mod = {}
    for e in mfg["ai_module_estimates"]:
        mod.setdefault(e["proposal"], {})[e["class"]] = e

    rows = []
    for k in PRIORITY:
        v = variants.get(k, {})
        f = fab.get(k, {})
        ax = AXES[k]
        score = sum(ax[a] * AXIS_W[a] for a in AXIS_W)
        # pick edge/workstation module estimates if present
        edge = mod.get(k, {}).get("Edge AI NPU-like", {})
        ws = mod.get(k, {}).get("Workstation/GPU-like", {})
        dc = mod.get(k, {}).get("Datacenter TPU/GPU-like (per accelerator)", {})
        rows.append({
            "key": k,
            "name": v.get("name", k),
            "overall_rank": obj["rankings_objective"]["overall"].index(k) + 1 if k in obj["rankings_objective"]["overall"] else None,
            "open_access_rank": obj["rankings_objective"]["open_access"].index(k) + 1 if k in obj["rankings_objective"]["open_access"] else None,
            "feasibility_rank": obj["rankings_objective"]["feasibility"].index(k) + 1 if k in obj["rankings_objective"]["feasibility"] else None,
            "obj_overall": v.get("obj_overall"),
            "obj_feasibility": v.get("obj_feasibility"),
            "balanced_eff_tops": v.get("balanced_eff_tops"),
            "throughput_tops_tile": v.get("throughput_tops_tile"),
            "memory_capacity_mb_module": v.get("memory_capacity_mb_module"),
            "memory_bandwidth_tbps": v.get("memory_bandwidth_tbps"),
            "fab_cell_area_um2": f.get("fab_cell_area_um2"),
            "fab_cell_volume_um3": f.get("fab_cell_volume_um3"),
            "fab_vertical_pitch_um": f.get("fab_vertical_pitch_um"),
            "thermal_control_elements": f.get("thermal_control_elements"),
            "module_edge_footprint_cm": edge.get("est_footprint_cm"),
            "module_edge_volume_cm3": edge.get("est_module_volume_cm3"),
            "module_ws_footprint_cm": ws.get("est_footprint_cm"),
            "module_ws_volume_cm3": ws.get("est_module_volume_cm3"),
            "module_dc_footprint_cm": dc.get("est_footprint_cm"),
            "module_dc_volume_cm3": dc.get("est_module_volume_cm3"),
            "feasibility_scorecard_0_1": round(score, 4),
            **{f"axis_{a}": ax[a] for a in AXIS_W},
            "notes": ax["notes"],
        })

    # Simulation milestones and experiment mapping
    milestones = [
        {
            "id": "S1", "phase": "Simulation (now)", "title": "Optical/thermal/link budgets per candidate",
            "description": "Loss/IL, phase, and SNR model per path (G1/G2/G3/A1/B3), laser/detector power budget, transient 3D thermal map (PCM write 300C, VO2 <68C, EO/ring drivers), and margins vs manufacturable dimensions.",
            "candidates": "H3,G2,G3,H1,H4",
            "outputs": "margin tables (dB, °C), sensitivities, safe operating points",
            "exit_criteria": "Positive margins in nominal and parametric worst-case; pitch/isolation consistent with manufacturable dimensions"
        },
        {
            "id": "S2", "phase": "Simulation (now)", "title": "System and memory performance (M0-M3/OMCC)",
            "description": "Extend simulate_opgpu_system and hierarchy models: effective throughput under DMA/PCIe queues, E2E latency, weight persistence, M2 refresh, thermal scheduling policies, and OMCC arbitration per profile (GPU/NPU/TPU, OpenCL).",
            "candidates": "H3 (base), G2/G3, H1/H4",
            "outputs": "effective TOPS, utilization, BW, thermal contention, edge/ws/dc scenarios",
            "exit_criteria": "Class goals met (edge/ws/dc) within modeled uncertainty or gaps quantified"
        },
        {
            "id": "S3", "phase": "Simulation (now)", "title": "Electronics and software compatibility (PCIe/OpenCL/OpenVINO)",
            "description": "Model edge latency/bandwidth (PCIe/DMA/MSI-X, queues), microsequence cost, and kernel partitioning; define operator coverage and quantization/calibration for analog precision (heterogeneous OpenVINO path/plugin).",
            "candidates": "Common platform + modules",
            "outputs": "E2E latency budget, supported-ops/fallback map, ICD/plugin requirements",
            "exit_criteria": "Level 1→2 OpenCL path and OpenVINO demo (C/D) viable in functional simulation"
        },
        {
            "id": "S4", "phase": "Simulation (now)", "title": "Reliability, variability, and yield",
            "description": "Monte Carlo of process variations (n, d, coupling, phase, thermal), drift, endurance/retention, ECC/RAS, and redundancy; estimate functional yield vs overhead (manufacturable handicap).",
            "candidates": "H3,G2,G3 (2.5D) and H1,H4 (3D)",
            "outputs": "performance distributions, failure rates, calibration/RAS policies",
            "exit_criteria": "Modeled yield acceptable for a lab prototype and improvement path defined"
        },
        {
            "id": "E1", "phase": "Experiments (later)", "title": "Cells and materials (proof of concept)",
            "description": "Characterize unit elements: λ/4n membranes (G1), EO tuning (G2), PCM switching/write and retention (A1/G3), WDM rings (B3), losses, and thermal stability.",
            "candidates": "G1→B3/A1→G2/G3",
            "outputs": "n, Δn, IL, ER, speed, energy, cycles, retention, thermal dependence",
            "exit_criteria": "Measured parameters within ranges used in S1-S4 or updated model"
        },
        {
            "id": "E2", "phase": "Experiments (later)", "title": "2.5D integration and thermal control",
            "description": "Sub-module prototype (e.g. H3 or G3) with thermal/EO actuators, sensing, and OMCC sequencing; validate 300C/68C isolation, calibration, and basic RAS.",
            "candidates": "H3, G3",
            "outputs": "measured thermal maps, stability, eye/SNR, consumption, repeatability",
            "exit_criteria": "Stable operation under defined write/reconfiguration profiles"
        },
        {
            "id": "E3", "phase": "Experiments (later)", "title": "Electronic edge and system link",
            "description": "PCIe/DMA/MSI-X bring-up on FPGA, E/O-O/E chain, E2E latency, and kernel demo (GEMM/conv) with runtime; test heterogeneous OpenVINO path.",
            "candidates": "Common platform",
            "outputs": "link up, measured throughput/latency, functional accuracy vs reference",
            "exit_criteria": "Correct end-to-end execution with telemetry and reported metrics"
        },
        {
            "id": "E4", "phase": "Experiments (later)", "title": "Integrated module and 3D scaling",
            "description": "Integration of the selected candidate (H3/G3 and, if applicable, H1/H4) into a module with packaging/thermal management; evaluation of performance, density, and reliability at scale.",
            "candidates": "H3/G3 → H1/H4",
            "outputs": "TOPS/W, capacity, long-term stability, yield",
            "exit_criteria": "Demonstrated feasibility for the target class (edge/ws) with reproducible data"
        },
    ]

    summary = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "goal": "Make the OPGPU goal possible: first with simulations, then experiments",
        "priority_order": PRIORITY,
        "targets": TARGETS,
        "scorecard_axes_weights": AXIS_W,
        "candidates": rows,
        "milestones": milestones,
        "assumptions": [
            "Conceptual consolidation based on existing outputs (objective, manufacturable, P1-P3, system); not measurements or a fabrication-ready design.",
            "Axis scores (0-1) are heuristic and must be recalibrated with simulation/experiment results.",
            "Feasible thermal control (PCM ~300C, VO2 <68C, spreading/TEC, OMCC sequencing) is an enabling condition.",
            "OpenCL/OpenVINO compatibility depends on runtime/compiler/ICD maturity and analog precision; PCIe/OpenCL/OpenVINO are nominative.",
        ],
    }

    # JSON
    with open(os.path.join(OUT, "feasibility_roadmap.json"), "w", encoding="utf-8") as f:
        json.dump(summary, f, indent=2, ensure_ascii=False)

    # CSV scorecard
    csv_path = os.path.join(OUT, "feasibility_roadmap_scorecard.csv")
    if rows:
        with open(csv_path, "w", newline="", encoding="utf-8") as f:
            w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
            w.writeheader()
            w.writerows(rows)

    # Markdown
    md = []
    md.append("# Feasibility roadmap (simulation first, then experiments)")
    md.append("")
    md.append(f"> Generated: {summary['generated_at']} (UTC). Conceptual consolidation based on repository outputs; not measurements.")
    md.append("")
    md.append("## 1. Priority and goal")
    md.append("")
    md.append("Prioritized candidates (current strategy): **H3** (open/feasible), **G2** (speed/BW), **G3** (balanced NV+tuning), **H1** (volumetric NV), **H4** (capacity ceiling).")
    md.append("Goal: reach demonstrable feasibility per class (edge/workstation/datacenter) through simulations that close physical and system budgets, and derive specific experiments.")
    md.append("")
    md.append("## 2. Feasibility scorecard (0–1, heuristic)")
    md.append("")
    headers = ["Candidate","Name","Scorecard","Optics/compute","M0-M3 memory","Thermal/control","Manufacturability","Yield/packaging/3D","PCIe/OpenCL/OpenVINO","Cost/access","FTO/mod. risk","Bal. TOPS","Mem (MB)","BW (TB/s)","Cell area (µm²)","Edge footprint","WS footprint"]
    md.append("| " + " | ".join(headers) + " |")
    md.append("|" + "|".join(["---"]*len(headers)) + "|")
    for r in rows:
        md.append("| {key} | {name} | {sc:.3f} | {oc} | {mh} | {th} | {mf} | {yp} | {sw} | {ca} | {rf} | {bt} | {mem} | {bw} | {ca2} | {fe} | {fw} |".format(
            key=r["key"], name=r["name"], sc=r["feasibility_scorecard_0_1"],
            oc=r["axis_optical_compute"], mh=r["axis_memory_hierarchy"], th=r["axis_thermal_control"],
            mf=r["axis_manufacturability"], yp=r["axis_yield_packaging_3d"], sw=r["axis_pcie_opencl_openvino"],
            ca=r["axis_cost_access"], rf=r["axis_risk_fto_modularity"],
            bt=r["balanced_eff_tops"], mem=r["memory_capacity_mb_module"], bw=r["memory_bandwidth_tbps"],
            ca2=r["fab_cell_area_um2"], fe=r["module_edge_footprint_cm"], fw=r["module_ws_footprint_cm"],
        ))
    md.append("")
    md.append("## 3. Simulation milestones (first) and experiments (later)")
    md.append("")
    for m in milestones:
        md.append(f"### {m['id']} — {m['title']} ({m['phase']})")
        md.append(f"- **Candidates:** {m['candidates']}")
        md.append(f"- **Description:** {m['description']}")
        md.append(f"- **Outputs:** {m['outputs']}")
        md.append(f"- **Exit criterion:** {m['exit_criteria']}")
        md.append("")
    md.append("## 4. Recommended sequence")
    md.append("")
    md.append("1. **H3** as the lowest-risk path to close S1–S4 and E1–E3 (passives + ref A1, bounded thermal control).")
    md.append("2. **G3/G2** in parallel to mature NV+tuning memory and the high-speed EO path (EO/RF dependencies isolated modularly).")
    md.append("3. **H1/H4** after validating 3D thermal behavior, yield, and packaging (3D thermal and alignment simulation as a precondition for E4).")
    md.append("4. Keep a common interface (optical/electrical/thermal/OMCC) and modular repos/candidates to isolate blocks.")
    md.append("")
    md.append("## 5. Assumptions and limitations")
    md.append("")
    for a in summary["assumptions"]:
        md.append(f"- {a}")
    md.append("")
    with open(os.path.join(OUT, "feasibility_roadmap.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md))

    # Simple figure: scorecard bars (matplotlib)
    try:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
        import numpy as np

        axes_keys = list(AXIS_W.keys())
        labels = ["opt", "mem", "therm", "mfg", "yield/3D", "PCIe/SW", "cost", "FTO/mod"]
        x = np.arange(len(axes_keys))
        width = 0.15
        fig, ax = plt.subplots(figsize=(10, 4.5))
        for i, r in enumerate(rows):
            vals = [r[f"axis_{a}"] for a in axes_keys]
            ax.bar(x + (i - 2) * width, vals, width, label=r["key"])
        ax.set_ylabel("Score (0-1, heuristic)")
        ax.set_title("Feasibility scorecard by axis (prioritized candidates)")
        ax.set_xticks(x)
        ax.set_xticklabels(labels)
        ax.set_ylim(0, 1.05)
        ax.legend(ncol=5, fontsize=8)
        ax.grid(axis="y", alpha=0.3)
        fig.tight_layout()
        fig.savefig(os.path.join(FIG, "feasibility_scorecard_axes.png"), dpi=150)
        plt.close(fig)

        # overall scorecard
        fig, ax = plt.subplots(figsize=(6, 3.5))
        keys = [r["key"] for r in rows]
        vals = [r["feasibility_scorecard_0_1"] for r in rows]
        ax.bar(keys, vals, color=["#4c78a8", "#f58518", "#54a24b", "#e45756", "#72b7b2"])
        ax.set_ylim(0, 1)
        ax.set_ylabel("Weighted scorecard (0-1)")
        ax.set_title("Integrated feasibility (simulation/realization)")
        for i, v in enumerate(vals):
            ax.text(i, v + 0.02, f"{v:.3f}", ha="center", fontsize=9)
        ax.grid(axis="y", alpha=0.3)
        fig.tight_layout()
        fig.savefig(os.path.join(FIG, "feasibility_scorecard_overall.png"), dpi=150)
        plt.close(fig)
    except Exception as e:
        print("figure_warning:", e)

    print(json.dumps({"candidates": len(rows), "milestones": len(milestones), "out": "outputs/feasibility_roadmap.*"}, ensure_ascii=False))


if __name__ == "__main__":
    main()
