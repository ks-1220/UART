# UART Verification — Final Verification Report (NXP Group 5)

## 1. DUT Overview
- `rtl/uart_tx.sv`: FSM `IDLE→START→DATA→PARITY→STOP`, idle `tx=1`, `tx_busy` handshake. `parity = ^data` (even) / `~^data` (odd).
- `rtl/uart_rx.sv`: 2-FF synchronizer, mid-start sampling (`HALF_CLKS_PER_BIT`), LSB-first, `parity_error` on mismatch, `framing_error` on `STOP==0`, single-cycle `rx_done`.
- `rtl/uart_top.sv`: Parameterized bind (`CLK_FREQ, BAUD_RATE, PARITY_ENABLE/ODD, STOP_BITS`).
- `rtl/uart_stub.sv`: Behavioral fast model (`BIT_PERIOD=4`) with `inject_parity_err/inject_frame_err` — used for fault-injection proof.
- Sim config: `uart_tb_top.sv` uses 100 MHz / 10 Mbps (`CLKS_PER_BIT=10`) loopback `tx→rx` for speed; spec example 100 MHz/9600 = 10416 retained in RTL default.

## 2. Verification Environment
`uart_test (env) → gen2drv → uart_driver → uart_if → DUT → uart_monitor → mon2scb → uart_scoreboard → PASS/FAIL`, with `uart_assertions + uart_coverage` in parallel. VCD dumped to `uart_tb_top.vcd`.

## 3. SVA (8 properties, `tb/uart_assertions.sv`)
`p_reset_clears_errors, p_tx_start_sets_busy, p_stop_bit_valid, p_rx_done_pulse, p_tx_idle_high, p_start_bit_valid, p_parity_err_flag_asserted, p_frame_err_flag_asserted` + 4 covers. Maps to synopsis §8.5 frame/start/data/stop/error-indication checks.

## 4. Coverage (`tb/uart_coverage.sv`)
`cg_uart @(rx_done)`: `data {00,FF,A5,5A,others} x err {none,frame,parity,double} x parity_mode {none,even,odd} x stop {1,2}` with crosses `data×err, parity×err, stop×err`; plus `cg_reset @(clk)`: `reset×tx_busy` for T01 IDLE vs mid-frame. `get_coverage_pct()` averages both groups.

## 5. Testplan Result (T01–T12)
| ID | Stimulus | Expected | Evidence |
|----|----------|----------|----------|
| T01 | Reset at start | flags/`tx_busy`/`rx_done` clear | `p_reset_clears_errors` + `cg_reset` |
| T02/T03 | Basic TX/RX | frame built + byte reconstructed | Phase 1 directed |
| T04 | `00/FF/A5/5A` | match | Phase 1 + dashboard presets |
| T05 | Random ×15 | match | Phase 2 `randomize()` + `simulate_demo --seed` |
| T06/T07 | Parity/Stop | correct frame per config | EVEN+1-stop in SV; full sweep in Python/dashboard |
| T08 | Back-to-back `41/42/43` | no drop | Phase 3 burst + dashboard Burst x3 |
| T09 | Parity corrupt `3C` | `parity_err` | Phase 4 + stub/Python (loopback has no fault mux) |
| T10 | Stop=0 `C3` | `frame_err` + `p_stop_bit_valid` fail | Phase 4 + stub/Python/dashboard |
| T11 | Data corrupt | scoreboard FAIL | scoreboard mismatch path |
| T12 | Timing variation | evaluated | SV fast-sim note + dashboard windowing |

> Known limitation (documented in `uart_test.sv`): `uart_top` loopback cannot physically corrupt bits; `inject_*` flags are scoreboard-level in SV and fully driven in `uart_stub`/Python/dashboard. This is intentional for final viva honesty.

## 6. Regression Evidence (no EDA needed)
```bash
python scripts/simulate_demo.py --seed 42 --json reports/demo_summary.json
python scripts/parse_results.py
```
- `reports/sample_sim.log`: 19 match, 0 mismatch, 1 parity + 1 frame caught, `TEST PASSED`, 100% (reference).
- `reports/demo_summary.json`: 8-frame T01–T12 run with per-test SVA status (regenerate anytime).
- Dashboard: clean `0xA5 EVEN → p_stop_bit_valid PASSED`; `Inject Framing Error → FAILED / ERROR CAUGHT`, exportable as `uart_dashboard_log.json`, shareable via `?data=A5&parity=EVEN&stop=1`.

## 7. How to Demo (2 min)
1. Open `index.html` → Transmit `A5` EVEN → show PASS + waveform.
2. Check Inject Framing Error → show FAIL + ERROR CAUGHT.
3. Burst x3 (T08) → show back-to-back + testplan ticks + coverage rise → Export JSON.
4. Terminal: `simulate_demo --seed 42` → show T01–T12 summary.

## 8. Files Changed for Final Polish
- `scripts/run_sim.bat/sh`: correct compile order `pkg→if→rtl(tx/rx/top/stub)→tb`, include missing `uart_tx/rx/top`; Icarus caveat note.
- `tb/uart_assertions.sv`: 4→8 properties + `parity_mode` port.
- `tb/uart_coverage.sv`: added `parity_cp/stop_cp`, 3 crosses, `cg_reset`, fixed illegal `bins 5a` → `_5a`.
- `tb/uart_tb_top.sv`: wired new ports (EVEN, 1-stop to match DUT params).
- `tb/uart_test.sv`: explicit T01–T12 phases + back-to-back burst + honest fault-injection note.
- `scripts/simulate_demo.py`: `--seed/--json`, T01–T12 mapping, 8-frame suite.
- `index.html`: 8-SVA list, T01–T12 tracker, Burst/Export/ShareURL/persistence (`localStorage`), Enter-to-send, footer, meta/favicon.
- Repo hygiene: `LICENSE` (MIT), `.gitignore`, removed duplicate `dashboard.html` (served via `/dashboard` rewrite), fixed README `file:///` → relative links.
