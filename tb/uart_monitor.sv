`timescale 1ns/1ps

// ============================================================
// File: uart_monitor.sv
// Description: Passive Monitor component for UART verification environment.
//              Samples interface signals on rx_done assertion.
// ============================================================

import uart_pkg::*;

class uart_monitor;
  virtual uart_if.MONITOR vif;
  mailbox #(uart_txn) mon2scb;
  int num_monitored;

  function new(virtual uart_if.MONITOR vif, mailbox #(uart_txn) mon2scb);
    this.vif = vif;
    this.mon2scb = mon2scb;
    this.num_monitored = 0;
  endfunction

  task run();
    uart_txn tr;
    forever begin
      @(vif.mon_cb);
      if (vif.mon_cb.rx_done || vif.mon_cb.framing_error || vif.mon_cb.parity_error) begin
        tr = new();
        tr.data          = vif.mon_cb.tx_data; // Expected tx data
        tr.rx_data       = vif.mon_cb.rx_data; // Sampled rx data
        tr.framing_error = vif.mon_cb.framing_error;
        tr.parity_error  = vif.mon_cb.parity_error;

        num_monitored++;
        tr.display("MONITOR");
        mon2scb.put(tr);
      end
    end
  endtask
endclass
