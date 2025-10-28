# Quick Start Guide

## Branch Prediction Unit - RTL Design Project

### ⚡ 5-Minute Quick Start

#### Step 1: Verify Prerequisites
```bash
# Check if tools are installed
iverilog -v          # Should show Icarus Verilog version
pdflatex --version   # Should show LaTeX version
make --version       # Should show GNU Make version
```

If any tool is missing:
- **Ubuntu/Debian:** `sudo apt install iverilog gtkwave texlive-full make`
- **macOS:** `brew install icarus-verilog gtkwave mactex make`
- **Windows:** Use WSL or install Cygwin with required packages

#### Step 2: Run Everything
```bash
# From project root directory
make all
```

This will:
1. ✅ Compile all RTL designs
2. ✅ Run all simulations
3. ✅ Generate waveforms
4. ✅ Build the report PDF

#### Step 3: Check Results
```bash
# View simulation output
cat sim/tb_saturating_counter.out | grep -A 10 "Test Results"

# View waveforms
make view_counter

# Open report
open report/main.pdf      # macOS
xdg-open report/main.pdf  # Linux
# Windows: Navigate to report/main.pdf
```

**Expected Output:**
- All tests should PASS
- Prediction accuracy ~85-95%
- Report should be complete IEEE format PDF

---

## 📋 What You Get

### RTL Design Files
- `rtl/saturating_counter.v` - 2-bit saturating counter FSM
- `rtl/branch_predictor.v` - Branch predictor with 256-entry PHT

### Testbenches
- `tb/tb_saturating_counter.v` - Counter testbench (200+ lines)
- `tb/tb_branch_predictor.v` - Predictor testbench (400+ lines)

### Analysis Documents
- `analysis/boolean_minimization.txt` - Complete K-map analysis
- `analysis/state_transition_graph.txt` - STG with reachability proof
- `formal/ctl_properties.txt` - 33 CTL properties
- `formal/properties.sva` - SystemVerilog assertions

### Report
- `report/main.pdf` - IEEE format, 8+ pages with all required content

---

## 🎯 Main Features

### 2-bit Saturating Counter
- Gray code state encoding for optimization
- 4 states: SNT, WNT, WT, ST
- Saturation at boundaries
- Fast prediction (combinational MSB)

### Pattern History Table
- 256 independent counters
- PC-indexed prediction
- Per-branch learning
- Statistics collection

### Formal Verification
- 33 CTL properties
- Safety and liveness proofs
- Reachability analysis
- SVA runtime checks

### Boolean Minimization
- Karnaugh maps for S₁' and S₀'
- SOP vs POS comparison
- Optimal 4-gate implementation
- Timing analysis

---

## 🔍 Quick Tests

### Test 1: Compile Counter
```bash
make compile_counter
# Expected: "Compilation successful: tb_saturating_counter"
```

### Test 2: Run Counter Simulation
```bash
make sim_counter
# Expected: See test results with PASS/FAIL status
```

### Test 3: View Waveform
```bash
make view_counter
# Expected: GTKWave opens with signal waveforms
```

### Test 4: Build Report
```bash
make report
# Expected: "Report generated: report/main.pdf"
```

---

## 📊 Understanding Results

### Simulation Output
```
========================================
Test Results Summary
========================================
Total Tests: 15
Passed:      15
Failed:      0
Success Rate: 100%
========================================
*** ALL TESTS PASSED ***
```

### Prediction Accuracy
```
Total Predictions:    245
Correct Predictions:  218
Mispredictions:       27
Accuracy:             88.98%
```

### What the Numbers Mean
- **100% test pass rate** = All functional tests passed
- **~90% accuracy** = Good prediction for consistent patterns
- **Lower accuracy (~50%)** for alternating patterns is expected

---

## 🐛 Troubleshooting

### Issue: "Command not found: iverilog"
**Solution:** Install Icarus Verilog
```bash
sudo apt install iverilog  # Ubuntu/Debian
brew install icarus-verilog # macOS
```

### Issue: "LaTeX Error: File not found"
**Solution:** Install LaTeX packages
```bash
sudo apt install texlive-full  # Ubuntu (large download ~4GB)
# Or minimal:
sudo apt install texlive texlive-latex-extra texlive-science
```

### Issue: "make: command not found"
**Solution:** Install build tools
```bash
sudo apt install build-essential  # Ubuntu/Debian
```

