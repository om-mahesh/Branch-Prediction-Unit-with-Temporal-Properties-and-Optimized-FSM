# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-10-28

### Added
- Complete 2-bit saturating counter FSM implementation
- Pattern History Table (PHT) with 256 entries
- Gray code state encoding optimization
- Boolean minimization achieving 4-gate implementation
- Research-grade testbench with 14 test scenarios
- Comprehensive documentation (7-page IEEE paper)
- 33 CTL formal verification properties
- SystemVerilog Assertions for runtime verification
- Real experimental results from 1,224 predictions
- Complete state transition analysis
- Karnaugh map derivations with colored visualizations
- Python analysis scripts for metrics extraction
- Makefile for automated build and simulation
- Professional README with badges and documentation
- CONTRIBUTING.md guidelines
- MIT License

### Performance Metrics (Measured)
- 100.0% accuracy for fully biased patterns
- 90.9% accuracy for loop patterns (10:1 ratio)
- 89.7% accuracy for 90% biased branches
- 81.4% accuracy for 80% biased branches
- 62.1% overall accuracy across mixed workloads
- 2-3 cycle training convergence
- 3 cycle maximum recovery time

### Documentation
- Complete RTL code documentation
- Research paper with experimental validation
- Code explanation guide
- Quick start guide
- Project deliverables checklist
- Results summary with all measurements

### Testing
- Unit tests for saturating counter FSM
- Integration tests for branch predictor with PHT
- Research testbench with statistical validation
- 100% state and transition coverage
- Zero assertion failures

## [Unreleased]

### Planned Features
- Gshare predictor implementation
- Tournament predictor comparison
- Neural branch predictor exploration
- Integration with BTB and RAS
- Synthesis scripts for FPGA/ASIC
- Power analysis with real tools
- Additional test patterns

---

## Version History

### Version Numbering
- **Major.Minor.Patch** (e.g., 1.0.0)
- **Major**: Incompatible API/architecture changes
- **Minor**: New features, backward compatible
- **Patch**: Bug fixes, documentation updates

### Release Tags
- `v1.0.0` - Initial public release (October 28, 2025)

---

For detailed commit history, see: [GitHub Commits](https://github.com/om-mahesh/Branch-Prediction-Unit-with-Temporal-Properties-and-Optimized-FSM/commits/main)

