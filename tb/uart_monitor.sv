// ============================================================================
// File: uart_monitor.sv
// Description: Monitor component for UART verification environment.
//              Samples interface signals on rx_valid and sends to Scoreboard.
// ============================================================================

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
      if (vif.mon_cb.rx_valid) begin
        tr = new();
        tr.data              = vif.mon_cb.rx_data;
        tr.parity_mode       = vif.mon_cb.parity_mode;
        tr.stop_bits_sel     = vif.mon_cb.stop_bits_sel;
        tr.inject_parity_err = vif.mon_cb.parity_err;
        tr.inject_frame_err  = vif.mon_cb.frame_err;

        num_monitored++;
        tr.display("MONITOR");
        mon2scb.put(tr);
      end
    end
  endtask
endclass
