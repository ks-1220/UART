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
  input logic       framing_error
);

  covergroup cg_uart @(posedge rx_done);
    option.per_instance = 1;
    option.name = "cg_uart_instance";

    // Data coverpoint with corner cases
    data_cp: coverpoint rx_data {
      bins zero   = {8'h00};
      bins ff     = {8'hFF};
      bins a5     = {8'hA5};
      bins 5a     = {8'h5A};
      bins others = default;
    }

    // Error combination coverpoint
    err_cp: coverpoint {parity_error, framing_error} {
      bins no_error     = {2'b00};
      bins frame_error  = {2'b01};
      bins parity_error = {2'b10};
      bins double_error = {2'b11};
    }

    // Cross coverage across data corner cases and error state
    cross_data_err: cross data_cp, err_cp;

  endgroup

  // Instantiate covergroup
  cg_uart cg_inst;

  initial begin
    cg_inst = new();
  end

  function real get_coverage_pct();
    return cg_inst.get_inst_coverage();
  endfunction

endmodule
