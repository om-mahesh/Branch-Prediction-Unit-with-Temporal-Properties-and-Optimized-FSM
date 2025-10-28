@echo off
REM Script to run complete simulations and collect statistics (Windows)

echo ==========================================
echo Branch Predictor Simulation Suite
echo ==========================================
echo.

REM Check if Icarus Verilog is available
where iverilog >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Icarus Verilog (iverilog) not found!
    echo Please install from: https://bleyer.org/icarus/
    exit /b 1
)

REM Clean previous outputs
echo [1] Cleaning previous simulation outputs...
if exist sim_counter.exe del sim_counter.exe
if exist sim_predictor.exe del sim_predictor.exe
if exist *.vcd del *.vcd
if exist simulation.log del simulation.log

REM Compile and run saturating counter testbench
echo.
echo [2] Compiling saturating counter testbench...
iverilog -o sim_counter tb\tb_saturating_counter.v rtl\saturating_counter.v

if %ERRORLEVEL% EQU 0 (
    echo [3] Running saturating counter simulation...
    vvp sim_counter > simulation.log 2>&1
) else (
    echo [ERROR] Compilation failed for saturating counter
    exit /b 1
)

REM Compile and run branch predictor testbench
echo.
echo [4] Compiling branch predictor testbench...
iverilog -o sim_predictor tb\tb_branch_predictor.v rtl\branch_predictor.v rtl\saturating_counter.v

if %ERRORLEVEL% EQU 0 (
    echo [5] Running branch predictor simulation...
    vvp sim_predictor >> simulation.log 2>&1
) else (
    echo [ERROR] Compilation failed for branch predictor
    exit /b 1
)

REM Analyze results
echo.
echo [6] Analyzing simulation results...
if exist scripts\collect_accuracy_stats.py (
    python scripts\collect_accuracy_stats.py simulation.log
) else (
    echo [WARNING] Analysis script not found
    echo Please check simulation.log manually
)

echo.
echo ==========================================
echo Simulation Complete!
echo ==========================================
echo Output files:
echo   - simulation.log (full output)
echo   - *.vcd (waveform files)
echo.

pause

