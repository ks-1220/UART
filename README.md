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
| **[`index.html`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/index.html)** | Interactive web simulator & visualizer landing page |
| **[`dashboard.html`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/dashboard.html)** | Standalone visualizer dashboard copy |
| **`rtl/`** | RTL Design & Behavioral Models |
| └── **[`uart_stub.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/rtl/uart_stub.sv)** | Behavioral UART stub with controllable bit delays and error injection |
| **`tb/`** | Layered SystemVerilog Testbench Suite |
| ├── **[`uart_if.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_if.sv)** | Signal interface with modports (`DUT`, `DRIVER`, `MONITOR`) |
| ├── **[`uart_pkg.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_pkg.sv)** | Package defining `uart_txn` class and configuration enums |
| ├── **[`uart_driver.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_driver.sv)** | Driver translating mailbox transactions to serial pin transitions |
| ├── **[`uart_monitor.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_monitor.sv)** | Monitor sampling receiver outputs on `rx_valid` assertion |
| ├── **[`uart_scoreboard.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_scoreboard.sv)** | Scoreboard comparing expected vs. received payload data |
| ├── **[`uart_assertions.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_assertions.sv)** | Concurrent SystemVerilog Assertions (SVA) verifying protocol rules |
| ├── **[`uart_coverage.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_coverage.sv)** | Functional coverage covergroups sampling data bins and error modes |
| ├── **[`uart_test.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_test.sv)** | Test sequences for directed corner cases, random frames, and error tests |
| └── **[`uart_tb_top.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_tb_top.sv)** | Top-level module connecting clock, DUT, interface, & assertions |
| **`scripts/`** | Automation & Simulation Scripts |
| ├── **[`simulate_demo.py`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/scripts/simulate_demo.py)** | Standalone Python simulation engine & waveform visualizer |
| ├── **[`run_regression.py`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/scripts/run_regression.py)** | Multi-seed regression runner logging outputs into `reports/` |
| ├── **[`parse_results.py`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/scripts/parse_results.py)** | Log parser extracting match counts, SVA status, & coverage % |
| ├── **[`run_sim.bat`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/scripts/run_sim.bat)** | Windows compilation & execution script (ModelSim/QuestaSim/Icarus) |
| └── **[`run_sim.sh`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/scripts/run_sim.sh)** | Linux bash simulation runner script |
| **`docs/`** | Documentation |
| └── **[`synopsis.md`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/docs/synopsis.md)** | Technical synopsis and architectural specifications |
| **`reports/`** | Output directory storing simulation and regression log files |

---

## ⚡ Quick Start Guide

### 1. Interactive Web Visualizer Dashboard
Open [`index.html`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/index.html) in any web browser to interactively generate frames, visualize serial waveforms (Start, Data, Parity, Stop), inject errors, and track SVA assertion status in real time.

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

| Assertion Name | Description | Expression |
| :--- | :--- | :--- |
| `p_stop_bit_valid` | Valid stop bit (`1'b1`) must be sampled on `rx_valid` assertion unless framing error | `(rx_valid && !frame_err) \|-> (rx == 1'b1)` |
| `p_reset_clears_errors` | Active-low reset (`!rst_n`) must clear error flags (`parity_err`, `frame_err`) and `tx_busy` | `!rst_n \|=> (parity_err == 0 && frame_err == 0 && tx_busy == 0)` |
| `p_tx_start_sets_busy` | `tx_start` pulse must set `tx_busy` on next clock cycle | `(tx_start && rst_n) \|=> tx_busy` |
| `p_parity_err_flag_asserted` | `parity_err` flag triggers only when parity checking mode is active | `(rx_valid && parity_err) \|-> (parity_mode != 2'b00)` |
| `p_frame_err_flag_asserted` | `frame_err` flag triggers when stop bit is corrupted (`0`) | `(rx_valid && frame_err) \|-> (rx == 1'b0)` |

---

## 📊 Functional Coverage Specification

The testbench measures functional coverage via SystemVerilog covergroups (`cg_uart`) sampling across:
1. **Data Payload Corner Cases**: `8'h00` (All 0s), `8'hFF` (All 1s), `8'hA5` (Alternating 10101010), `8'h5A` (Alternating 01010101).
2. **Parity Modes**: `PARITY_NONE`, `PARITY_EVEN`, `PARITY_ODD`.
3. **Stop Bit Modes**: 1 Stop Bit, 2 Stop Bits.
4. **Error Cross Coverage**: Parity error injection x Parity Mode, Framing error injection x Stop Bit Selection.

---

## 📜 License
Distributed under the MIT License.
