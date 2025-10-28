# ============================================================================
# Makefile for Branch Predictor Project
# Author: RTL Design Project
# Description: Build and simulation automation
# ============================================================================

# Tool configuration
VERILOG_COMPILER = iverilog
SIMULATOR = vvp
VIEWER = gtkwave
LATEX = pdflatex
BIBTEX = bibtex

# Directories
RTL_DIR = rtl
TB_DIR = tb
SIM_DIR = sim
REPORT_DIR = report
FORMAL_DIR = formal
ANALYSIS_DIR = analysis

# Source files
RTL_SOURCES = $(RTL_DIR)/saturating_counter.v \
              $(RTL_DIR)/branch_predictor.v

TB_SOURCES = $(TB_DIR)/tb_saturating_counter.v \
             $(TB_DIR)/tb_branch_predictor.v

# Output files
VCD_FILES = $(SIM_DIR)/saturating_counter.vcd \
            $(SIM_DIR)/branch_predictor.vcd

EXECUTABLES = $(SIM_DIR)/tb_saturating_counter.out \
              $(SIM_DIR)/tb_branch_predictor.out

# Report
REPORT_PDF = $(REPORT_DIR)/main.pdf

# Default target
.PHONY: all
all: directories compile simulate report

# Create necessary directories
.PHONY: directories
directories:
	@echo "Creating directories..."
	@mkdir -p $(SIM_DIR)
	@mkdir -p $(REPORT_DIR)/build

# Compile all designs
.PHONY: compile
compile: compile_counter compile_predictor

# Compile saturating counter
.PHONY: compile_counter
compile_counter: directories
	@echo "Compiling saturating counter..."
	$(VERILOG_COMPILER) -o $(SIM_DIR)/tb_saturating_counter.out \
		$(RTL_DIR)/saturating_counter.v \
		$(TB_DIR)/tb_saturating_counter.v
	@echo "Compilation successful: tb_saturating_counter"

# Compile branch predictor
.PHONY: compile_predictor
compile_predictor: directories
	@echo "Compiling branch predictor..."
	$(VERILOG_COMPILER) -o $(SIM_DIR)/tb_branch_predictor.out \
		$(RTL_DIR)/saturating_counter.v \
		$(RTL_DIR)/branch_predictor.v \
		$(TB_DIR)/tb_branch_predictor.v
	@echo "Compilation successful: tb_branch_predictor"

# Run all simulations
.PHONY: simulate
simulate: sim_counter sim_predictor

# Simulate saturating counter
.PHONY: sim_counter
sim_counter: compile_counter
	@echo "Running saturating counter simulation..."
	cd $(SIM_DIR) && $(SIMULATOR) tb_saturating_counter.out
	@echo "Simulation complete: saturating_counter.vcd generated"

# Simulate branch predictor
.PHONY: sim_predictor
sim_predictor: compile_predictor
	@echo "Running branch predictor simulation..."
	cd $(SIM_DIR) && $(SIMULATOR) tb_branch_predictor.out
	@echo "Simulation complete: branch_predictor.vcd generated"

# View waveforms
.PHONY: view
view: view_counter

.PHONY: view_counter
view_counter:
	@echo "Opening waveform viewer for saturating counter..."
	$(VIEWER) $(SIM_DIR)/saturating_counter.vcd &

.PHONY: view_predictor
view_predictor:
	@echo "Opening waveform viewer for branch predictor..."
	$(VIEWER) $(SIM_DIR)/branch_predictor.vcd &

# Build report
.PHONY: report
report:
	@echo "Building LaTeX report..."
	@cd $(REPORT_DIR) && $(LATEX) -interaction=nonstopmode main.tex
	@cd $(REPORT_DIR) && $(LATEX) -interaction=nonstopmode main.tex
	@echo "Report generated: $(REPORT_PDF)"

# Clean build artifacts
.PHONY: clean
clean:
	@echo "Cleaning build artifacts..."
	rm -f $(SIM_DIR)/*.out
	rm -f $(SIM_DIR)/*.vcd
	rm -f $(REPORT_DIR)/*.aux
	rm -f $(REPORT_DIR)/*.log
	rm -f $(REPORT_DIR)/*.bbl
	rm -f $(REPORT_DIR)/*.blg
	rm -f $(REPORT_DIR)/*.toc
	rm -f $(REPORT_DIR)/*.out
	@echo "Clean complete"

# Deep clean (remove all generated files)
.PHONY: distclean
distclean: clean
	rm -f $(REPORT_PDF)
	rm -rf $(SIM_DIR)
	@echo "Deep clean complete"

# Run synthesis (requires synthesis tools)
.PHONY: synthesize
synthesize:
	@echo "Synthesis requires commercial tools (Synopsys, Cadence, etc.)"
	@echo "Please refer to your tool-specific synthesis scripts"

# Formal verification (requires formal tools)
.PHONY: formal
formal:
	@echo "Formal verification requires tools like JasperGold or VC Formal"
	@echo "SystemVerilog Assertions are available in: $(FORMAL_DIR)/properties.sva"

# Run lint check (requires verilator or similar)
.PHONY: lint
lint:
	@echo "Lint checking..."
	@command -v verilator >/dev/null 2>&1 && \
		verilator --lint-only -Wall $(RTL_SOURCES) || \
		echo "Verilator not found. Install for lint checking."

# Display project statistics
.PHONY: stats
stats:
	@echo "=== Project Statistics ==="
	@echo "RTL Source Files:"
	@wc -l $(RTL_SOURCES)
	@echo ""
	@echo "Testbench Files:"
	@wc -l $(TB_SOURCES)
	@echo ""
	@echo "Total Lines of Code:"
	@cat $(RTL_SOURCES) $(TB_SOURCES) | wc -l

# Help target
.PHONY: help
help:
	@echo "Branch Predictor Project - Makefile Targets"
	@echo "==========================================="
	@echo "all            - Compile, simulate, and build report (default)"
	@echo "directories    - Create necessary directories"
	@echo "compile        - Compile all designs"
	@echo "compile_counter - Compile saturating counter only"
	@echo "compile_predictor - Compile branch predictor only"
	@echo "simulate       - Run all simulations"
	@echo "sim_counter    - Simulate saturating counter"
	@echo "sim_predictor  - Simulate branch predictor"
	@echo "view           - View waveforms (counter)"
	@echo "view_counter   - View saturating counter waveform"
	@echo "view_predictor - View branch predictor waveform"
	@echo "report         - Build LaTeX report"
	@echo "clean          - Remove build artifacts"
	@echo "distclean      - Remove all generated files"
	@echo "lint           - Run lint checker (requires verilator)"
	@echo "stats          - Display project statistics"
	@echo "help           - Display this help message"
	@echo ""
	@echo "Example usage:"
	@echo "  make all              # Build everything"
	@echo "  make sim_counter      # Run counter simulation"
	@echo "  make view_counter     # View counter waveform"
	@echo "  make report           # Generate PDF report"

# Phony targets don't correspond to files
.PHONY: all directories compile compile_counter compile_predictor \
        simulate sim_counter sim_predictor view view_counter view_predictor \
        report clean distclean synthesize formal lint stats help

