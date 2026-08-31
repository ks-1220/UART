`timescale 1ns/1ps

// ============================================================
// File: uart_driver.sv
// Description: Driver component for UART verification environment.
//              Drives tx_start, tx_data, and controls serial rx line.
// ============================================================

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

      // Wait if DUT transmitter is busy
      while (vif.drv_cb.tx_busy) @(vif.drv_cb);

      vif.drv_cb.tx_data           <= tr.data;
      vif.drv_cb.inject_parity_err <= tr.inject_parity_err;
      vif.drv_cb.inject_frame_err  <= tr.inject_frame_err;

      // Pulse tx_start to initiate transmission
      vif.drv_cb.tx_start <= 1'b1;
      @(vif.drv_cb);
      vif.drv_cb.tx_start <= 1'b0;

      // Wait until transmission completes
      while (vif.drv_cb.tx_busy) @(vif.drv_cb);

      num_driven++;
      tr.display("DRIVER");
    end
  endtask
endclass
