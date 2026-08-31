// ============================================================================
// File: uart_coverage.sv
// Description: Functional Coverage module using SystemVerilog covergroups.
//              Measures coverage across data patterns, parity modes, stop bit sel,
//              and error injection combinations.
// ============================================================================

module uart_coverage(
  input logic clk,
  input logic rst_n,
  input logic rx_valid,
  input logic [7:0] rx_data,
  input logic [1:0] parity_mode,
  input logic stop_bits_sel,
  input logic parity_err,
  input logic frame_err
);

  covergroup cg_uart @(posedge rx_valid);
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

    // Parity mode coverpoint
    parity_cp: coverpoint parity_mode {
      bins none = {2'b00};
      bins even = {2'b01};
      bins odd  = {2'b10};
    }

    // Stop bits selection coverpoint
    stop_cp: coverpoint stop_bits_sel {
      bins stop_1bit  = {1'b0};
      bins stop_2bits = {1'b1};
    }

    // Error combination coverpoint
    err_cp: coverpoint {parity_err, frame_err} {
      bins no_error     = {2'b00};
      bins frame_error  = {2 me01};
      bins parity_error = {2 me10};
    }

    // Cross coverage across parity, stop bit configuration, and error state
    cross_config_err: cross parity_cp, stop_cp, err_cp;

    // Cross coverage across data corner cases and parity mode
    cross_data_parity: cross data_cp, parity_cp;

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
