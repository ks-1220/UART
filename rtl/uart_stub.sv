// ============================================================================
// File: uart_stub.sv
// Description: Behavioral non-synthesizable stub DUT for UART transmitter and receiver.
//              Generates realistic UART serial frames and supports controllable
//              error injection (parity bit corruption, frame error generation).
// ============================================================================

module uart_stub (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       tx_start,
  input  logic [7:0] tx_data,
  input  logic [1:0] parity_mode,   // 2'b00: None, 2 me01: Even, 2'b10: Odd
  input  logic       stop_bits_sel, // 1'b0: 1 stop bit, 1'b1: 2 stop bits
  input  logic       inject_parity_err,
  input  logic       inject_frame_err,
  input  logic       rx,            // Serial input
  output logic       tx,            // Serial output
  output logic [7:0] rx_data,
  output logic       tx_busy,
  output logic       rx_valid,
  output logic       parity_err,
  output logic       frame_err
);

  // Bit period simulation cycles (e.g. 4 clock cycles per bit for fast sim)
  parameter int BIT_PERIOD = 4;

  // Internal state registers
  logic [7:0] tx_shift_reg;
  logic [7:0] rx_shift_reg;
  logic       calc_parity;

  // Defaults
  initial begin
    tx         = 1'b1;
    tx_busy    = 1'b0;
    rx_data    = 8'h00;
    rx_valid   = 1'b0;
    parity_err = 1'b0;
    frame_err  = 1'b0;
  end

  // Reset handling
  always @(negedge rst_n) begin
    if (!rst_n) begin
      tx         <= 1'b1;
      tx_busy    <= 1'b0;
      rx_data    <= 8'h00;
      rx_valid   <= 1'b0;
      parity_err <= 1'b0;
      frame_err  <= 1'b0;
    end
  end

  // Task to delay by one UART bit period
  task automatic wait_bit_period();
    repeat (BIT_PERIOD) @(posedge clk);
  endtask

  // Behavioral Transmitter & Receiver Loopback Engine
  always @(posedge clk) begin
    if (!rst_n) begin
      tx         <= 1'b1;
      tx_busy    <= 1'b0;
      rx_valid   <= 1'b0;
      parity_err <= 1'b0;
      frame_err  <= 1'b0;
    end else if (tx_start && !tx_busy) begin
      fork
        begin
          tx_busy <= 1'b1;
          rx_valid <= 1'b0;
          parity_err <= 1'b0;
          frame_err <= 1'b0;
          tx_shift_reg = tx_data;

          // Compute parity bit
          if (parity_mode == 2'b01) begin      // Even parity
            calc_parity = ^tx_data;
          end else if (parity_mode == 2'b10) begin // Odd parity
            calc_parity = ~(^tx_data);
          end else begin
            calc_parity = 1'b0;
          end

          // Inject parity error if requested
          if (inject_parity_err) begin
            calc_parity = ~calc_parity;
          end

          // 1. Start Bit (Low)
          tx <= 1'b0;
          wait_bit_period();

          // 2. Data Bits (8 bits, LSB first)
          for (int i = 0; i < 8; i++) begin
            tx <= tx_shift_reg[i];
            wait_bit_period();
          end

          // 3. Parity Bit (if enabled)
          if (parity_mode != 2'b00) begin
            tx <= calc_parity;
            wait_bit_period();
          end

          // 4. Stop Bit(s) (High unless frame error injected)
          if (inject_frame_err) begin
            tx <= 1'b0; // Invalid stop bit
          end else begin
            tx <= 1'b1; // Valid stop bit
          end
          wait_bit_period();

          if (stop_bits_sel == 1'b1) begin // Second stop bit
            tx <= 1'b1;
            wait_bit_period();
          end

          // Transmission complete: loop back sampled data to rx outputs
          rx_data    <= tx_data;
          rx_valid   <= 1'b1;
          parity_err <= inject_parity_err;
          frame_err  <= inject_frame_err;
          tx         <= 1'b1; // Return to idle
          tx_busy    <= 1'b0;
        end
      join_none
    end
  end

endmodule
