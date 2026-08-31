`timescale 1ns/1ps

// ============================================================
// File: uart_top.sv
// Description: SystemVerilog UART Top Module binding TX and RX
// ============================================================

module uart_top #(
    parameter int CLK_FREQ      = 100_000_000,
    parameter int BAUD_RATE     = 9600,
    parameter bit PARITY_ENABLE = 1'b0,
    parameter bit PARITY_ODD    = 1'b0,
    parameter int STOP_BITS     = 1
)(
    input  logic       clk,
    input  logic       reset,

    // TRANSMITTER
    input  logic       tx_start,
    input  logic [7:0] tx_data,

    output logic       tx,
    output logic       tx_busy,

    // RECEIVER
    input  logic       rx,

    output logic [7:0] rx_data,
    output logic       rx_done,

    output logic       framing_error,
    output logic       parity_error
);

    // --------------------------------------------------------
    // TRANSMITTER INSTANCE
    // --------------------------------------------------------

    uart_tx #(
        .CLK_FREQ      (CLK_FREQ),
        .BAUD_RATE     (BAUD_RATE),
        .PARITY_ENABLE (PARITY_ENABLE),
        .PARITY_ODD    (PARITY_ODD),
        .STOP_BITS     (STOP_BITS)
    ) transmitter (
        .clk      (clk),
        .reset    (reset),
        .tx_start (tx_start),
        .tx_data  (tx_data),
        .tx       (tx),
        .tx_busy  (tx_busy)
    );

    // --------------------------------------------------------
    // RECEIVER INSTANCE
    // --------------------------------------------------------

    uart_rx #(
        .CLK_FREQ      (CLK_FREQ),
        .BAUD_RATE     (BAUD_RATE),
        .PARITY_ENABLE (PARITY_ENABLE),
        .PARITY_ODD    (PARITY_ODD),
        .STOP_BITS     (STOP_BITS)
    ) receiver (
        .clk           (clk),
        .reset         (reset),
        .rx            (rx),
        .rx_data       (rx_data),
        .rx_done       (rx_done),
        .framing_error (framing_error),
        .parity_error  (parity_error)
    );

endmodule
