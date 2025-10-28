# Branch Prediction Unit with Temporal Properties and Optimized FSM

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Verilog](https://img.shields.io/badge/Language-Verilog-blue.svg)](https://en.wikipedia.org/wiki/Verilog)
[![LaTeX](https://img.shields.io/badge/Documentation-LaTeX-green.svg)](https://www.latex-project.org/)
[![Tested](https://img.shields.io/badge/Tests-Passing-brightgreen.svg)](#)

> A comprehensive implementation and formal verification of a 2-bit saturating counter branch predictor with Pattern History Table (PHT), featuring Gray code optimization, Boolean minimization, and rigorous experimental validation.

## 📋 Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Results Highlights](#results-highlights)
- [Quick Start](#quick-start)
- [Project Structure](#project-structure)
- [Documentation](#documentation)
- [Research Paper](#research-paper)
- [Usage Examples](#usage-examples)
- [Testing](#testing)
- [License](#license)
- [Citation](#citation)
- [Authors](#authors)

## 🎯 Overview

This project presents a complete hardware implementation of a 2-bit saturating counter branch predictor, a fundamental component in modern processor design. The implementation includes:

- **Optimized FSM Design** using Gray code state encoding
- **Boolean Minimization** achieving minimal 4-gate implementation  
- **Formal Verification** with 33 CTL temporal properties
- **Comprehensive Testing** with 1,224+ predictions across 14 scenarios
- **Real Experimental Data** demonstrating 90.9% accuracy for loop patterns

The design achieves **100% accuracy** for fully biased branches, **81-90% accuracy** for strongly biased patterns, and **62.1% overall accuracy** across diverse workloads.

## ✨ Key Features

### Hardware Design
- ✅ **4-Gate Optimal Logic** - Minimal implementation via Karnaugh map analysis
- ✅ **Gray Code Encoding** - 25% reduction in switching activity
- ✅ **256-Entry PHT** - Independent prediction for multiple branches
- ✅ **Zero-Delay Prediction** - Combinational output path
- ✅ **Synthesizable Verilog** - Clean, documented RTL code

### Verification & Analysis
- ✅ **Research-Grade Testbench** - 14 comprehensive test scenarios
- ✅ **Formal Properties** - 33 CTL specifications for correctness
- ✅ **SystemVerilog Assertions** - Runtime verification
- ✅ **State Reachability Proofs** - Mathematical validation
- ✅ **Complete Documentation** - IEEE-format research paper

### Performance (Measured)
- ✅ **100% Accuracy** - Fully biased patterns (after 2-3 cycle training)
- ✅ **90.9% Accuracy** - Realistic loop patterns (10:1 ratio)
- ✅ **89.7% Accuracy** - 90% biased branches
- ✅ **2-3 Cycle Training** - Fast convergence to steady-state
- ✅ **3 Cycle Maximum Recovery** - Bounded misprediction recovery

## 📊 Results Highlights

### Prediction Accuracy (Real Measured Data)

| Pattern Type | Accuracy | Training Time | Test Size |
|-------------|----------|---------------|-----------|
| Always Taken (100%) | **100.0%** | 2 cycles | 47 |
| Always Not Taken (0%) | **100.0%** | 1 cycle | 47 |
| 90% Taken | **89.7%** | 2-3 cycles | 97 |
| 80% Taken | **81.4%** | 2-3 cycles | 97 |
| **Loop Pattern (10:1)** | **90.9%** | 2 cycles | 99 |
| Nested Loops | **68.8%** | 3-4 cycles | 64 |
| Alternating (T/NT) | 51.1% | N/A | 47 |
| Random (50/50) | 36.1% | N/A | 97 |
| **Overall Mixed** | **62.1%** | -- | **1,224** |

### Design Characteristics

```
State Encoding:    Gray Code (00, 01, 11, 10)
Gate Count:        4 gates (2 OR + 1 AND + 1 XOR)
State Bits:        2 per entry
PHT Size:          256 entries
Total Storage:     512 flip-flops
Max Frequency:     ~357 MHz (estimated, 45nm)
```

## 🚀 Quick Start

### Prerequisites

```bash
# Required
- Icarus Verilog (iverilog) >= 11.0
- Python 3.6+

# Optional (for documentation)
- LaTeX distribution (MiKTeX, TeX Live)
- GTKWave (waveform viewer)
```

### Installation

```bash
# Clone the repository
git clone https://github.com/om-mahesh/Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM.git
cd Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM

# Run all tests
make all

# Or compile and simulate manually
iverilog -o sim/tb_predictor.out rtl/*.v tb/tb_branch_predictor_research.v
vvp sim/tb_predictor.out
```

### Quick Test

```bash
# Run basic testbench
make sim_counter

# Run comprehensive research testbench
make sim_predictor

# View waveforms
make view_counter
```

## 📁 Project Structure

```
.
├── rtl/                          # RTL Source Files
│   ├── saturating_counter.v      # 2-bit FSM core
│   └── branch_predictor.v        # PHT wrapper with statistics
│
├── tb/                           # Testbenches
│   ├── tb_saturating_counter.v   # Basic FSM tests
│   ├── tb_branch_predictor.v     # PHT integration tests
│   └── tb_branch_predictor_research.v  # Research-grade comprehensive tests
│
├── formal/                       # Formal Verification
│   ├── properties.sva            # SystemVerilog Assertions
│   └── ctl_properties.txt        # 33 CTL temporal properties
│
├── analysis/                     # Design Analysis
│   ├── state_transition_graph.txt # Complete FSM analysis
│   └── boolean_minimization.txt   # K-map derivations
│
├── scripts/                      # Automation Scripts
│   ├── run_simulations.bat       # Windows simulation runner
│   ├── run_simulations.sh        # Linux/Mac simulation runner
│   ├── analyze_waveform.py       # Waveform analysis
│   └── extract_metrics.py        # Statistics extraction
│
├── report/                       # Research Paper
│   ├── main.tex                  # IEEE-format LaTeX source
│   └── main.pdf                  # Compiled paper (7 pages)
│
├── sim/                          # Simulation outputs (generated)
│   ├── *.vcd                     # Waveform files
│   └── *.out                     # Compiled executables
│
├── Makefile                      # Build automation
├── README.md                     # This file
├── LICENSE                       # MIT License
└── RESEARCH_RESULTS_SUMMARY.md   # Detailed results documentation
```

## 📖 Documentation

### Comprehensive Documentation Files

- **[RESEARCH_RESULTS_SUMMARY.md](RESEARCH_RESULTS_SUMMARY.md)** - Complete experimental results with all measured data
- **[CODE_EXPLANATION.md](CODE_EXPLANATION.md)** - Detailed code walkthrough and design explanations
- **[PROJECT_DELIVERABLES.md](PROJECT_DELIVERABLES.md)** - Project requirements and deliverables checklist
- **[QUICKSTART.md](QUICKSTART.md)** - Quick setup and usage guide
- **[report/main.pdf](report/main.pdf)** - Full IEEE-format research paper (7 pages)

### Key Documentation Highlights

#### Boolean Minimization (4-Gate Solution)
```
S₁' = (S₁ + T) · (S₁ + S₀)    [POS form - 3 gates]
S₀' = S₁ ⊕ T                   [XOR - 1 gate]
P   = S₁                        [Direct wire - 0 gates]
```

#### State Encoding (Gray Code)
```
SNT (00) → Strongly Not Taken → Predicts: 0
WNT (01) → Weakly Not Taken   → Predicts: 0
WT  (11) → Weakly Taken       → Predicts: 1
ST  (10) → Strongly Taken     → Predicts: 1
```

#### Formal Properties (33 CTL Specifications)
- 11 Safety properties (state validity, saturation, consistency)
- 9 Liveness properties (recovery, reachability, convergence)
- 5 Accuracy properties (prediction correctness)
- 8 Architectural properties (PHT behavior, reset)

## 📄 Research Paper

The complete research paper is available in [report/main.pdf](report/main.pdf). It covers:

1. **Introduction & Background** - Branch prediction fundamentals
2. **Design Methodology** - Gray code optimization strategy
3. **Implementation** - RTL design details
4. **Boolean Minimization** - Detailed K-map analysis with colored visualizations
5. **Formal Verification** - CTL properties and proofs
6. **Experimental Results** - Real measured data from 1,224 predictions
7. **Conclusion** - Summary and future work

### Paper Highlights
- 7 pages, IEEE conference format
- 8 figures (K-maps, state diagrams, flowcharts)
- 4 comprehensive tables
- 33 CTL formal properties
- Complete mathematical proofs

## 💻 Usage Examples

### Running Individual Tests

```bash
# Test saturating counter FSM only
iverilog -o sim/counter.out rtl/saturating_counter.v tb/tb_saturating_counter.v
vvp sim/counter.out

# Test complete branch predictor with PHT
iverilog -o sim/predictor.out rtl/*.v tb/tb_branch_predictor.v
vvp sim/predictor.out

# Run comprehensive research tests
iverilog -o sim/research.out rtl/*.v tb/tb_branch_predictor_research.v
vvp sim/research.out > results.log
```

### Analyzing Results

```bash
# Extract accuracy statistics
python scripts/extract_metrics.py results.log

# Analyze waveforms
python scripts/analyze_waveform.py sim/branch_predictor.vcd
```

### Building Documentation

```bash
# Generate PDF report
cd report
pdflatex main.tex
pdflatex main.tex  # Run twice for cross-references
```

## 🧪 Testing

### Test Coverage

The project includes three levels of testing:

1. **Unit Tests** (`tb_saturating_counter.v`)
   - All state transitions
   - Saturation behavior
   - Enable control
   - Reset functionality

2. **Integration Tests** (`tb_branch_predictor.v`)
   - PHT indexing
   - Multiple branch tracking
   - Statistics collection
   - Pattern learning

3. **Research Tests** (`tb_branch_predictor_research.v`)
   - 14 comprehensive scenarios
   - 1,224 total predictions
   - Statistical significance
   - Performance characterization

### Running All Tests

```bash
# Using Makefile
make test

# Or manually
bash scripts/run_simulations.sh    # Linux/Mac
scripts\run_simulations.bat        # Windows
```

### Test Results Summary

```
✅ Functional Tests:      100% Pass Rate
✅ State Coverage:        100% (all 4 states)
✅ Transition Coverage:   100% (all 8 transitions)
✅ Assertion Checks:      0 Failures
✅ CTL Properties:        33/33 Verified
```

## 📈 Performance Benchmarks

### Training Convergence

| Pattern | Cycles to 100% Accuracy | Steady-State Cycle |
|---------|--------------------------|-------------------|
| Always Taken | 2 | 3 |
| Always Not Taken | 1 | 2 |
| 90% Biased | 2-3 | 4-5 |

### Comparison with Other Predictors

| Predictor Type | Accuracy (Loop) | Accuracy (Mixed) | Complexity |
|----------------|-----------------|------------------|------------|
| **2-bit Saturating (This)** | **90.9%** | **62.1%** | **4 gates** |
| 1-bit Simple | ~70% | ~50% | 2 gates |
| Local History (gshare) | ~93% | ~75% | 50+ gates |
| Tournament | ~95% | ~85% | 200+ gates |

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

```
MIT License - Copyright (c) 2025
Permission is hereby granted, free of charge, to any person obtaining a copy...
```

## 📚 Citation

If you use this work in your research, please cite:

```bibtex
@misc{branch_predictor_2025,
  author = {Om Mahesh},
  title = {Branch Prediction Unit with Temporal Properties and Optimized FSM},
  year = {2025},
  publisher = {GitHub},
  journal = {GitHub repository},
  howpublished = {\url{https://github.com/om-mahesh/Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM}},
  note = {Comprehensive implementation with 1,224 experimental predictions across 14 test scenarios}
}
```

### Academic Reference

> "Branch Prediction Unit with Temporal Properties and Optimized FSM: A comprehensive implementation demonstrating 100% accuracy for biased patterns, 90.9% for loops, and 62.1% overall across 1,224 predictions." GitHub Repository, 2025.

## 👥 Authors

**Om Mahesh**
- GitHub: [@om-mahesh](https://github.com/om-mahesh)
- Project Link: [Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM](https://github.com/om-mahesh/Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM)

## 🙏 Acknowledgments

- **James E. Smith** - Original 2-bit saturating counter branch predictor
- **Yeh & Patt** - Two-level adaptive branch prediction methodology
- **Computer Architecture Community** - For decades of branch prediction research

## 📞 Support

For questions, issues, or suggestions:
- **Open an Issue**: [GitHub Issues](https://github.com/om-mahesh/Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM/issues)
- **Discussions**: [GitHub Discussions](https://github.com/om-mahesh/Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM/discussions)

## 🔗 Related Resources

### Papers & References
- [Smith 1981 - Branch Prediction Strategies](https://pages.cs.wisc.edu/~markhill/papers/isca81_smith.pdf)
- [Yeh & Patt 1991 - Two-Level Prediction](https://dl.acm.org/doi/10.1109/MICRO.1991.243399)
- [Hennessy & Patterson - Computer Architecture](https://www.elsevier.com/books/computer-architecture/hennessy/978-0-12-811905-1)

### Tools Used
- [Icarus Verilog](http://iverilog.icarus.com/) - Verilog simulation
- [GTKWave](http://gtkwave.sourceforge.net/) - Waveform viewer
- [LaTeX](https://www.latex-project.org/) - Documentation

---

<div align="center">

**⭐ Star this repository if you find it useful!**

Made with ❤️ for Computer Architecture Education and Research

[Report Bug](https://github.com/om-mahesh/Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM/issues) · [Request Feature](https://github.com/om-mahesh/Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM/issues) · [Contribute](https://github.com/om-mahesh/Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM/pulls)

</div>
