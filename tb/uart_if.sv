`timescale 1ns/1ps

// ============================================================
// File: uart_if.sv
// Description: UART Verification Interface for uart_top DUT
// ============================================================

interface uart_if(input logic clk, input logic reset);
  // Transmit side
  logic       tx;
  logic [7:0] tx_data;
  logic       tx_start;
  logic       tx_busy;

  // Receive side
  logic       rx;
  logic [7:0] rx_data;
  logic       rx_done;

  // Error status flags
  logic       framing_error;
  logic       parity_error;

  // Fault injection controls
  logic       inject_parity_err;
  logic       inject_frame_err;

  // Clocking block for driver
  clocking drv_cb @(posedge clk);
    default input #1step output #1ns;
    output tx_start, tx_data, rx, inject_parity_err, inject_frame_err;
    input  tx_busy, tx, rx_data, rx_done, framing_error, parity_error;
  endclocking

  // Clocking block for monitor
  clocking mon_cb @(posedge clk);
    default input #1step output #1ns;
    input tx_start, tx_data, tx_busy, tx, rx, rx_data, rx_done, framing_error, parity_error;
  endclocking

  // Modports
  modport DUT (
    input  clk, reset, tx_start, tx_data, rx,
    output tx, tx_busy, rx_data, rx_done, framing_error, parity_error
  );

  modport DRIVER (
    clocking drv_cb,
    input clk, reset
  );

  modport MONITOR (
    clocking mon_cb,
    input clk, reset
  );
endinterface
