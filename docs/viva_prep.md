# Viva / Demo Prep — UART Verification (Kritika + Team)

## 60-second pitch
"8-bit UART, LSB-first, Even parity, 1-stop loopback at 10 Mbps for fast sim. Layered SV TB — driver/monitor/scoreboard via mailboxes — plus 8 SVA and 2 covergroups. Directed + random + back-to-back + fault injection mapped to T01–T12. Same proof runs with no EDA via Python and live in the dashboard."

## Likely questions + crisp answers
1. **Why no clock in UART?** Async; both ends agree baud. `CLKS_PER_BIT=CLK/BAUD`. Receiver resyncs on falling start edge, samples mid-bit. Tolerance ~±2%/end (NXP AN10333).
2. **Even vs odd parity?** `even=^data`, `odd=~^data`. Receiver compares; mismatch → `parity_error`. Only valid when enabled — hence `p_parity_err_flag_asserted`.
3. **Framing error?** `STOP` sampled `0` → `framing_error` + `p_stop_bit_valid` fails. Dashboard proves it.
4. **Driver vs monitor?** Driver is active (drives `tx_start/tx_data` via `drv_cb`, waits `tx_busy`). Monitor is passive (samples on `rx_done`, never drives).
5. **Scoreboard?** `expected_q` from generator vs monitor `rx_data`; counts match/mismatch/parity/frame. `A5 vs A5 → PASS`, `A5 vs 85 → FAIL`.
6. **SVA vs coverage?** SVA checks "it never breaks protocol"; coverage checks "we exercised the space". `cover property` proves reachability.
7. **Why stub + real RTL?** Real `uart_top` proves synthesizable logic; `uart_stub` gives controllable fault injection (`BIT_PERIOD=4`) without a fault mux in RTL. Honest limitation, documented.
8. **Back-to-back?** Generator queues `41/42/43` with no gap; driver drains consecutively. Dashboard Burst x3 shows it.
9. **Reset test?** Start reset clears flags/busy/done (`p_reset_clears_errors`); `cg_reset` crosses reset×busy for mid-frame.
10. **Your (Kritika) contribution?** SVA 4→8, coverage with parity/stop/reset crosses, test automation (`--seed/--json`, `parse_results`), dashboard (T01–T12 tracker, export/share/persistence).

## Live demo checklist
- [ ] `index.html` loads, initial `A5` frame PASSED
- [ ] Toggle parity error → ERROR CAUGHT; framing error → FAILED
- [ ] Burst x3 → testplan ticks T08, coverage rises
- [ ] `python scripts/simulate_demo.py --seed 42` runs, JSON written
- [ ] `docs/final_verification_report.md` open for T01–T12 table
- [ ] Know file:line for TX FSM (`uart_tx.sv:65`), RX sampling (`uart_rx.sv:117`), SVA (`uart_assertions.sv:28`), coverage (`uart_coverage.sv:18`)

## If simulator missing in lab
Fall back to Python + dashboard + `reports/sample_sim.log` + `demo_summary.json`. Say: "SV needs ModelSim/Questa; logic is identical in Python model for proof."
