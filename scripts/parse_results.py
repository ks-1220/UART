#!/usr/bin/env python3
"""
File: parse_results.py
Description: Log parsing script that extracts PASS/FAIL status, match/mismatch statistics,
             assertion failure counts, and functional coverage from simulation log files.
"""

import os
import re
import sys
from pathlib import Path

def parse_log(log_path):
    if not os.path.exists(log_path):
        return {
            "file": os.path.basename(log_path),
            "status": "LOG_MISSING",
            "matches": 0,
            "mismatches": 0,
            "assertion_errors": 0,
            "coverage_pct": "N/A"
        }

    with open(log_path, 'r', encoding='utf-8', errors='ignore') as f:
        content = f.read()

    # Regex patterns
    match_pattern = re.compile(r'Total Matches\s*:\s*(\d+)')
    mismatch_pattern = re.compile(r'Total Mismatches\s*:\s*(\d+)')
    assert_pattern = re.compile(r'\[ASSERT\]|Assertion error|SVA ERROR', re.IGNORECASE)
    coverage_pattern = re.compile(r'Final Functional Coverage\s*:\s*([\d\.]+)%')
    status_pattern = re.compile(r'STATUS\s*:\s*(TEST PASSED|TEST FAILED)')

    matches = match_pattern.findall(content)
    mismatches = mismatch_pattern.findall(content)
    assert_errors = len(assert_pattern.findall(content))
    coverage = coverage_pattern.findall(content)
    status_match = status_pattern.findall(content)

    total_matches = int(matches[-1]) if matches else 0
    total_mismatches = int(mismatches[-1]) if mismatches else 0
    coverage_pct = f"{float(coverage[-1]):.2f}%" if coverage else "N/A"

    if status_match:
        status = status_match[-1]
    elif total_mismatches == 0 and assert_errors == 0 and "TEST PASSED" in content:
        status = "TEST PASSED"
    elif "TEST FAILED" in content or total_mismatches > 0 or assert_errors > 0:
        status = "TEST FAILED"
    else:
        status = "COMPLETED"

    return {
        "file": os.path.basename(log_path),
        "status": status,
        "matches": total_matches,
        "mismatches": total_mismatches,
        "assertion_errors": assert_errors,
        "coverage_pct": coverage_pct
    }

def print_summary_table(results):
    print("=" * 80)
    print(f"{'Simulation Log':<30} | {'Status':<12} | {'Matches':<8} | {'Mismatches':<10} | {'Assert Errs':<11} | {'Coverage':<8}")
    print("=" * 80)
    for res in results:
        print(f"{res['file']:<30} | {res['status']:<12} | {res['matches']:<8} | {res['mismatches']:<10} | {res['assertion_errors']:<11} | {res['coverage_pct']:<8}")
    print("=" * 80)

def main():
    reports_dir = Path(__file__).parent.parent / "reports"
    if not reports_dir.exists():
        print(f"[WARNING] Reports directory {reports_dir} does not exist.")
        sys.exit(0)

    log_files = list(reports_dir.glob("*.log"))
    if not log_files:
        print(f"[INFO] No log files found in {reports_dir}")
        sys.exit(0)

    results = [parse_log(log) for log in log_files]
    print_summary_table(results)

if __name__ == "__main__":
    main()
