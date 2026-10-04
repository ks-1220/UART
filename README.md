# 📡 UART Verification Suite & Interactive Simulator

[![Language](https://img.shields.io/badge/SystemVerilog-IEEE%201800-blue)](https://en.wikipedia.org/wiki/SystemVerilog)
[![Python](https://img.shields.io/badge/Python-3.8%2B-brightgreen)](https://www.python.org/)
[![License](https://img.shields.io/badge/License-MIT-orange.svg)](LICENSE)

A production-grade, modular **SystemVerilog Verification Suite** and **Interactive Web Visualizer Dashboard** for a Universal Asynchronous Receiver-Transmitter (UART) protocol IP. This repository provides a complete layered testbench architecture, SystemVerilog Assertions (SVA), Functional Coverage metrics, multi-seed Python regression automation, and a zero-dependency web visualizer dashboard.

---

## 🛠️ Key Features

- **Layered SystemVerilog Testbench**: Clean separation of test cases, environment, generator, driver, monitor, scoreboard, assertions, and coverage components.
- **Protocol Error Injection**: Controllable error knobs for parity corruption and framing errors (stop bit inversion).
- **SystemVerilog Assertions (SVA)**: Concurrent assertions checking protocol start/stop timing, reset clearing, and error flag triggers.
- **Functional Coverage**: Covergroups (`cg_uart`) tracking data corner cases (`0x00`, `0xFF`, `0xA5`, `0x5A`), parity configurations, and stop bit modes.
- **Python Automation Suite**: Multi-seed regression runner (`run_regression.py`) and log parser (`parse_results.py`) producing structured summary reports.
- **Interactive Web Visualizer**: Zero-dependency browser-based visualizer dashboard (`index.html` / `dashboard.html`) for dynamic waveform rendering and live SVA/Coverage tracking.

---

## 🏗️ Verification Environment Architecture

The UART verification framework follows a modular, layered SystemVerilog architecture designed for seamless integration with real RTL or stub models:

```
                  +---------------------------------------------------+
                  |                   uart_tb_top                     |
                  |                                                   |
                  |  +---------------+        +--------------------+  |
                  |  |  uart_test    |        |   uart_coverage    |  |
                  |  +-------+-------+        +---------^----------+  |
                  |          |                          |             |
                  |  +-------v-------+        +---------+----------+  |
                  |  |    uart_env   |        |  uart_assertions   |  |
                  |  +---+---+---+---+        +---------^----------+  |
                  |      |   |   |                      |             |
                  |  +---v-+ | +-v-------+              |             |
                  |  | Drv | | | Monitor |              |             |
                  |  +--+--+ | +----+----+              |             |
                  |     |    v      |                   |             |
                  |     |  Scorebd  |                   |             |
                  |     +----+------+                   |             |
                  |          |                          |             |
                  |  +-------v--------------------------+----------+  |
                  |  |                 uart_if                     |  |
                  |  +---------------------+-----------------------+  |
                  |                        |                          |
                  |               +--------v--------+                 |
                  |               |    uart_stub    |                 |
                  |               +-----------------+                 |
                  +---------------------------------------------------+
```

---

## 📂 Directory Structure

| Path | Description |
| :--- | :--- |
| **[`index.html`](index.html)** | Interactive web simulator & visualizer landing page (also served at `/dashboard`) |
| **`rtl/`** | RTL Design & Behavioral Models |
| └── **[`uart_tx.sv`](rtl/uart_tx.sv)** | Configurable UART transmitter FSM (START→DATA→PARITY→STOP) |
| └── **[`uart_rx.sv`](rtl/uart_rx.sv)** | Configurable UART receiver with synchronizer + mid-bit sampling |
| └── **[`uart_top.sv`](rtl/uart_top.sv)** | Top DUT binding TX+RX (used by `uart_tb_top` loopback) |
| └── **[`uart_stub.sv`](rtl/uart_stub.sv)** | Behavioral UART stub with controllable bit delays and error injection |
| **`tb/`** | Layered SystemVerilog Testbench Suite |
| ├── **[`uart_if.sv`](tb/uart_if.sv)** | Signal interface with modports (`DUT`, `DRIVER`, `MONITOR`) |
| ├── **[`uart_pkg.sv`](tb/uart_pkg.sv)** | Package defining `uart_txn` class and configuration enums |
| ├── **[`uart_driver.sv`](tb/uart_driver.sv)** | Driver translating mailbox transactions to serial pin transitions |
| ├── **[`uart_monitor.sv`](tb/uart_monitor.sv)** | Monitor sampling receiver outputs on `rx_valid` assertion |
| ├── **[`uart_scoreboard.sv`](tb/uart_scoreboard.sv)** | Scoreboard comparing expected vs. received payload data |
| ├── **[`uart_assertions.sv`](tb/uart_assertions.sv)** | Concurrent SystemVerilog Assertions (SVA) verifying protocol rules |
| ├── **[`uart_coverage.sv`](tb/uart_coverage.sv)** | Functional coverage covergroups sampling data bins and error modes |
| ├── **[`uart_test.sv`](tb/uart_test.sv)** | Test sequences for directed corner cases, random frames, and error tests |
| └── **[`uart_tb_top.sv`](tb/uart_tb_top.sv)** | Top-level module connecting clock, DUT, interface, & assertions |
| **`scripts/`** | Automation & Simulation Scripts |
| ├── **[`simulate_demo.py`](scripts/simulate_demo.py)** | Standalone Python simulation engine & waveform visualizer |
| ├── **[`run_regression.py`](scripts/run_regression.py)** | Multi-seed regression runner logging outputs into `reports/` |
| ├── **[`parse_results.py`](scripts/parse_results.py)** | Log parser extracting match counts, SVA status, & coverage % |
| ├── **[`run_sim.bat`](scripts/run_sim.bat)** | Windows compilation & execution script (ModelSim/QuestaSim/Icarus) |
| └── **[`run_sim.sh`](scripts/run_sim.sh)** | Linux bash simulation runner script |
| **`docs/`** | Documentation |
| └── **[`synopsis.md`](docs/synopsis.md)** | Technical synopsis and architectural specifications |
| └── **[`final_verification_report.md`](docs/final_verification_report.md)** | Final T01–T12 results, SVA/coverage mapping, demo script |
| └── **[`viva_prep.md`](docs/viva_prep.md)** | 60-sec pitch, Q&A, live-demo checklist |
| **`reports/`** | Output directory storing simulation and regression log files |

---

## ⚡ Quick Start Guide

### 1. Interactive Web Visualizer Dashboard
Open [`index.html`](index.html) in any web browser to interactively generate frames, visualize serial waveforms (Start, Data, Parity, Stop), inject errors, and track SVA assertion status in real time.

### 2. Standalone Python Simulation Demo
Execute the Python verification simulator (no external EDA tool suite required):
```bash
python scripts/simulate_demo.py
```
**Sample Output:**
```text
==================================================================
       UART VERIFICATION SUITE -- DEMO SIMULATOR RUNNER           
==================================================================

----------------------------------------------------------------------
[SIM TIME 909600ns] Initiating TX Frame: 0xA5 (0b10100101) | Parity=EVEN | StopBits=1
  [WAVEFORM TX/RX Line] : 1 0 1 0 1 0 0 1 0 1 0 1
  [SVA EVALUATION]      :
    [PASS] assert property (p_stop_bit_valid): Stop bit sampled high
    [PASS] assert property (p_parity_err_flag_asserted): Parity verified clean
  [SCOREBOARD]          : [PASS] Sent 0xA5 == Received 0xA5
...
==================================================================
                     SIMULATION SUMMARY                          
==================================================================
  Total Transmissions : 5
  Matches             : 3
  Mismatches          : 0
  Parity Errors       : 1
  Frame Errors        : 1
  Functional Coverage : 27.8%
==================================================================
```

### 3. Automated Regression & Log Parsing
Run multi-seed simulation runs and analyze aggregated log metrics:
```bash
# Execute regression runs
python scripts/run_regression.py --runs 5

# Parse generated logs in reports/
python scripts/parse_results.py
```

### 4. SystemVerilog Simulation via EDA Simulators
Compile and execute using your EDA simulator of choice:

* **ModelSim / QuestaSim (Windows)**:
  ```cmd
  scripts\run_sim.bat modelsim
  ```
* **Icarus Verilog Fallback**:
  ```cmd
  scripts\run_sim.bat icarus
  ```
* **Linux Environment**:
  ```bash
  chmod +x scripts/run_sim.sh
  ./scripts/run_sim.sh modelsim
  ```

---

## 🔍 SystemVerilog Assertions (SVA) Catalog

> DUT `uart_top` uses **active-high `reset`**; `uart_stub` uses `rst_n`. Assertions below use `reset` for the real DUT path.

| Assertion Name | Description | Expression |
| :--- | :--- | :--- |
| `p_reset_clears_errors` | Active-high reset must clear error flags, `tx_busy`, `rx_done` | `reset \|=> (parity_err==0 && frame_err==0 && tx_busy==0 && rx_done==0)` |
| `p_tx_start_sets_busy` | `tx_start` pulse must set `tx_busy` next cycle | `(tx_start && !reset) \|=> tx_busy` |
| `p_stop_bit_valid` | Valid stop bit (`1`) sampled on `rx_done` unless framing error | `(rx_done && !frame_err) \|-> (rx==1)` |
| `p_rx_done_pulse` | `rx_done` is exactly 1-cycle pulse | `rx_done \|=> !rx_done` |
| `p_tx_idle_high` | TX idle HIGH when not busy (frame progression IDLE) | `(!tx_busy && !reset && !tx_start) \|-> (tx==1)` |
| `p_start_bit_valid` | Start bit driven LOW after `tx_start` | `(tx_start && !reset) \|-> ##[1:50] (tx==0)` |
| `p_parity_err_flag_asserted` | `parity_err` only when parity enabled | `(rx_done && parity_err) \|-> (parity_mode!=2'b00)` |
| `p_frame_err_flag_asserted` | `frame_err` means stop bit corrupted (`0`) | `(rx_done && frame_err) \|-> (rx==1'b0)` |

---

## 📊 Functional Coverage Specification

The testbench measures functional coverage via SystemVerilog covergroups (`cg_uart` sampled on `rx_done`, plus `cg_reset` sampled on `clk`):
1. **Data Payload Corner Cases**: `8'h00`, `8'hFF`, `8'hA5`, `8'h5A`, plus `others`.
2. **Parity Modes**: `00 None`, `01 Even`, `10 Odd` (`parity_cp`).
3. **Stop Bit Modes**: 1 vs 2 (`stop_cp`).
4. **Error States**: `no_error / frame / parity / double` (`err_cp`).
5. **Crosses**: `data x err`, `parity x err`, `stop x err`; `reset x tx_busy` for T01 IDLE vs mid-frame reset.

> Note: `uart_tb_top` fixes DUT to EVEN+1-stop for fast sim (10 Mbps, `CLKS_PER_BIT=10`). Full None/Even/Odd x 1/2-stop sweep is exercised in `simulate_demo.py --seed` and the dashboard. See `docs/final_verification_report.md` for T01–T12 mapping.

---

## 🧪 Testplan Mapping (T01–T12)

| ID | Case | Where |
| :--- | :--- | :--- |
| T01 | Reset | `uart_tb_top` reset seq + `p_reset_clears_errors` + `cg_reset` |
| T02/T03 | Basic TX/RX | Phase 1 directed in `uart_test.sv` |
| T04 | Boundary `00/FF/A5/5A` | Phase 1 + dashboard presets |
| T05 | Random | Phase 2 `randomize()` + `python scripts/simulate_demo.py --seed 42` |
| T06/T07 | Parity / Stop modes | Fixed EVEN+1-stop in SV; full sweep in Python/dashboard |
| T08 | Back-to-back | Phase 3 burst `0x41,0x42,0x43` + dashboard Burst x3 |
| T09/T10 | Parity / Framing err | Phase 4 `0x3C/0xC3` + dashboard fault toggles (full effect in `uart_stub`) |
| T11 | Data corruption | Scoreboard mismatch path |
| T12 | Timing variation | SV fast-sim note + dashboard waveform windowing |

Run the no-EDA proof in one command:

```bash
python scripts/simulate_demo.py --seed 42 --json reports/demo_summary.json
python scripts/parse_results.py
```

---

## 📜 License
Distributed under the MIT License. See [LICENSE](LICENSE).
