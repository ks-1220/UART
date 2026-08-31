# UART Verification Suite Synopsis & User Guide

## 1. Environment Architecture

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

## 2. Directory Structure

- `rtl/uart_stub.sv`: Non-synthesizable behavioral UART transmitter and receiver stub with controllable bit delays and error injection knobs.
- `tb/uart_if.sv`: Central signal contract & modports (`DUT`, `DRIVER`, `MONITOR`).
- `tb/uart_pkg.sv`: Package defining transaction class `uart_txn` and configuration enums (`PARITY_NONE`, `PARITY_EVEN`, `PARITY_ODD`, `STOP_1BIT`, `STOP_2BITS`).
- `tb/uart_driver.sv`: Receives transactions via mailbox and drives UART configuration & start signals.
- `tb/uart_monitor.sv`: Samples receiver outputs on `rx_valid` assertion and forwards transactions to Scoreboard.
- `tb/uart_scoreboard.sv`: Compares expected vs received data payload and tracks pass/fail metrics.
- `tb/uart_assertions.sv`: Concurrent SystemVerilog Assertions (SVA) verifying protocol rules, reset clearing, and error detection.
- `tb/uart_coverage.sv`: Covergroup sampling `rx_data` corner cases (`8'h00`, `8'hFF`, `8'hA5`, `8'h5A`), parity configurations, stop bits, and error states.
- `tb/uart_test.sv`: Coordinates corner cases, random transactions, and error injection test sequences.
- `tb/uart_tb_top.sv`: Top-level testbench connecting clock, reset, DUT, interface, assertions, and coverage modules.
- `scripts/run_sim.bat` / `run_sim.sh`: Simulation compilation and execution scripts.
- `scripts/run_regression.py`: Python automation suite for multi-seed regression.
- `scripts/parse_results.py`: Log parser extracting pass/fail status, SVA errors, and coverage statistics.

---

## 3. SystemVerilog Assertions (SVA) Catalog

| Assertion Name | Description | Expression |
| :--- | :--- | :--- |
| `p_stop_bit_valid` | Valid stop bit (1) must be sampled when `rx_valid` is high unless `frame_err` | `(rx_valid && !frame_err) \|-> (rx == 1'b1)` |
| `p_reset_clears_errors` | Active low reset (`!rst_n`) must clear error flags and `tx_busy` | `!rst_n \|=> (parity_err == 0 && frame_err == 0 && tx_busy == 0)` |
| `p_tx_start_sets_busy` | `tx_start` pulse must set `tx_busy` on next cycle | `(tx_start && rst_n) \|=> tx_busy` |
| `p_parity_err_flag_asserted` | `parity_err` must only trigger when parity checking is active | `(rx_valid && parity_err) \|-> (parity_mode != 2'b00)` |
| `p_frame_err_flag_asserted` | `frame_err` flag triggers when stop bit line is corrupted | `(rx_valid && frame_err) \|-> (rx == 1'b0)` |

---

## 4. How to Run Simulation & Regression

### Running Simulation (ModelSim / QuestaSim)
```cmd
cd uart_verification
scripts\run_sim.bat modelsim
```

### Running Simulation (Icarus Verilog Fallback)
```cmd
cd uart_verification
scripts\run_sim.bat icarus
```

### Running Regression Suite & Log Parsing
```cmd
python scripts/run_regression.py --sim modelsim --runs 5
```
Or to parse existing simulation logs in `reports/`:
```cmd
python scripts/parse_results.py
```
