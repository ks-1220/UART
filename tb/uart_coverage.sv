`timescale 1ns/1ps

// ============================================================
// File: uart_coverage.sv
// Description: Functional Coverage module using SystemVerilog covergroups.
//              Measures coverage across data patterns, error flags, and configurations.
// ============================================================

module uart_coverage(
  input logic       clk,
  input logic       reset,
  input logic       rx_done,
  input logic [7:0] rx_data,
  input logic       parity_error,
  input logic       framing_error,
  input logic       tx_busy,
  input logic [1:0] parity_mode,  // 00:None, 01:Even, 10:Odd
  input logic       stop_bits_sel  // 0:1 stop bit, 1:2 stop bits
);

  covergroup cg_uart @(posedge rx_done);
    option.per_instance = 1;
    option.name = "cg_uart_instance";

    // Data coverpoint with corner cases (Table 8.3)
    data_cp: coverpoint rx_data {
      bins zero   = {8'h00};
      bins ff     = {8'hFF};
      bins a5     = {8'hA5};
      bins _5a    = {8'h5A};
      bins others = default;
    }

    // Error combination coverpoint
    err_cp: coverpoint {parity_error, framing_error} {
      bins no_error     = {2'b00};
      bins frame_error  = {2'b01};
      bins parity_error = {2'b10};
      bins double_error = {2'b11};
    }

    // Parity-mode coverpoint (None/Even/Odd)
    parity_cp: coverpoint parity_mode {
      bins none = {2'b00};
      bins even = {2'b01};
      bins odd  = {2'b10};
    }

    // Stop-bit configuration coverpoint (1 vs 2)
    stop_cp: coverpoint stop_bits_sel {
      bins one_stop = {1'b0};
      bins two_stop = {1'b1};
    }

    // Cross coverage across data corner cases and error state
    cross_data_err: cross data_cp, err_cp;

    // Cross: Parity Mode x Error Type (synopsis 8.8)
    cross_parity_err: cross parity_cp, err_cp;

    // Cross: Stop-bit config x Transfer grouping via error state
    cross_stop_err: cross stop_cp, err_cp;

  endgroup

  // Reset-scenario covergroup: reset in IDLE vs mid-frame (T01)
  covergroup cg_reset @(posedge clk);
    option.per_instance = 1;
    reset_cp: coverpoint reset {
      bins in_reset  = {1'b1};
      bins out_reset = {1'b0};
    }
    busy_cp: coverpoint tx_busy {
      bins idle = {1'b0};
      bins busy = {1'b1};
    }
    cross_reset_busy: cross reset_cp, busy_cp;
  endgroup

  // Instantiate covergroup
  cg_uart cg_inst;
  cg_reset cg_reset_inst;

  initial begin
    cg_inst = new();
    cg_reset_inst = new();
  end

  function real get_coverage_pct();
    return (cg_inst.get_inst_coverage() + cg_reset_inst.get_inst_coverage()) / 2.0;
  endfunction

endmodule
