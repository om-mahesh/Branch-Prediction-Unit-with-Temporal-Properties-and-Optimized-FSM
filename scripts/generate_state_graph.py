#!/usr/bin/env python3
"""
State Transition Graph Generator for Branch Predictor
Generates visual representations of the FSM using Graphviz
"""

import os
import sys

def generate_dot_file():
    """Generate DOT file for state transition graph"""
    dot_content = """
digraph saturating_counter {
    // Graph properties
    rankdir=LR;
    bgcolor="white";
    fontname="Arial";
    fontsize=14;
    label="2-bit Saturating Counter State Transition Diagram";
    labelloc="t";
    
    // Node styling
    node [
        shape=circle,
        style="filled,bold",
        fontname="Arial",
        fontsize=12,
        fontcolor=black,
        width=1.2,
        fixedsize=true
    ];
    
    // Edge styling
    edge [
        fontname="Arial",
        fontsize=10,
        fontcolor=black
    ];
    
    // Define states with colors
    SNT [
        label="SNT\\n(00)\\nP=0",
        fillcolor="#FF6B6B",
        xlabel="Strongly\\nNot Taken"
    ];
    
    WNT [
        label="WNT\\n(01)\\nP=0",
        fillcolor="#FFE66D",
        xlabel="Weakly\\nNot Taken"
    ];
    
    WT [
        label="WT\\n(11)\\nP=1",
        fillcolor="#95E1D3",
        xlabel="Weakly\\nTaken"
    ];
    
    ST [
        label="ST\\n(10)\\nP=1",
        fillcolor="#4ECDC4",
        xlabel="Strongly\\nTaken"
    ];
    
    // Initial state indicator
    node [shape=point, width=0.3, fillcolor=black];
    qi [label=""];
    
    // Transitions
    qi -> WNT [label="reset", color=red, penwidth=2];
    
    SNT -> SNT [label="!T (0)", color="#D63447", penwidth=2];
    SNT -> WNT [label="T (1)", color="#1B9CFC"];
    
    WNT -> SNT [label="!T (0)", color="#D63447"];
    WNT -> WT  [label="T (1)", color="#1B9CFC", penwidth=2];
    
    WT -> WNT [label="!T (0)", color="#D63447"];
    WT -> ST  [label="T (1)", color="#1B9CFC", penwidth=2];
    
    ST -> WT  [label="!T (0)", color="#D63447"];
    ST -> ST  [label="T (1)", color="#1B9CFC", penwidth=2];
}
"""
    
    with open('state_transition_graph.dot', 'w') as f:
        f.write(dot_content)
    
    print("[+] Generated state_transition_graph.dot")

def generate_transition_matrix():
    """Generate transition matrix visualization"""
    
    dot_content = """
digraph transition_matrix {
    // Graph properties
    rankdir=TB;
    bgcolor="white";
    fontname="Arial";
    label="State Transition Matrix";
    labelloc="t";
    
    // Create matrix-like structure
    node [shape=plaintext, fontname="Courier"];
    
    matrix [label=<
        <TABLE BORDER="1" CELLBORDER="1" CELLSPACING="0" CELLPADDING="10">
        <TR>
            <TD BGCOLOR="lightgray"><B>From \\ To</B></TD>
            <TD BGCOLOR="lightgray"><B>SNT (00)</B></TD>
            <TD BGCOLOR="lightgray"><B>WNT (01)</B></TD>
            <TD BGCOLOR="lightgray"><B>WT (11)</B></TD>
            <TD BGCOLOR="lightgray"><B>ST (10)</B></TD>
        </TR>
        <TR>
            <TD BGCOLOR="lightgray"><B>SNT (00)</B></TD>
            <TD BGCOLOR="#FF6B6B">!T</TD>
            <TD BGCOLOR="#95E1D3">T</TD>
            <TD BGCOLOR="lightgray">-</TD>
            <TD BGCOLOR="lightgray">-</TD>
        </TR>
        <TR>
            <TD BGCOLOR="lightgray"><B>WNT (01)</B></TD>
            <TD BGCOLOR="#FF6B6B">!T</TD>
            <TD BGCOLOR="lightgray">-</TD>
            <TD BGCOLOR="#95E1D3">T</TD>
            <TD BGCOLOR="lightgray">-</TD>
        </TR>
        <TR>
            <TD BGCOLOR="lightgray"><B>WT (11)</B></TD>
            <TD BGCOLOR="lightgray">-</TD>
            <TD BGCOLOR="#FF6B6B">!T</TD>
            <TD BGCOLOR="lightgray">-</TD>
            <TD BGCOLOR="#95E1D3">T</TD>
        </TR>
        <TR>
            <TD BGCOLOR="lightgray"><B>ST (10)</B></TD>
            <TD BGCOLOR="lightgray">-</TD>
            <TD BGCOLOR="lightgray">-</TD>
            <TD BGCOLOR="#FF6B6B">!T</TD>
            <TD BGCOLOR="#95E1D3">T</TD>
        </TR>
        </TABLE>
    >];
}
"""
    
    with open('transition_matrix.dot', 'w') as f:
        f.write(dot_content)
    
    print("[+] Generated transition_matrix.dot")

