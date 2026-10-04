`timescale 1ns/1ps

// ============================================================
// File: uart_tb_top.sv
// Description: Top-level SystemVerilog Testbench module.
//              Generates clock & reset, instantiates interface, uart_top DUT,
//              assertions, coverage, and executes testbench environment.
// ============================================================

import uart_pkg::*;

module uart_tb_top;

  // Clock & Reset signals
  logic clk;
  logic reset;

  // 100 MHz Clock Generation (10 ns period)
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // Reset Generation (Active High reset as required by DUT)
  initial begin
    reset = 1;
    #50;
    reset = 0;
  end

  // Interface instantiation
  uart_if vif(clk, reset);

  // DUT instantiation (uart_top)
  uart_top #(
    .CLK_FREQ      (100_000_000),
    .BAUD_RATE     (10_000_000), // Fast Baud Rate for fast simulation execution
    .PARITY_ENABLE (1'b1),
    .PARITY_ODD    (1'b0),
    .STOP_BITS     (1)
  ) dut (
    .clk           (vif.clk),
    .reset         (vif.reset),

    // Transmitter
    .tx_start      (vif.tx_start),
    .tx_data       (vif.tx_data),
    .tx            (vif.tx),
    .tx_busy       (vif.tx_busy),

    // Receiver (Loopback tx output to rx input)
    .rx            (vif.tx),
    .rx_data       (vif.rx_data),
    .rx_done       (vif.rx_done),
    .framing_error (vif.framing_error),
    .parity_error  (vif.parity_error)
  );

  // Assertions Binding
  uart_assertions assertions_inst (
    .clk           (vif.clk),
    .reset         (vif.reset),
    .tx            (vif.tx),
    .rx            (vif.tx),
    .tx_data       (vif.tx_data),
    .rx_data       (vif.rx_data),
    .tx_start      (vif.tx_start),
    .tx_busy       (vif.tx_busy),
    .rx_done       (vif.rx_done),
    .parity_error  (vif.parity_error),
    .framing_error (vif.framing_error),
    .parity_mode   (2'b01) // DUT configured PARITY_ENABLE=1, EVEN
  );

  // Functional Coverage Binding
  uart_coverage coverage_inst (
    .clk           (vif.clk),
    .reset         (vif.reset),
    .rx_done       (vif.rx_done),
    .rx_data       (vif.rx_data),
    .parity_error  (vif.parity_error),
    .framing_error (vif.framing_error),
    .tx_busy       (vif.tx_busy),
    .parity_mode   (2'b01), // matches DUT even-parity config
    .stop_bits_sel (1'b0)   // matches DUT STOP_BITS=1
  );

  // Testbench Execution
  initial begin
    uart_env env;

    // VCD Waveform Dump
    $dumpfile("uart_tb_top.vcd");
    $dumpvars(0, uart_tb_top);

    // Wait for reset release
    @(negedge reset);
    #20;

    env = new(vif);
    env.run_test(15);

    #100;
    $display("[%0t] [TB_TOP] Final Functional Coverage: %0.2f%%", $time, coverage_inst.get_coverage_pct());
    $display("[%0t] [TB_TOP] Simulation complete. Exiting.", $time);
    $finish;
  end

endmodule
