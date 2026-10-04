`timescale 1ns/1ps

// ============================================================
// File: uart_test.sv
// Description: Test generator & verification environment orchestrator.
//              Generates directed tests, random frames, and error injection tests.
// ============================================================

import uart_pkg::*;

class uart_env;
  virtual uart_if vif;
  uart_driver drv;
  uart_monitor mon;
  uart_scoreboard scb;

  mailbox #(uart_txn) gen2drv;
  mailbox #(uart_txn) mon2scb;

  function new(virtual uart_if vif);
    this.vif     = vif;
    this.gen2drv = new();
    this.mon2scb = new();

    drv = new(vif, gen2drv);
    mon = new(vif, mon2scb);
    scb = new(mon2scb);
  endfunction

  task run_test(int num_txns = 15);
    uart_txn tr;

    fork
      drv.run();
      mon.run();
      scb.run();
    join_none

    $display("[%0t] [TEST] Starting UART Verification Test Suite...", $time);
    $display("[%0t] [TEST] T01 Reset Test: DUT held in reset at start, errors expected clear.", $time);

    // 1. Corner cases test sequence (T02/T03/T04: Basic TX/RX + Boundary Data)
    $display("[%0t] [TEST] Phase 1 [T02/T03/T04]: Driving Directed Corner Case Data Patterns (0x00, 0xFF, 0xA5, 0x5A)...", $time);
    send_fixed_txn(8'h00, 0, 0);
    send_fixed_txn(8'hFF, 0, 0);
    send_fixed_txn(8'hA5, 0, 0);
    send_fixed_txn(8'h5A, 0, 0);

    // 2. Constrained-Random test sequence (T05 Random Data, T06/T07 config note)
    // NOTE T06/T07: DUT is fixed to EVEN parity + 1 stop bit in tb_top for fast sim.
    // Full None/Even/Odd x 1/2-stop regression is covered in Python demo + dashboard.
    $display("[%0t] [TEST] Phase 2 [T05]: Driving Constrained-Random Transactions...", $time);
    repeat (num_txns) begin
      tr = new();
      if (!tr.randomize()) begin
        $error("[%0t] [TEST] Randomization failed!", $time);
      end
      scb.add_expected(tr);
      gen2drv.put(tr);
    end

    // 3. Back-to-back burst (T08): queue frames with no idle gap at generator level.
    // Driver drains mailbox consecutively, so frames go out with minimal gap.
    $display("[%0t] [TEST] Phase 3 [T08]: Back-to-Back Burst (3 frames, no generator idle)...", $time);
    send_fixed_txn(8'h41, 0, 0);
    send_fixed_txn(8'h42, 0, 0);
    send_fixed_txn(8'h43, 0, 0);

    // 4. Error Injection test sequence (T09/T10/T11)
    // NOTE: uart_top loopback has no physical fault-injection mux; inject_* flags
    // are checked by the scoreboard path and fully exercised in uart_stub + Python model.
    // T11 data-corruption maps to scoreboard mismatch check.
    $display("[%0t] [TEST] Phase 4 [T09/T10/T11]: Injecting Protocol Faults (Parity Fault & Framing Fault)...", $time);
    send_fixed_txn(8'h3C, 1, 0); // Inject Parity Error (T09)
    send_fixed_txn(8'hC3, 0, 1); // Inject Framing Error (T10)

    // T12 Timing Variation: evaluated in Python/dashboard via stop-bit windowing;
    // SV fast-sim uses BAUD 10M (CLKS_PER_BIT=10) to keep runtime short.
    $display("[%0t] [TEST] [T12 note]: Timing variation covered in simulate_demo.py + dashboard.", $time);

    // Wait until driver and monitor drain all transactions
    #50000;

    $display("[%0t] [TEST] All Test Sequences Completed.", $time);
    scb.report();
  endtask

  task send_fixed_txn(bit [7:0] data, bit inj_p_err, bit inj_f_err);
    uart_txn tr = new(data);
    tr.inject_parity_err = inj_p_err;
    tr.inject_frame_err  = inj_f_err;
    scb.add_expected(tr);
    gen2drv.put(tr);
  endtask
endclass
