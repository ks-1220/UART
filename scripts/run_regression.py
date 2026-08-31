#!/usr/bin/env python3
"""
File: run_regression.py
Description: Python regression automation runner for UART verification suite.
             Executes test suites, captures output logs into reports/,
             and invokes parse_results.py for regression analysis.
"""

import os
import sys
import subprocess
import argparse
from pathlib import Path

def run_cmd(cmd, cwd=None):
    print(f"[RUNNING] {cmd}")
    res = subprocess.run(cmd, shell=True, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    return res.returncode, res.stdout

def main():
    parser = argparse.ArgumentParser(description="UART Verification Regression Runner")
    parser.add_argument("--sim", default="modelsim", choices=["modelsim", "questasim", "icarus"], help="Simulator target")
    parser.add_argument("--runs", type=int, default=3, help="Number of regression runs")
    args = parser.parse_args()

    project_root = Path(__file__).parent.parent
    reports_dir = project_root / "reports"
    scripts_dir = project_root / "scripts"
    reports_dir.mkdir(exist_ok=True)

    print(f"==================================================")
    print(f" UART VERIFICATION REGRESSION SUITE")
    print(f" Target Simulator : {args.sim}")
    print(f" Number of Runs   : {args.runs}")
    print(f"==================================================")

    is_windows = os.name == 'nt'

    for i in range(1, args.runs + 1):
        log_file = reports_dir / f"test_run_{i}.log"
        print(f"\n[RUN {i}/{args.runs}] Executing simulation...")

        if is_windows:
            sim_cmd = f"call {scripts_dir / 'run_sim.bat'} {args.sim}"
        else:
            sim_cmd = f"bash {scripts_dir / 'run_sim.sh'} {args.sim}"

        code, output = run_cmd(sim_cmd, cwd=project_root)

        with open(log_file, "w", encoding="utf-8") as f:
            f.write(output)

        print(f"[RUN {i}/{args.runs}] Saved log to {log_file}")

    print("\n[PARSING REGRESSION RESULTS]")
    parse_script = scripts_dir / "parse_results.py"
    subprocess.run([sys.executable, str(parse_script)], cwd=project_root)

if __name__ == "__main__":
    main()
