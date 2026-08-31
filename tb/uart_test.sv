// ============================================================================
// File: uart_test.sv
// Description: Test generator & verification environment orchestrator.
//              Generates normal transactions, corner cases, and error injection scenarios.
// ============================================================================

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

  task run_test(int num_txns = 25);
    uart_txn tr;

    fork
      drv.run();
      mon.run();
      scb.run();
    join_none

    $display("[%0t] [TEST] Starting Test Sequence (%0d transactions)...", $time, num_txns);

    // 1. Corner cases test sequence
    $display("[%0t] [TEST] Phase 1: Driving Corner Case Data Patterns...", $time);
    send_fixed_txn(8'h00, PARITY_NONE, STOP_1BIT, 0, 0);
    send_fixed_txn(8'hFF, PARITY_EVEN, STOP_1BIT, 0, 0);
    send_fixed_txn(8'hA5, PARITY_ODD,  STOP_2BITS, 0, 0);
    send_fixed_txn(8'h5A, PARITY_EVEN, STOP_2BITS, 0, 0);

    // 2. Randomized test sequence
    $display("[%0t] [TEST] Phase 2: Driving Randomized Transactions...", $time);
    repeat (num_txns) begin
      tr = new();
      if (!tr.randomize()) begin
        $error("[%0t] [TEST] Randomization failed!", $time);
      end
      scb.add_expected(tr);
      gen2drv.put(tr);
    end

    // 3. Error Injection test sequence
    $display("[%0t] [TEST] Phase 3: Driving Error Injection Transactions...", $time);
    send_fixed_txn(8'h3C, PARITY_EVEN, STOP_1BIT, 1, 0); // Inject Parity Error
    send_fixed_txn(8'hC3, PARITY_ODD,  STOP_1BIT, 0, 1); // Inject Frame Error

    // Wait until driver and monitor drain all items
    #2000;

    $display("[%0t] [TEST] Test Sequence Finished.", $time);
    scb.report();
  endtask

  task send_fixed_txn(bit [7:0] data, bit [1:0] p_mode, bit s_bits, bit inj_p_err, bit inj_f_err);
    uart_txn tr = new(data, p_mode, s_bits);
    tr.inject_parity_err = inj_p_err;
    tr.inject_frame_err  = inj_f_err;
    scb.add_expected(tr);
    gen2drv.put(tr);
  endtask
endclass
