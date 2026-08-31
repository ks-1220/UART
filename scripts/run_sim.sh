#!/bin/bash
# ============================================================================
# File: run_sim.sh
# Description: Shell script to compile and simulate UART Verification Environment
# ============================================================================

SIMULATOR="${1:-modelsim}"
mkdir -p reports

if [ "$SIMULATOR" = "modelsim" ] || [ "$SIMULATOR" = "questasim" ]; then
    echo "[INFO] Running compilation with ModelSim/QuestaSim..."
    vlib work
    vlog -sv -work work rtl/uart_stub.sv tb/uart_if.sv tb/uart_pkg.sv tb/uart_driver.sv tb/uart_monitor.sv tb/uart_scoreboard.sv tb/uart_assertions.sv tb/uart_coverage.sv tb/uart_test.sv tb/uart_tb_top.sv
    vsim -c -do "run -all; quit" uart_tb_top | tee reports/sim_modelsim.log
elif [ "$SIMULATOR" = "icarus" ]; then
    echo "[INFO] Running compilation with Icarus Verilog..."
    iverilog -g2012 -o reports/uart_tb.out rtl/*.sv tb/*.sv
    vvp reports/uart_tb.out | tee reports/sim_icarus.log
else
    echo "[ERROR] Unknown simulator '$SIMULATOR'. Options: modelsim, questasim, icarus"
    exit 1
fi
