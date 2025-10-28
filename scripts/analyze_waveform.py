#!/usr/bin/env python3
"""
Waveform Analyzer for Branch Predictor
Analyzes VCD files and generates statistics
"""

import re
import sys
from collections import defaultdict

def parse_vcd(filename):
    """Parse VCD file and extract signal values"""
    
    print(f"[*] Parsing VCD file: {filename}")
    
    try:
        with open(filename, 'r') as f:
            lines = f.readlines()
    except FileNotFoundError:
        print(f"[-] Error: File not found: {filename}")
        return None
    
    # Find signal definitions
    signals = {}
    signal_values = defaultdict(list)
    current_time = 0
    
    in_definitions = True
    
    for line in lines:
        line = line.strip()
        
        # Parse variable definitions
        if line.startswith('$var'):
            parts = line.split()
            if len(parts) >= 5:
                symbol = parts[3]
                name = parts[4]
                signals[symbol] = name
        
        # End of definitions
        elif line.startswith('$enddefinitions'):
            in_definitions = False
            print(f"[+] Found {len(signals)} signals")
        
        # Parse time stamps
        elif line.startswith('#') and not in_definitions:
            current_time = int(line[1:])
        
        # Parse value changes
        elif not in_definitions and line:
            if line[0] in '01xz':
                value = line[0]
                symbol = line[1:]
                if symbol in signals:
                    signal_values[signals[symbol]].append((current_time, value))
    
    return signal_values

def analyze_state_transitions(signal_values):
    """Analyze state transitions"""
    
    print("\n" + "="*60)
    print("STATE TRANSITION ANALYSIS")
    print("="*60)
    
    if 'counter_state' not in signal_values:
        print("[-] counter_state signal not found")
        return
    
    states = signal_values['counter_state']
    
    # State mapping
    state_map = {
        '00': 'SNT (Strongly Not Taken)',
        '01': 'WNT (Weakly Not Taken)',
        '11': 'WT  (Weakly Taken)',
        '10': 'ST  (Strongly Taken)'
    }
    
    # Count state occurrences
    state_count = defaultdict(int)
    transition_count = defaultdict(int)
    
    prev_state = None
    for time, state in states:
        # Convert to binary string (may need adjustment based on VCD format)
        state_count[state] += 1
        
        if prev_state is not None and prev_state != state:
            transition = f"{prev_state} -> {state}"
            transition_count[transition] += 1
        
        prev_state = state
    
    print("\nState Occupancy:")
    for state, count in sorted(state_count.items()):
        state_name = state_map.get(state, f"Unknown ({state})")
        print(f"  {state_name:30s} : {count:4d} cycles")
    
    print("\nState Transitions:")
    for transition, count in sorted(transition_count.items()):
        print(f"  {transition:15s} : {count:4d} times")

def analyze_prediction_accuracy(signal_values):
    """Analyze prediction accuracy"""
    
    print("\n" + "="*60)
    print("PREDICTION ACCURACY ANALYSIS")
    print("="*60)
    
    # Check if required signals exist
    required = ['prediction', 'actual_outcome']
    missing = [s for s in required if s not in signal_values]
    
    if missing:
        print(f"[-] Missing signals: {', '.join(missing)}")
        return
    
    predictions = signal_values['prediction']
    outcomes = signal_values['actual_outcome']
    
    # Align predictions and outcomes by time
    correct = 0
    incorrect = 0
    total = 0
    
    pred_dict = dict(predictions)
    outcome_dict = dict(outcomes)
    
    # Get common time points
    times = sorted(set(pred_dict.keys()) & set(outcome_dict.keys()))
    
    for time in times:
        pred = pred_dict[time]
        outcome = outcome_dict[time]
        
        if pred == outcome:
            correct += 1
        else:
            incorrect += 1
        total += 1
    
    if total > 0:
        accuracy = (correct / total) * 100
        print(f"\nTotal Predictions:    {total}")
        print(f"Correct Predictions:  {correct}")
        print(f"Incorrect Predictions:{incorrect}")
        print(f"Accuracy:             {accuracy:.2f}%")
    else:
        print("[-] No valid prediction data found")

def analyze_timing(signal_values):
    """Analyze timing characteristics"""
    
    print("\n" + "="*60)
    print("TIMING ANALYSIS")
    print("="*60)
    
    # Find clock signal
    clk_signals = [s for s in signal_values.keys() if 'clk' in s.lower()]
    
    if not clk_signals:
        print("[-] Clock signal not found")
        return
    
    clk_signal = clk_signals[0]
    clk_edges = signal_values[clk_signal]
    
    # Count clock cycles
    rising_edges = [t for t, v in clk_edges if v == '1']
    
    if len(rising_edges) > 1:
        clock_period = rising_edges[1] - rising_edges[0]
        total_cycles = len(rising_edges)
        total_time = rising_edges[-1] - rising_edges[0]
        
        print(f"\nClock Period:         {clock_period} time units")
        print(f"Total Clock Cycles:   {total_cycles}")
        print(f"Total Simulation Time:{total_time} time units")
    else:
        print("[-] Insufficient clock data")

def generate_summary(signal_values):
    """Generate overall summary"""
    
    print("\n" + "="*60)
    print("SIMULATION SUMMARY")
    print("="*60)
    
    print(f"\nTotal Signals Captured: {len(signal_values)}")
    print("\nSignal List:")
    for signal in sorted(signal_values.keys()):
        transitions = len(signal_values[signal])
        print(f"  {signal:25s} : {transitions:4d} transitions")

def main():
    """Main function"""
    
    if len(sys.argv) < 2:
        print("Usage: python analyze_waveform.py <vcd_file>")
        print("\nExample:")
        print("  python analyze_waveform.py sim/saturating_counter.vcd")
        sys.exit(1)
    
    vcd_file = sys.argv[1]
    
    print("="*60)
    print("Branch Predictor Waveform Analyzer")
    print("="*60)
    
    # Parse VCD file
    signal_values = parse_vcd(vcd_file)
    
    if signal_values is None:
        sys.exit(1)
    
    # Perform analyses
    analyze_state_transitions(signal_values)
    analyze_prediction_accuracy(signal_values)
    analyze_timing(signal_values)
    generate_summary(signal_values)
    
    print("\n" + "="*60)
    print("[*] Analysis Complete!")
    print("="*60)

if __name__ == "__main__":
    main()

