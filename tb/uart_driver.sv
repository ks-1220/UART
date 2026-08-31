// ============================================================================
// File: uart_driver.sv
// Description: Driver component for UART verification environment.
//              Fetches transactions from mailbox and drives interface signals.
// ============================================================================

import uart_pkg::*;

class uart_driver;
  virtual uart_if.DRIVER vif;
  mailbox #(uart_txn) gen2drv;
  int num_driven;

  function new(virtual uart_if.DRIVER vif, mailbox #(uart_txn) gen2drv);
    this.vif = vif;
    this.gen2drv = gen2drv;
    this.num_driven = 0;
  endfunction

  task run();
    uart_txn tr;
    forever begin
      gen2drv.get(tr);
      @(vif.drv_cb);
      
      // Wait if DUT is currently busy
      while (vif.drv_cb.tx_busy) @(vif.drv_cb);

      vif.drv_cb.tx_data           <= tr.data;
      vif.drv_cb.parity_mode       <= tr.parity_mode;
      vif.drv_cb.stop_bits_sel     <= tr.stop_bits_sel;
      vif.drv_cb.inject_parity_err <= tr.inject_parity_err;
      vif.drv_cb.inject_frame_err  <= tr.inject_frame_err;
      vif.drv_cb.tx_start          <= 1'b1;

      @(vif.drv_cb);
      vif.drv_cb.tx_start          <= 1'b0;

      // Wait until transmission completes
      while (vif.drv_cb.tx_busy) @(vif.drv_cb);

      num_driven++;
      tr.display("DRIVER");
    end
  endtask
endclass
