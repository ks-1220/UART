// ============================================================================
// File: uart_tb_top.sv
// Description: Top-level SystemVerilog Testbench module.
//              Generates clock & reset, instantiates interface, stub DUT,
//              assertions, coverage, and executes environment test sequence.
// ============================================================================

`timescale 1ns/1ps

import uart_pkg::*;

module uart_tb_top;

  // Clock & Reset signals
  logic clk;
  logic rst_n;

  // Clock generation (50 MHz => 20 ns period)
  initial begin
    clk = 0;
    forever #10 clk = ~clk;
  end

  // Reset generation
  initial begin
    rst_n = 0;
    #50;
    rst_n = 1;
  end

  // Interface instantiation
  uart_if vif(clk, rst_n);

  // Stub DUT instantiation
  uart_stub dut (
    .clk               (vif.clk),
    .rst_n             (vif.rst_n),
    .tx_start          (vif.tx_start),
    .tx_data           (vif.tx_data),
    .parity_mode       (vif.parity_mode),
    .stop_bits_sel     (vif.stop_bits_sel),
    .inject_parity_err (vif.inject_parity_err),
    .inject_frame_err  (vif.inject_frame_err),
    .rx                (vif.tx), // Loopback tx output to rx input
    .tx                (vif.tx),
    .rx_data           (vif.rx_data),
    .tx_busy           (vif.tx_busy),
    .rx_valid          (vif.rx_valid),
    .parity_err        (vif.parity_err),
    .frame_err         (vif.frame_err)
  );

  // Assertion Module Binding
  uart_assertions assertions_inst (
    .clk           (vif.clk),
    .rst_n         (vif.rst_n),
    .tx            (vif.tx),
    .rx            (vif.rx),
    .tx_data       (vif.tx_data),
    .rx_data       (vif.rx_data),
    .tx_start      (vif.tx_start),
    .tx_busy       (vif.tx_busy),
    .rx_valid      (vif.rx_valid),
    .parity_err    (vif.parity_err),
    .frame_err     (vif.frame_err),
    .parity_mode   (vif.parity_mode),
    .stop_bits_sel (vif.stop_bits_sel)
  );

  // Functional Coverage Module Binding
  uart_coverage coverage_inst (
    .clk           (vif.clk),
    .rst_n         (vif.rst_n),
    .rx_valid      (vif.rx_valid),
    .rx_data       (vif.rx_data),
    .parity_mode   (vif.parity_mode),
    .stop_bits_sel (vif.stop_bits_sel),
    .parity_err    (vif.parity_err),
    .frame_err     (vif.frame_err)
  );

  // Testbench Environment Execution
  initial begin
    uart_env env;
    
    // Waveform dump for visual debug (VCD format)
    $dumpfile("uart_tb_top.vcd");
    $dumpvars(0, uart_tb_top);

    // Wait for reset release
    @(posedge rst_n);
    #20;

    env = new(vif);
    env.run_test(15);

    #100;
    $display("[%0t] [TB_TOP] Final Functional Coverage: %0.2f%%", $time, coverage_inst.get_coverage_pct());
    $display("[%0t] [TB_TOP] Simulation complete. Exiting.", $time);
    $finish;
  end

endmodule
