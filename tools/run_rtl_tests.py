#!/usr/bin/env python3
"""Compile and run the self-checking RTL testbenches in a temporary folder.

Usage:
    python tools/run_rtl_tests.py

Each testbench and its DUT are copied to a temporary folder. The bench is
compiled with iverilog and run with vvp there, so VCD and compiled files never
enter the repository. Exits 0 when all benches pass, 1 otherwise.
"""
from __future__ import annotations

import pathlib
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent

TESTS = [
    (
        "tb_opgpu_odd_controller",
        ["rtl/tb_opgpu_odd_controller.v", "rtl/opgpu_odd_controller.v"],
    ),
    (
        "tb_opgpu_odd_controller_v2",
        ["rtl/tb_opgpu_odd_controller_v2.v", "rtl/opgpu_odd_controller_v2.v"],
    ),
    (
        "tb_opgpu_thermal_comp",
        ["rtl/tb_opgpu_thermal_comp.v", "rtl/opgpu_thermal_comp.v"],
    ),
    (
        "tb_opgpu_tc1_controller",
        ["rtl/tb_opgpu_tc1_controller.v", "rtl/opgpu_tc1_controller.v"],
    ),
    (
        "tb_opgpu_tc1_thermal_top",
        [
            "rtl/tb_opgpu_tc1_thermal_top.v",
            "rtl/opgpu_tc1_thermal_top.v",
            "rtl/opgpu_tc1_controller.v",
            "rtl/opgpu_thermal_comp.v",
        ],
    ),
]


def run_test(name: str, sources: list[str]) -> bool:
    with tempfile.TemporaryDirectory(prefix=f"opgpu_{name}_") as tmp:
        tmp_dir = pathlib.Path(tmp)
        local_sources = []
        for rel in sources:
            src = ROOT / rel
            dst = tmp_dir / src.name
            shutil.copy2(src, dst)
            local_sources.append(str(dst))
        sim = tmp_dir / f"{name}.vvp"

        print(f"=== {name} ===")
        comp = subprocess.run(
            ["iverilog", "-Wall", "-o", str(sim), *local_sources],
            capture_output=True,
            text=True,
            errors="replace",
        )
        if comp.stdout:
            print(comp.stdout, end="")
        if comp.stderr:
            print(comp.stderr, end="", file=sys.stderr)
        if comp.returncode != 0:
            print(f"[RUNNER] FAIL: compile failed for {name} (exit {comp.returncode})")
            return False

        run = subprocess.run(
            ["vvp", str(sim)],
            cwd=tmp_dir,
            capture_output=True,
            text=True,
            errors="replace",
        )
        if run.stdout:
            print(run.stdout, end="")
        if run.stderr:
            print(run.stderr, end="", file=sys.stderr)
        if run.returncode != 0:
            print(f"[RUNNER] FAIL: {name} exited with code {run.returncode}")
            return False

        print(f"[RUNNER] PASS: {name}")
        return True


def main() -> int:
    if shutil.which("iverilog") is None or shutil.which("vvp") is None:
        print("iverilog and vvp must be in PATH")
        return 1

    failed = []
    for name, sources in TESTS:
        if not run_test(name, sources):
            failed.append(name)

    if failed:
        print(f"RTL testbenches failed: {', '.join(failed)}")
        return 1
    print("All RTL testbenches passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
