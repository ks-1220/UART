// ============================================================================
// File: uart_scoreboard.sv
// Description: Scoreboard component for UART verification environment.
//              Compares sent vs received transactions and tracks PASS/FAIL statistics.
// ============================================================================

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
        
        if (rcv_tr.inject_parity_err) begin
          $display("[%0t] [SCOREBOARD] [INFO] Detected Injected Parity Error as expected.", $time);
          parity_err_count++;
        end else if (rcv_tr.inject_frame_err) begin
          $display("[%0t] [SCOREBOARD] [INFO] Detected Injected Frame Error as expected.", $time);
          frame_err_count++;
        end else if (rcv_tr.data == exp_tr.data) begin
          $display("[%0t] [SCOREBOARD] [PASS] Expected 0x%0h == Received 0x%0h", $time, exp_tr.data, rcv_tr.data);
          match_count++;
        end else begin
          $error("[%0t] [SCOREBOARD] [FAIL] Expected 0x%0h != Received 0x%0h", $time, exp_tr.data, rcv_tr.data);
          mismatch_count++;
        end
      end else begin
        $warning("[%0t] [SCOREBOARD] Unexpected transaction received with data 0x%0h", $time, rcv_tr.data);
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
