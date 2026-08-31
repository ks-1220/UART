`timescale 1ns/1ps

// ============================================================
// File: uart_pkg.sv
// Description: SystemVerilog Package with transaction class, mailboxes,
//              and configuration enums for UART verification environment.
// ============================================================

package uart_pkg;

  typedef enum logic [1:0] {
    PARITY_NONE = 2'b00,
    PARITY_EVEN = 2'b01,
    PARITY_ODD  = 2'b10
  } parity_e;

  class uart_txn;
    // Transaction Data
    rand bit [7:0] data;

    // Config parameters
    bit parity_enable;
    bit parity_odd;
    bit [1:0] stop_bits;

    // Error Injection Knobs
    bit inject_parity_err;
    bit inject_frame_err;

    // Output status sampled by Monitor
    bit [7:0] rx_data;
    bit       framing_error;
    bit       parity_error;

    // Constraints for Data Patterns
    constraint c_data_patterns {
      data dist { 8'h00 := 10, 8'hFF := 10, 8'hA5 := 10, 8'h5A := 10, [8'h01:8'hFE] := 60 };
    }

    // Constructor
    function new(bit [7:0] d = 8'h00);
      this.data              = d;
      this.parity_enable     = 1'b0;
      this.parity_odd        = 1'b0;
      this.stop_bits         = 2'd1;
      this.inject_parity_err = 1'b0;
      this.inject_frame_err  = 1'b0;
      this.rx_data           = 8'h00;
      this.framing_error     = 1'b0;
      this.parity_error      = 1'b0;
    endfunction

    // Print helper
    function void display(string prefix = "UART_TXN");
      $display("[%0t] [%s] Data=0x%0h (0b%08b) | ParityEn=%0b ParityOdd=%0b StopBits=%0d | InjParityErr=%0b InjFrameErr=%0b | RxData=0x%0h ParityErr=%0b FrameErr=%0b",
               $time, prefix, data, data, parity_enable, parity_odd, stop_bits, inject_parity_err, inject_frame_err, rx_data, parity_error, framing_error);
    endfunction

    // Copy helper
    function uart_txn copy();
      uart_txn clone = new(this.data);
      clone.parity_enable     = this.parity_enable;
      clone.parity_odd        = this.parity_odd;
      clone.stop_bits         = this.stop_bits;
      clone.inject_parity_err = this.inject_parity_err;
      clone.inject_frame_err  = this.inject_frame_err;
      clone.rx_data           = this.rx_data;
      clone.framing_error     = this.framing_error;
      clone.parity_error      = this.parity_error;
      return clone;
    endfunction
  endclass

endpackage: uart_pkg
