`timescale 1ns/1ps

// ============================================================
// File: uart_rx.sv
// Description: Configurable SystemVerilog UART Receiver
// ============================================================

module uart_rx #(
    parameter int CLK_FREQ      = 100_000_000,
    parameter int BAUD_RATE     = 9600,
    parameter bit PARITY_ENABLE = 1'b0,
    parameter bit PARITY_ODD    = 1'b0,
    parameter int STOP_BITS     = 1
)(
    input  logic       clk,
    input  logic       reset,

    input  logic       rx,

    output logic [7:0] rx_data,
    output logic       rx_done,

    output logic       framing_error,
    output logic       parity_error
);

    localparam int CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    localparam int HALF_CLKS_PER_BIT = CLKS_PER_BIT / 2;

    localparam int STOP_CNT_WIDTH = (STOP_BITS <= 1) ? 1 : $clog2(STOP_BITS);

    // --------------------------------------------------------
    // RX SYNCHRONIZER
    // --------------------------------------------------------

    logic rx_sync_0;
    logic rx_sync_1;

    always_ff @(posedge clk) begin
        if (reset) begin
            rx_sync_0 <= 1'b1;
            rx_sync_1 <= 1'b1;
        end
        else begin
            rx_sync_0 <= rx;
            rx_sync_1 <= rx_sync_0;
        end
    end

    // --------------------------------------------------------
    // RECEIVER FSM
    // --------------------------------------------------------

    typedef enum logic [2:0] {
        IDLE,
        START,
        DATA,
        PARITY,
        STOP
    } state_t;

    state_t state;

    logic [$clog2(CLKS_PER_BIT)-1:0] baud_counter;
    logic [2:0]                      bit_index;
    logic [7:0]                      rx_data_reg;
    logic                            parity_expected;
    logic [STOP_CNT_WIDTH-1:0]       stop_count;

    // --------------------------------------------------------
    // EXPECTED PARITY
    // --------------------------------------------------------

    always_comb begin
        if (PARITY_ODD)
            parity_expected = ~(^rx_data_reg);
        else
            parity_expected = ^rx_data_reg;
    end

    // --------------------------------------------------------
    // RECEIVER FSM LOGIC
    // --------------------------------------------------------

    always_ff @(posedge clk) begin
        if (reset) begin
            state          <= IDLE;
            baud_counter   <= '0;
            bit_index      <= '0;
            rx_data_reg    <= '0;
            stop_count     <= '0;

            rx_data        <= '0;
            rx_done        <= 1'b0;

            framing_error  <= 1'b0;
            parity_error   <= 1'b0;
        end
        else begin
            // Default: rx_done is one clock pulse
            rx_done <= 1'b0;

            case (state)
                IDLE: begin
                    baud_counter <= '0;
                    bit_index    <= '0;
                    stop_count   <= '0;

                    if (rx_sync_1 == 1'b0) begin
                        framing_error <= 1'b0;
                        parity_error  <= 1'b0;
                        state         <= START;
                    end
                end

                START: begin
                    // Sample in middle of start bit
                    if (baud_counter == HALF_CLKS_PER_BIT - 1) begin
                        baud_counter <= '0;

                        if (rx_sync_1 == 1'b0) begin
                            bit_index <= '0;
                            state     <= DATA;
                        end
                        else begin
                            // False start bit
                            state <= IDLE;
                        end
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                DATA: begin
                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= '0;
                        // LSB FIRST
                        rx_data_reg[bit_index] <= rx_sync_1;

                        if (bit_index == 3'd7) begin
                            if (PARITY_ENABLE) begin
                                state <= PARITY;
                            end
                            else begin
                                stop_count <= '0;
                                state      <= STOP;
                            end
                        end
                        else begin
                            bit_index <= bit_index + 1'b1;
                        end
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                PARITY: begin
                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= '0;

                        if (rx_sync_1 != parity_expected)
                            parity_error <= 1'b1;

                        stop_count <= '0;
                        state      <= STOP;
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                STOP: begin
                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= '0;

                        if (rx_sync_1 == 1'b0)
                            framing_error <= 1'b1;

                        if (stop_count == STOP_BITS - 1) begin
                            rx_data <= rx_data_reg;
                            rx_done <= 1'b1;
                            state   <= IDLE;
                        end
                        else begin
                            stop_count <= stop_count + 1'b1;
                        end
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                default: begin
                    state        <= IDLE;
                    baud_counter <= '0;
                    bit_index    <= '0;
                    stop_count   <= '0;
                end
            endcase
        end
    end

endmodule