### Issue: No waveform window appears
**Solution:** Install GTKWave
```bash
sudo apt install gtkwave  # Ubuntu/Debian
brew install gtkwave       # macOS
```

### Issue: Compilation errors
**Solution:** Check file structure
```bash
# Verify all files exist
ls rtl/saturating_counter.v
ls rtl/branch_predictor.v
ls tb/tb_saturating_counter.v
ls tb/tb_branch_predictor.v
```

---

## 📖 Deep Dive

### Understanding the State Machine

**States:**
- **SNT (00):** Strongly predict NOT TAKEN
- **WNT (01):** Weakly predict NOT TAKEN  
- **WT (11):** Weakly predict TAKEN
- **ST (10):** Strongly predict TAKEN

**Transitions:**
- Taken branch → Move toward ST
- Not-taken branch → Move toward SNT
- Saturation at SNT and ST

**Why Gray Code?**
- Minimizes bit transitions
- Reduces power consumption
- Simplifies logic

### Key CTL Properties

**Safety:** `AG(state ∈ {SNT, WNT, WT, ST})`
- "Always, the state is valid"

**Liveness:** `AG(mispred → AF(correct_pred))`
- "Always, after a misprediction, eventually there's a correct prediction"

**Reachability:** All states reachable in ≤3 steps

### Boolean Optimization

**Best Implementation:**
- S₁' = (S₁ + T) · (S₁ + S₀) — 3 gates
- S₀' = S₁ ⊕ T — 1 gate
- P = S₁ — wire
- **Total: 4 gates**

---

## 🎓 For Submission

1. **Run full build:**
   ```bash
   make distclean
   make all
   ```

2. **Create archive:**
   ```bash
   tar -czf submission.tar.gz rtl/ tb/ formal/ analysis/ report/ Makefile README.md
   ```

3. **Verify archive:**
   ```bash
   tar -tzf submission.tar.gz
   ```

See `SUBMISSION_GUIDE.md` for complete submission instructions.

---

## 📚 What's Covered

### Lab Requirements ✅

1. ✅ **2-bit saturating counter** with state machine
2. ✅ **Pattern History Table** implementation  
3. ✅ **State encoding optimization** using Gray code
4. ✅ **Boolean minimization** with K-maps
5. ✅ **SOP vs POS** comparison and analysis
6. ✅ **CTL formulas** for temporal properties
7. ✅ **State transition graph** with full documentation
8. ✅ **Reachability proof** showing all states reachable
9. ✅ **Model checking** properties for misprediction recovery
10. ✅ **IEEE format report** with all sections

### Bonus Content ✨

- SystemVerilog Assertions for runtime verification
- Comprehensive testbenches with multiple scenarios
- Statistics collection and analysis
- Timing and power analysis
- Python scripts for visualization
- Complete build automation

---

## 🚀 Next Steps

1. **Understand the Design:**
   - Read `README.md` for overview
   - Study `rtl/saturating_counter.v` for FSM implementation
   - Review state transition graph in `analysis/`

2. **Explore Verification:**
   - Examine testbenches in `tb/`
   - Study CTL properties in `formal/ctl_properties.txt`
   - Run simulations and view waveforms

3. **Analyze Optimization:**
   - Review Boolean minimization in `analysis/`
   - Understand K-maps and gate counts
   - Compare SOP vs POS implementations

4. **Read the Report:**
   - Open `report/main.pdf`
   - Understand methodology and results
   - Review formal proofs

---

## 💡 Tips

- **Learning:** Start with the counter, then move to predictor
- **Debugging:** Use waveform viewer to visualize behavior
- **Verification:** Check that all assertions pass
- **Performance:** Review accuracy statistics
- **Documentation:** Everything is in the report PDF

---

## ⏱️ Time Investment

- **Quick look:** 10 minutes (run `make all`)
- **Understanding:** 1-2 hours (read code and report)
- **Deep dive:** 4-6 hours (study all details)
- **Customization:** 2-4 hours (modify and experiment)

---

## 🆘 Help

- See `README.md` for detailed documentation
- See `SUBMISSION_GUIDE.md` for submission info
- Check `Makefile` with `make help`
- Review report PDF for complete explanation

---

**Ready to dive in? Run `make all` and explore! 🎉**

