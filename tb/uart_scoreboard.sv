`timescale 1ns/1ps

// ============================================================
// File: uart_scoreboard.sv
// Description: Scoreboard component for UART verification environment.
//              Compares expected vs received payload data and error flags.
// ============================================================

import uart_pkg::*;

class uart_scoreboard;
  mailbox #(uart_txn) mon2scb;
  uart_txn expected_q[$];

  int match_count;
  int mismatch_count;
  int parity_err_count;
  int frame_err_count;

  function new(mailbox #(uart_txn) mon2scb);
    this.mon2scb = mon2scb;
    this.match_count = 0;
    this.mismatch_count = 0;
    this.parity_err_count = 0;
    this.frame_err_count = 0;
  endfunction

  function void add_expected(uart_txn tr);
    expected_q.push_back(tr);
  endfunction

  task run();
    uart_txn rcv_tr;
    uart_txn exp_tr;
    forever begin
      mon2scb.get(rcv_tr);
      if (expected_q.size() > 0) begin
        exp_tr = expected_q.pop_front();

        if (exp_tr.inject_parity_err || rcv_tr.parity_error) begin
          $display("[%0t] [SCOREBOARD] [INFO] Parity Error Detected / Injected as expected.", $time);
          parity_err_count++;
        end else if (exp_tr.inject_frame_err || rcv_tr.framing_error) begin
          $display("[%0t] [SCOREBOARD] [INFO] Framing Error Detected / Injected as expected.", $time);
          frame_err_count++;
        end else if (rcv_tr.rx_data == exp_tr.data) begin
          $display("[%0t] [SCOREBOARD] [PASS] Transmitted 0x%0h == Received 0x%0h", $time, exp_tr.data, rcv_tr.rx_data);
          match_count++;
        end else begin
          $error("[%0t] [SCOREBOARD] [FAIL] Transmitted 0x%0h != Received 0x%0h", $time, exp_tr.data, rcv_tr.rx_data);
          mismatch_count++;
        end
      end else begin
        $warning("[%0t] [SCOREBOARD] Unexpected transaction received with data 0x%0h", $time, rcv_tr.rx_data);
      end
    end
  endtask

  function void report();
    $display("=================================================");
    $display("           SCOREBOARD SUMMARY REPORT             ");
    $display("=================================================");
    $display(" Total Matches           : %0d", match_count);
    $display(" Total Mismatches        : %0d", mismatch_count);
    $display(" Parity Errors Caught    : %0d", parity_err_count);
    $display(" Frame Errors Caught     : %0d", frame_err_count);
    if (mismatch_count == 0)
      $display(" STATUS                  : TEST PASSED");
    else
      $display(" STATUS                  : TEST FAILED");
    $display("=================================================");
  endfunction
endclass
