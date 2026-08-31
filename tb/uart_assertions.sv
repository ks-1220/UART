`timescale 1ns/1ps

// ============================================================
// File: uart_assertions.sv
// Description: Concurrent SystemVerilog Assertions (SVA) module.
//              Verifies protocol rules, reset clearing, and error flags.
// ============================================================

module uart_assertions (
  input logic       clk,
  input logic       reset,
  input logic       tx,
  input logic       rx,
  input logic [7:0] tx_data,
  input logic [7:0] rx_data,
  input logic       tx_start,
  input logic       tx_busy,
  input logic       rx_done,
  input logic       parity_error,
  input logic       framing_error
);

  default clocking cb @(posedge clk); endclocking

  // --------------------------------------------------------------------------
  // Property 1: Reset must clear error flags and tx_busy state
  // --------------------------------------------------------------------------
  property p_reset_clears_errors;
    reset |=> (parity_error == 1'b0 && framing_error == 1'b0 && tx_busy == 1'b0 && rx_done == 1'b0);
  endproperty
  assert property(p_reset_clears_errors)
    else $error("[ASSERT] Reset failed to clear error flags, tx_busy, or rx_done at %0t", $time);

  // --------------------------------------------------------------------------
  // Property 2: tx_start pulse must assert tx_busy on next cycle
  // --------------------------------------------------------------------------
  property p_tx_start_sets_busy;
    (tx_start && !reset) |=> tx_busy;
  endproperty
  assert property(p_tx_start_sets_busy)
    else $error("[ASSERT] tx_start pulsed but tx_busy did not assert at %0t", $time);

  // --------------------------------------------------------------------------
  // Property 3: Stop bit must be valid (HIGH) when rx_done asserts without framing error
  // --------------------------------------------------------------------------
  property p_stop_bit_valid;
    (rx_done && !framing_error) |-> (rx == 1'b1);
  endproperty
  assert property(p_stop_bit_valid)
    else $error("[ASSERT] Stop bit invalid (sampled low) at %0t", $time);

  // --------------------------------------------------------------------------
  // Property 4: rx_done pulse duration must be exactly 1 clock cycle
  // --------------------------------------------------------------------------
  property p_rx_done_pulse;
    rx_done |=> !rx_done;
  endproperty
  assert property(p_rx_done_pulse)
    else $error("[ASSERT] rx_done was active for more than 1 clock cycle at %0t", $time);

  // --------------------------------------------------------------------------
  // Cover Properties for SVA Reachability Verification
  // --------------------------------------------------------------------------
  cover property (rx_done && !parity_error && !framing_error);
  cover property (parity_error);
  cover property (framing_error);

endmodule
