@echo off
rem ============================================================================
rem File: run_sim.bat
rem Description: Windows Batch Script to compile and simulate UART verification environment
rem              Supports ModelSim / QuestaSim (vlog/vsim) and Icarus Verilog (iverilog/vvp).
rem ============================================================================

set SIMULATOR=%1
if "%SIMULATOR%"=="" set SIMULATOR=modelsim

if not exist "reports" mkdir reports

if /i "%SIMULATOR%"=="modelsim" goto RUN_MODELSIM
if /i "%SIMULATOR%"=="questasim" goto RUN_MODELSIM
if /i "%SIMULATOR%"=="icarus" goto RUN_ICARUS

echo Unknown simulator '%SIMULATOR%'. Use 'modelsim', 'questasim', or 'icarus'.
exit /b 1

:RUN_MODELSIM
echo [INFO] Running compilation with ModelSim / QuestaSim...
vlib work
vlog -sv -work work tb/uart_pkg.sv tb/uart_if.sv rtl/uart_tx.sv rtl/uart_rx.sv rtl/uart_top.sv rtl/uart_stub.sv tb/uart_driver.sv tb/uart_monitor.sv tb/uart_scoreboard.sv tb/uart_assertions.sv tb/uart_coverage.sv tb/uart_test.sv tb/uart_tb_top.sv
if %errorlevel% neq 0 (
    echo [ERROR] Compilation failed!
    exit /b %errorlevel%
)
echo [INFO] Running simulation...
vsim -c -do "run -all; quit" uart_tb_top > reports/sim_modelsim.log 2>&1
echo [INFO] Simulation log saved to reports/sim_modelsim.log
goto END

:RUN_ICARUS
echo [INFO] Running compilation with Icarus Verilog...
echo [NOTE] Icarus has limited SystemVerilog class/mailbox support; use ModelSim/Questa for full TB. Trying compile...
iverilog -g2012 -o reports/uart_tb.out tb/uart_pkg.sv tb/uart_if.sv rtl/uart_tx.sv rtl/uart_rx.sv rtl/uart_top.sv rtl/uart_stub.sv tb/uart_driver.sv tb/uart_monitor.sv tb/uart_scoreboard.sv tb/uart_assertions.sv tb/uart_coverage.sv tb/uart_test.sv tb/uart_tb_top.sv
if %errorlevel% neq 0 (
    echo [ERROR] Icarus compilation failed!
    exit /b %errorlevel%
)
echo [INFO] Running simulation...
vvp reports/uart_tb.out > reports/sim_icarus.log 2>&1
echo [INFO] Simulation log saved to reports/sim_icarus.log
goto END

:END
echo [INFO] Done.
