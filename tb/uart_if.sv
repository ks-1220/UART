// ============================================================================
// File: uart_if.sv
// Description: UART Verification Interface defining signal contracts and modports.
// ============================================================================

interface uart_if(input logic clk, input logic rst_n);
  // Transmit side signals
  logic tx;
  logic [7:0] tx_data;
  logic tx_start;
  logic tx_busy;

  // Receive side signals
  logic rx;
  logic [7:0] rx_data;
  logic rx_valid;

  // Error flags
  logic parity_err;
  logic frame_err;

  // Configuration controls
  logic [1:0] parity_mode;   // 2'b00: None, 2'b01: Even, 2'b10: Odd
  logic stop_bits_sel;       // 1'b0: 1 stop bit, 1'b1: 2 stop bits

  // Testbench Error Injection Controls (for stub testing & assertion validation)
  logic inject_parity_err;
  logic inject_frame_err;

  // Clocking block for driver
  clocking drv_cb @(posedge clk);
    default input #1step output #1ns;
    output tx_start, tx_data, parity_mode, stop_bits_sel, inject_parity_err, inject_frame_err;
    input  tx_busy, tx, rx, rx_data, rx_valid, parity_err, frame_err;
  endclocking

  // Clocking block for monitor
  clocking mon_cb @(posedge clk);
    default input #1step output #1ns;
    input tx_start, tx_data, tx_busy, tx, rx, rx_data, rx_valid,
          parity_err, frame_err, parity_mode, stop_bits_sel;
  endclocking

  // Modports
  modport DUT (
    input clk, rst_n, tx_start, tx_data, parity_mode, stop_bits_sel, inject_parity_err, inject_frame_err, rx,
    output tx, rx_data, tx_busy, rx_valid, parity_err, frame_err
  );

  modport DRIVER (
    clocking drv_cb,
    input clk, rst_n
  );

  modport MONITOR (
    clocking mon_cb,
    input clk, rst_n
  );
endinterface
