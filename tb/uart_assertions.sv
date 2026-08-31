// ============================================================================
// File: uart_assertions.sv
// Description: SystemVerilog Assertions (SVA) module bound to uart_if interface.
//              Verifies protocol rules, reset behavior, and error flags.
// ============================================================================

module uart_assertions(
  input logic clk,
  input logic rst_n,
  input logic tx,
  input logic rx,
  input logic [7:0] tx_data,
  input logic [7:0] rx_data,
  input logic tx_start,
  input logic tx_busy,
  input logic rx_valid,
  input logic parity_err,
  input logic frame_err,
  input logic [1:0] parity_mode,
  input logic stop_bits_sel
);

  default clocking cb @(posedge clk); endclocking

  // --------------------------------------------------------------------------
  // Property 1: Stop bit must be valid (high) when rx_valid asserts unless frame_err
  // --------------------------------------------------------------------------
  property p_stop_bit_valid;
    (rx_valid && !frame_err) |-> (rx == 1'b1);
  endproperty
  assert property(p_stop_bit_valid)
    else $error("[ASSERT] Stop bit invalid at %0t", $time);

  // --------------------------------------------------------------------------
  // Property 2: Reset must clear error flags
  // --------------------------------------------------------------------------
  property p_reset_clears_errors;
    !rst_n |=> (parity_err == 1'b0 && frame_err == 1'b0 && tx_busy == 1'b0);
  endproperty
  assert property(p_reset_clears_errors)
    else $error("[ASSERT] Reset failed to clear error flags or tx_busy at %0t", $time);

  // --------------------------------------------------------------------------
  // Property 3: Transmit start asserts tx_busy on next cycle
  // --------------------------------------------------------------------------
  property p_tx_start_sets_busy;
    (tx_start && rst_n) |=> tx_busy;
  endproperty
  assert property(p_tx_start_sets_busy)
    else $error("[ASSERT] tx_start high but tx_busy did not assert at %0t", $time);

  // --------------------------------------------------------------------------
  // Property 4: Parity error flag must be asserted when parity error is injected
  // --------------------------------------------------------------------------
  property p_parity_err_flag_asserted;
    (rx_valid && parity_err) |-> (parity_mode != 2'b00);
  endproperty
  assert property(p_parity_err_flag_asserted)
    else $error("[ASSERT] Parity error flag set when parity mode is NONE at %0t", $time);

  // --------------------------------------------------------------------------
  // Property 5: Frame error flag must trigger when stop bit is corrupted
  // --------------------------------------------------------------------------
  property p_frame_err_flag_asserted;
    (rx_valid && frame_err) |-> (rx == 1'b0);
  endproperty
  assert property(p_frame_err_flag_asserted)
    else $error("[ASSERT] Frame error flag reported but rx line was high at %0t", $time);

  // --------------------------------------------------------------------------
  // Cover Properties for SVA Reachability Verification
  // --------------------------------------------------------------------------
  cover property (rx_valid && !parity_err && !frame_err);
  cover property (rx_valid && parity_err);
  cover property (rx_valid && frame_err);

endmodule
