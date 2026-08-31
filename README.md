# 📡 UART Verification Suite & Interactive Simulator

[![Vercel Deployment](https://img.shields.io/badge/Vercel-Deployed-success?style=flat&logo=vercel)](https://vercel.com)
[![Language](https://img.shields.io/badge/SystemVerilog-IEEE%201800-blue)](https://en.wikipedia.org/wiki/SystemVerilog)
[![Python](https://img.shields.io/badge/Python-3.8%2B-brightgreen)](https://www.python.org/)

A production-grade, modular **SystemVerilog Verification Suite** and **Interactive Web Visualizer Dashboard** for a Universal Asynchronous Receiver-Transmitter (UART) protocol IP. This repository provides a complete layered testbench architecture, SystemVerilog Assertions (SVA), Functional Coverage metrics, multi-seed Python regression automation, and a zero-dependency web dashboard deployable to **Vercel**.

---

## 🚀 Live Demo & Web Dashboard

Access the interactive visualizer directly in your browser:
* **Default Entry Point**: [`index.html`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/index.html) / [`dashboard.html`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/dashboard.html)
* **Vercel Web App**: Deployable directly on Vercel static hosting.

### 🛠️ Vercel Deployment & 404 NOT_FOUND Resolution

If you encountered a `404: NOT_FOUND` error upon deploying this repository to Vercel:

```text
404: NOT_FOUND
Code: NOT_FOUND
ID: bom1::c5dvf-1788158663774-63034913a60c
```

#### **Root Cause**
Vercel static deployments search by default for an `index.html` file at the root directory to serve the `/` route. Previously, the repository contained `dashboard.html` without an `index.html` landing page, leading Vercel to return a `404: NOT_FOUND` status when attempting to serve the root URL.

#### **Fix Implemented**
1. **[`index.html`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/index.html)**: Added at root to serve the live interactive UART verification dashboard as the primary landing page.
2. **[`vercel.json`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/vercel.json)**: Created with explicit routing rewrites and clean URLs:
   ```json
   {
     "version": 2,
     "cleanUrls": true,
     "rewrites": [
       { "source": "/", "destination": "/index.html" },
       { "source": "/dashboard", "destination": "/index.html" },
       { "source": "/dashboard.html", "destination": "/index.html" }
     ]
   }
   ```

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
| **[`index.html`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/index.html)** | Primary entry point for Vercel deployment & web visualizer |
| **[`dashboard.html`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/dashboard.html)** | Interactive standalone dashboard visualizer |
| **[`vercel.json`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/vercel.json)** | Vercel route rewrite & deployment configuration |
| **`rtl/`** | RTL modules |
| ├── **[`uart_stub.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/rtl/uart_stub.sv)** | Behavioral UART transmitter/receiver stub with error injection |
| **`tb/`** | Layered SystemVerilog Testbench Suite |
| ├── **[`uart_if.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_if.sv)** | Interface definition with modports (`DUT`, `DRIVER`, `MONITOR`) |
| ├── **[`uart_pkg.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_pkg.sv)** | Package defining `uart_txn` transaction class & configuration enums |
| ├── **[`uart_driver.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_driver.sv)** | Driver driving UART transmit lines via transaction mailboxes |
| ├── **[`uart_monitor.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_monitor.sv)** | Monitor sampling serial frames and forwarding to Scoreboard |
| ├── **[`uart_scoreboard.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_scoreboard.sv)** | Scoreboard tracking matches, mismatches, and data payload integrity |
| ├── **[`uart_assertions.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_assertions.sv)** | Concurrent SystemVerilog Assertions (SVA) verifying protocol rules |
| ├── **[`uart_coverage.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_coverage.sv)** | Functional coverage covergroups sampling data bins and error modes |
| ├── **[`uart_test.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_test.sv)** | Test sequence generator for normal, parity error, & frame error tests |
| └── **[`uart_tb_top.sv`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/tb/uart_tb_top.sv)** | Top-level module interconnecting clock, DUT, interface, & testbench |
| **`scripts/`** | Automation & Simulation Scripts |
| ├── **[`simulate_demo.py`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/scripts/simulate_demo.py)** | Standalone Python simulation runner & waveform logger |
| ├── **[`run_regression.py`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/scripts/run_regression.py)** | Multi-seed regression runner capturing simulation logs |
| ├── **[`parse_results.py`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/scripts/parse_results.py)** | Log parser producing markdown summary tables and coverage stats |
| ├── **[`run_sim.bat`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/scripts/run_sim.bat)** | Windows batch runner for ModelSim/QuestaSim/Icarus Verilog |
| └── **[`run_sim.sh`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/scripts/run_sim.sh)** | Linux bash runner for EDA tools |
| **`docs/`** | Documentation |
| └── **[`synopsis.md`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/docs/synopsis.md)** | Technical synopsis and architectural specifications |
| **`reports/`** | Simulation and regression log output directory |

---

## ⚡ Quick Start Guide

### 1. View Interactive Dashboard Locally
Simply open [`index.html`](file:///c:/Users/Kritika%20Singh/OneDrive/Documents/GitHub/UART/index.html) in any modern web browser to test frame generation, waveform visualizer, parity error injection, framing error injection, and real-time SVA tracking.

### 2. Standalone Python Simulation Demo (No EDA tools required)
Run the Python simulation engine:
```bash
python scripts/simulate_demo.py
```
**Sample Output:**
```text
==================================================================
       UART VERIFICATION SUITE -- DEMO SIMULATOR RUNNER           
==================================================================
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

### 3. Run Automated Regression & Log Parsing
Execute regression suite across multiple seeds and parse log files:
```bash
python scripts/run_regression.py --runs 3
python scripts/parse_results.py
```

### 4. Run SystemVerilog Simulation (ModelSim / QuestaSim / Icarus Verilog)
* **ModelSim / QuestaSim (Windows)**:
  ```cmd
  scripts\run_sim.bat modelsim
  ```
* **Icarus Verilog Fallback**:
  ```cmd
  scripts\run_sim.bat icarus
  ```

---

## 🔍 SystemVerilog Assertions (SVA) Catalog

| Assertion Name | Description | Expression |
| :--- | :--- | :--- |
| `p_stop_bit_valid` | Valid stop bit (`1'b1`) must be sampled on `rx_valid` assertion unless framing error | `(rx_valid && !frame_err) \|-> (rx == 1'b1)` |
| `p_reset_clears_errors` | Active-low reset (`!rst_n`) must clear all error flags and `tx_busy` | `!rst_n \|=> (parity_err == 0 && frame_err == 0 && tx_busy == 0)` |
| `p_tx_start_sets_busy` | `tx_start` pulse must set `tx_busy` on next clock cycle | `(tx_start && rst_n) \|=> tx_busy` |
| `p_parity_err_flag_asserted` | `parity_err` flag triggers only when parity mode is active | `(rx_valid && parity_err) \|-> (parity_mode != 2'b00)` |
| `p_frame_err_flag_asserted` | `frame_err` flag triggers when stop bit is corrupted (`0`) | `(rx_valid && frame_err) \|-> (rx == 1'b0)` |

---

## 🌐 Deploying to Vercel

1. Push code to your GitHub repository:
   ```bash
   git add .
   git commit -m "Add index.html, vercel.json, and comprehensive README"
   git push origin main
   ```
2. Connect your repository in [Vercel Dashboard](https://vercel.com).
3. Keep default build settings (**Framework Preset: Other**, Output Directory: `.`).
4. Click **Deploy**. Vercel will serve `index.html` seamlessly without any 404 errors!

---

## 📜 License
Distributed under the MIT License. See `LICENSE` for details.
