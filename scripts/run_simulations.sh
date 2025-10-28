#!/bin/bash
# Script to run complete simulations and collect statistics

echo "=========================================="
echo "Branch Predictor Simulation Suite"
echo "=========================================="
echo ""

# Check if Icarus Verilog is available
if ! command -v iverilog &> /dev/null; then
    echo "[ERROR] Icarus Verilog (iverilog) not found!"
    echo "Please install: sudo apt-get install iverilog"
    exit 1
fi

# Clean previous outputs
echo "[1] Cleaning previous simulation outputs..."
rm -f sim_counter sim_predictor *.vcd simulation.log 2>/dev/null

# Compile and run saturating counter testbench
echo ""
echo "[2] Compiling saturating counter testbench..."
iverilog -o sim_counter tb/tb_saturating_counter.v rtl/saturating_counter.v

if [ $? -eq 0 ]; then
    echo "[3] Running saturating counter simulation..."
    vvp sim_counter | tee -a simulation.log
else
    echo "[ERROR] Compilation failed for saturating counter"
    exit 1
fi

# Compile and run branch predictor testbench
echo ""
echo "[4] Compiling branch predictor testbench..."
iverilog -o sim_predictor tb/tb_branch_predictor.v rtl/branch_predictor.v rtl/saturating_counter.v

if [ $? -eq 0 ]; then
    echo "[5] Running branch predictor simulation..."
    vvp sim_predictor | tee -a simulation.log
else
    echo "[ERROR] Compilation failed for branch predictor"
    exit 1
fi

# Analyze results
echo ""
echo "[6] Analyzing simulation results..."
if [ -f "scripts/collect_accuracy_stats.py" ]; then
    python3 scripts/collect_accuracy_stats.py simulation.log
else
    echo "[WARNING] Analysis script not found"
    echo "Please check simulation.log manually"
fi

echo ""
echo "=========================================="
echo "Simulation Complete!"
echo "=========================================="
echo "Output files:"
echo "  - simulation.log (full output)"
echo "  - *.vcd (waveform files)"
echo ""

