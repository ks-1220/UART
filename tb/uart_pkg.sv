// ============================================================================
// File: uart_pkg.sv
// Description: SystemVerilog Package containing transaction classes, enums,
//              and configuration constraints for UART verification environment.
// ============================================================================

package uart_pkg;

  typedef enum logic [1:0] {
    PARITY_NONE = 2'b00,
    PARITY_EVEN = 2'b01,
    PARITY_ODD  = 2'b10
  } parity_e;

  typedef enum logic {
    STOP_1BIT  = 1'b0,
    STOP_2BITS = 1'b1
  } stop_bits_e;

  class uart_txn;
    // Randomized fields
    rand bit [7:0] data;
    rand bit [1:0] parity_mode;
    rand bit       stop_bits_sel;

    // Error injection knobs
    bit inject_parity_err;
    bit inject_frame_err;

    // Constraints
    constraint c_data {
      data dist { 8'h00 := 5, 8'hFF := 5, 8'hA5 := 5, [8'h01:8'hFE] := 85 };
    }

    constraint c_parity {
      parity_mode inside {PARITY_NONE, PARITY_EVEN, PARITY_ODD};
    }

    // Constructor
    function new(bit [7:0] d = 8'h00, bit [1:0] p = PARITY_NONE, bit s = STOP_1BIT);
      this.data              = d;
      this.parity_mode       = p;
      this.stop_bits_sel     = s;
      this.inject_parity_err = 1'b0;
      this.inject_frame_err  = 1'b0;
    endfunction

    // Print helper
    function void display(string prefix = "UART_TXN");
      $display("[%0t] [%s] Data=0x%0h (0b%08b) | ParityMode=%0d | StopBits=%0d | ParityErrInj=%0b | FrameErrInj=%0b",
               $time, prefix, data, data, parity_mode, stop_bits_sel, inject_parity_err, inject_frame_err);
    endfunction

    // Comparison function
    function bit compare(uart_txn rhs);
      if (rhs == null) return 0;
      return (this.data == rhs.data) &&
             (this.parity_mode == rhs.parity_mode) &&
             (this.stop_bits_sel == rhs.stop_bits_sel);
    endfunction

    // Copy function
    function uart_txn copy();
      uart_txn clone = new(this.data, this.parity_mode, this.stop_bits_sel);
      clone.inject_parity_err = this.inject_parity_err;
      clone.inject_frame_err  = this.inject_frame_err;
      return clone;
    endfunction
  endclass

endpackage: uart_pkg
