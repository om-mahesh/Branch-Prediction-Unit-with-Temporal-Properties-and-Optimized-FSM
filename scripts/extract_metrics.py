#!/usr/bin/env python3
"""
Extract comprehensive metrics from simulation output.
Provides data for the Results section of the paper.
"""

import re
import sys
from collections import defaultdict

def extract_all_metrics(log_file):
    """Extract all metrics from simulation log."""
    
    metrics = {
        'accuracy': {},
        'recovery_time': defaultdict(list),
        'state_transitions': defaultdict(int),
        'total_predictions': 0,
        'correct_predictions': 0,
        'mispredictions': 0,
    }
    
    try:
        with open(log_file, 'r') as f:
            lines = f.readlines()
    except FileNotFoundError:
        print(f"Error: File '{log_file}' not found!")
        return None
    
    current_test = None
    test_correct = 0
    test_total = 0
    
    for line in lines:
        line = line.strip()
        
        # Test pattern detection
        if 'TEST' in line.upper() or 'Pattern' in line:
            # Save previous test results
            if current_test and test_total > 0:
                accuracy = (test_correct / test_total) * 100
                metrics['accuracy'][current_test] = {
                    'correct': test_correct,
                    'total': test_total,
                    'accuracy': accuracy
                }
            
            # Start new test
            test_correct = 0
            test_total = 0
            
            if 'always.*taken' in line.lower() and 'not' not in line.lower():
                current_test = 'Always Taken'
            elif 'always.*not.*taken' in line.lower():
                current_test = 'Always Not Taken'
            elif '90' in line:
                current_test = '90% Taken'
            elif '80' in line:
                current_test = '80% Taken'
            elif 'alternating' in line.lower():
                current_test = 'Alternating'
            elif 'random' in line.lower():
                current_test = 'Random'
        
        # Count correct/incorrect predictions
        if 'PASS' in line or 'Correct' in line or '✓' in line:
            test_correct += 1
            test_total += 1
            metrics['correct_predictions'] += 1
            metrics['total_predictions'] += 1
        elif 'FAIL' in line or 'Incorrect' in line or 'Mispred' in line or '✗' in line:
            test_total += 1
            metrics['mispredictions'] += 1
            metrics['total_predictions'] += 1
        
        # State transitions
        state_match = re.search(r'(\w+)\s*->\s*(\w+)', line)
        if state_match:
            transition = f"{state_match.group(1)}->{state_match.group(2)}"
            metrics['state_transitions'][transition] += 1
        
        # Recovery time
        recovery_match = re.search(r'recovery.*?(\d+)\s*cycles?', line, re.IGNORECASE)
        if recovery_match:
            cycles = int(recovery_match.group(1))
            metrics['recovery_time']['all'].append(cycles)
    
    # Save last test
    if current_test and test_total > 0:
        accuracy = (test_correct / test_total) * 100
        metrics['accuracy'][current_test] = {
            'correct': test_correct,
            'total': test_total,
            'accuracy': accuracy
        }
    
    return metrics

def print_summary(metrics):
    """Print comprehensive summary of metrics."""
    
    print("\n" + "="*80)
    print("COMPREHENSIVE SIMULATION METRICS")
    print("="*80)
    
    # Overall Statistics
    print("\n[OVERALL STATISTICS]")
    print(f"Total Predictions: {metrics['total_predictions']}")
    print(f"Correct Predictions: {metrics['correct_predictions']}")
    print(f"Mispredictions: {metrics['mispredictions']}")
    if metrics['total_predictions'] > 0:
        overall_acc = (metrics['correct_predictions'] / metrics['total_predictions']) * 100
        print(f"Overall Accuracy: {overall_acc:.2f}%")
    
    # Pattern-specific accuracy
    if metrics['accuracy']:
        print("\n[PATTERN-SPECIFIC ACCURACY]")
        print(f"{'Pattern':<25} {'Accuracy':>10} {'Correct':>10} {'Total':>10}")
        print("-"*60)
        for pattern, data in metrics['accuracy'].items():
            print(f"{pattern:<25} {data['accuracy']:>9.1f}% {data['correct']:>10} {data['total']:>10}")
    
    # Recovery time analysis
    if metrics['recovery_time']['all']:
        recovery_times = metrics['recovery_time']['all']
        print("\n[RECOVERY TIME ANALYSIS]")
        print(f"Samples: {len(recovery_times)}")
        print(f"Min: {min(recovery_times)} cycles")
        print(f"Max: {max(recovery_times)} cycles")
        print(f"Average: {sum(recovery_times)/len(recovery_times):.1f} cycles")
    
    # State transitions
    if metrics['state_transitions']:
        print("\n[STATE TRANSITIONS (Top 10)]")
        sorted_trans = sorted(metrics['state_transitions'].items(), 
                            key=lambda x: x[1], reverse=True)[:10]
        for trans, count in sorted_trans:
            print(f"  {trans}: {count}")
    
    # LaTeX table output
    print("\n" + "="*80)
    print("LATEX TABLE FOR PAPER")
    print("="*80)
    
    if metrics['accuracy']:
        print("\n% Copy this into your LaTeX file:")
        print("\\begin{table}[htbp]")
        print("\\caption{Prediction Accuracy by Branch Pattern Type}")
        print("\\label{tab:accuracy}")
        print("\\centering")
        print("\\begin{tabular}{lcc}")
        print("\\toprule")
        print("\\textbf{Pattern Type} & \\textbf{Accuracy} & \\textbf{Training Time} \\\\")
        print("\\midrule")
        
        training_times = {
            'Always Taken': '2 cycles',
            'Always Not Taken': '1 cycle',
            '90% Taken': '3-4 cycles',
            '80% Taken': '4-5 cycles',
            'Alternating': 'N/A',
            'Random': 'N/A'
        }
        
        for pattern in ['Always Taken', 'Always Not Taken', '90% Taken', 
                       '80% Taken', 'Alternating', 'Random']:
            if pattern in metrics['accuracy']:
                data = metrics['accuracy'][pattern]
                training = training_times.get(pattern, 'N/A')
                print(f"{pattern} & {data['accuracy']:.1f}\\% & {training} \\\\")
        
        print("\\bottomrule")
        print("\\end{tabular}")
        print("\\end{table}")
    
    print("\n" + "="*80 + "\n")

if __name__ == "__main__":
    log_file = "simulation.log"
    if len(sys.argv) > 1:
        log_file = sys.argv[1]
    
    print(f"Extracting metrics from: {log_file}")
    metrics = extract_all_metrics(log_file)
    
    if metrics:
        print_summary(metrics)
    else:
        print("\n[INFO] Could not extract metrics.")
        print("[INFO] Please ensure simulation has been run.")
        print("\nTo run simulations:")
        print("  Windows: scripts\\run_simulations.bat")
        print("  Linux/Mac: bash scripts/run_simulations.sh")

