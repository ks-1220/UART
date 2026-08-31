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

    // 1. Corner cases test sequence
    $display("[%0t] [TEST] Phase 1: Driving Directed Corner Case Data Patterns (0x00, 0xFF, 0xA5, 0x5A)...", $time);
    send_fixed_txn(8'h00, 0, 0);
    send_fixed_txn(8'hFF, 0, 0);
    send_fixed_txn(8'hA5, 0, 0);
    send_fixed_txn(8'h5A, 0, 0);

    // 2. Constrained-Random test sequence
    $display("[%0t] [TEST] Phase 2: Driving Constrained-Random Transactions...", $time);
    repeat (num_txns) begin
      tr = new();
      if (!tr.randomize()) begin
        $error("[%0t] [TEST] Randomization failed!", $time);
      end
      scb.add_expected(tr);
      gen2drv.put(tr);
    end

    // 3. Error Injection test sequence
    $display("[%0t] [TEST] Phase 3: Injecting Protocol Faults (Parity Fault & Framing Fault)...", $time);
    send_fixed_txn(8'h3C, 1, 0); // Inject Parity Error
    send_fixed_txn(8'hC3, 0, 1); // Inject Framing Error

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