def generate_reachability_matrix():
    """Generate reachability matrix"""
    
    dot_content = """
digraph reachability {
    // Graph properties
    rankdir=TB;
    bgcolor="white";
    fontname="Arial";
    label="Minimum Path Lengths (Reachability Matrix)";
    labelloc="t";
    
    node [shape=plaintext, fontname="Courier"];
    
    matrix [label=<
        <TABLE BORDER="1" CELLBORDER="1" CELLSPACING="0" CELLPADDING="10">
        <TR>
            <TD BGCOLOR="lightgray"><B>To \\ From</B></TD>
            <TD BGCOLOR="lightgray"><B>SNT</B></TD>
            <TD BGCOLOR="lightgray"><B>WNT</B></TD>
            <TD BGCOLOR="lightgray"><B>WT</B></TD>
            <TD BGCOLOR="lightgray"><B>ST</B></TD>
        </TR>
        <TR>
            <TD BGCOLOR="lightgray"><B>SNT</B></TD>
            <TD BGCOLOR="#90EE90">0</TD>
            <TD BGCOLOR="#FFE66D">1</TD>
            <TD BGCOLOR="#FFA07A">2</TD>
            <TD BGCOLOR="#FF6B6B">3</TD>
        </TR>
        <TR>
            <TD BGCOLOR="lightgray"><B>WNT</B></TD>
            <TD BGCOLOR="#FFE66D">1</TD>
            <TD BGCOLOR="#90EE90">0</TD>
            <TD BGCOLOR="#FFE66D">1</TD>
            <TD BGCOLOR="#FFA07A">2</TD>
        </TR>
        <TR>
            <TD BGCOLOR="lightgray"><B>WT</B></TD>
            <TD BGCOLOR="#FFA07A">2</TD>
            <TD BGCOLOR="#FFE66D">1</TD>
            <TD BGCOLOR="#90EE90">0</TD>
            <TD BGCOLOR="#FFE66D">1</TD>
        </TR>
        <TR>
            <TD BGCOLOR="lightgray"><B>ST</B></TD>
            <TD BGCOLOR="#FF6B6B">3</TD>
            <TD BGCOLOR="#FFA07A">2</TD>
            <TD BGCOLOR="#FFE66D">1</TD>
            <TD BGCOLOR="#90EE90">0</TD>
        </TR>
        </TABLE>
    >];
}
"""
    
    with open('reachability_matrix.dot', 'w') as f:
        f.write(dot_content)
    
    print("[+] Generated reachability_matrix.dot")

def compile_graphs():
    """Compile DOT files to PNG using Graphviz"""
    
    dot_files = [
        'state_transition_graph.dot',
        'transition_matrix.dot',
        'reachability_matrix.dot'
    ]
    
    print("\n[*] Compiling graphs to PNG...")
    
    for dot_file in dot_files:
        if os.path.exists(dot_file):
            png_file = dot_file.replace('.dot', '.png')
            cmd = f'dot -Tpng {dot_file} -o {png_file}'
            ret = os.system(cmd)
            
            if ret == 0:
                print(f"[+] Generated {png_file}")
            else:
                print(f"[-] Failed to generate {png_file}")
                print(f"    Make sure Graphviz is installed: apt install graphviz")
        else:
            print(f"[-] File not found: {dot_file}")

def print_statistics():
    """Print FSM statistics"""
    
    print("\n" + "="*60)
    print("STATE MACHINE STATISTICS")
    print("="*60)
    print(f"Total States:              4")
    print(f"Total Transitions:         8")
    print(f"Self-loops:                2 (SNT, ST)")
    print(f"State Encoding:            Gray Code")
    print(f"Strongly Connected:        Yes")
    print(f"Maximum Path Length:       3")
    print(f"Average Path Length:       1.5")
    print(f"Cyclomatic Complexity:     6")
    print("="*60)

def main():
    """Main function"""
    
    print("="*60)
    print("Branch Predictor State Graph Generator")
    print("="*60)
    
    # Generate DOT files
    generate_dot_file()
    generate_transition_matrix()
    generate_reachability_matrix()
    
    # Try to compile to PNG
    compile_graphs()
    
    # Print statistics
    print_statistics()
    
    print("\n[*] Done! DOT files can be visualized at: https://dreampuf.github.io/GraphvizOnline/")
    print("[*] Or install Graphviz locally: sudo apt install graphviz")

if __name__ == "__main__":
    main()

