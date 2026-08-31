`timescale 1ns/1ps

// ============================================================
// File: uart_tx.sv
// Description: Configurable SystemVerilog UART Transmitter
// ============================================================

module uart_tx #(
    parameter int CLK_FREQ      = 100_000_000,
    parameter int BAUD_RATE     = 9600,
    parameter bit PARITY_ENABLE = 1'b0,
    parameter bit PARITY_ODD    = 1'b0,
    parameter int STOP_BITS     = 1
)(
    input  logic       clk,
    input  logic       reset,

    input  logic       tx_start,
    input  logic [7:0] tx_data,

    output logic       tx,
    output logic       tx_busy
);

    localparam int CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    // Prevent zero-width counter when STOP_BITS = 1
    localparam int STOP_CNT_WIDTH =
        (STOP_BITS <= 1) ? 1 : $clog2(STOP_BITS);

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
    logic [7:0]                      tx_data_reg;

    logic                            parity_bit;
    logic [STOP_CNT_WIDTH-1:0]       stop_count;


    // --------------------------------------------------------
    // PARITY GENERATION
    // --------------------------------------------------------

    always_comb begin
        if (PARITY_ODD)
            parity_bit = ~(^tx_data_reg);
        else
            parity_bit = ^tx_data_reg;
    end


    // --------------------------------------------------------
    // TRANSMITTER FSM
    // --------------------------------------------------------

    always_ff @(posedge clk) begin
        if (reset) begin
            state        <= IDLE;
            baud_counter <= '0;
            bit_index    <= '0;
            tx_data_reg  <= '0;
            stop_count   <= '0;

            tx           <= 1'b1;
            tx_busy      <= 1'b0;
        end
        else begin
            case (state)
                IDLE: begin
                    tx           <= 1'b1;
                    tx_busy      <= 1'b0;
                    baud_counter <= '0;
                    bit_index    <= '0;
                    stop_count   <= '0;

                    if (tx_start) begin
                        tx_data_reg <= tx_data;
                        tx_busy     <= 1'b1;
                        state       <= START;
                    end
                end

                START: begin
                    tx      <= 1'b0;
                    tx_busy <= 1'b1;

                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= '0;
                        bit_index    <= '0;
                        state        <= DATA;
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                DATA: begin
                    tx      <= tx_data_reg[bit_index];
                    tx_busy <= 1'b1;

                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= '0;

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
                    tx      <= parity_bit;
                    tx_busy <= 1'b1;

                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= '0;
                        stop_count   <= '0;
                        state        <= STOP;
                    end
                    else begin
                        baud_counter <= baud_counter + 1'b1;
                    end
                end

                STOP: begin
                    tx      <= 1'b1;
                    tx_busy <= 1'b1;

                    if (baud_counter == CLKS_PER_BIT - 1) begin
                        baud_counter <= '0;

                        if (stop_count == STOP_BITS - 1) begin
                            tx_busy <= 1'b0;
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
                    tx           <= 1'b1;
                    tx_busy      <= 1'b0;
                end
            endcase
        end
    end

endmodule
