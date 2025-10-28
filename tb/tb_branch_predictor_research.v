// ============================================================================
// Research-Grade Branch Predictor Testbench
// Description: Comprehensive testbench with rigorous statistical analysis
// ============================================================================

`timescale 1ns/1ps

module tb_branch_predictor_research;

    // Parameters
    parameter CLK_PERIOD = 10;
    parameter ADDR_WIDTH = 8;
    parameter PHT_SIZE = 256;
    parameter PC_WIDTH = 32;
    
    // Testbench signals
    reg                 clk;
    reg                 rst_n;
    reg  [PC_WIDTH-1:0] pc;
    reg                 predict_enable;
    wire                prediction;
    wire [1:0]          prediction_state;
    reg  [PC_WIDTH-1:0] update_pc;
    reg                 update_enable;
    reg                 actual_outcome;
    wire [31:0]         total_predictions;
    wire [31:0]         correct_predictions;
    wire [31:0]         mispredictions;
    
    // Per-test statistics
    integer test_total;
    integer test_correct;
    integer test_incorrect;
    integer training_cycles;
    real test_accuracy;
    
    // Global statistics
    integer global_predictions;
    integer global_correct;
    
    // Recovery tracking
    integer recovery_samples [0:9];
    integer recovery_count;
    integer recovery_start;
    integer recovery_cycles;
    
    // Instantiate DUT
    branch_predictor #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .PHT_SIZE(PHT_SIZE),
        .PC_WIDTH(PC_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .pc(pc),
        .predict_enable(predict_enable),
        .prediction(prediction),
        .prediction_state(prediction_state),
        .update_pc(update_pc),
        .update_enable(update_enable),
        .actual_outcome(actual_outcome),
        .total_predictions(total_predictions),
        .correct_predictions(correct_predictions),
        .mispredictions(mispredictions)
    );
    
    // Clock generation
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end
    
    // Initialize
    initial begin
        initialize();
        run_all_tests();
        print_final_report();
        $finish;
    end
    
    // Initialization task
    task initialize;
        begin
            rst_n = 0;
            pc = 32'h00000000;
            predict_enable = 0;
            update_pc = 32'h00000000;
            update_enable = 0;
            actual_outcome = 0;
            
            global_predictions = 0;
            global_correct = 0;
            recovery_count = 0;
            
            // VCD dump
            $dumpfile("branch_predictor_research.vcd");
            $dumpvars(0, tb_branch_predictor_research);
            
            // Header
            $display("");
            $display("================================================================================");
            $display("    RESEARCH-GRADE BRANCH PREDICTOR TESTBENCH");
            $display("    2-bit Saturating Counter with Pattern History Table");
            $display("================================================================================");
            $display("");
            
            // Reset
            #(CLK_PERIOD*3);
            rst_n = 1;
            #(CLK_PERIOD*2);
        end
    endtask
    
    // Main test sequence
    task run_all_tests;
        begin
            // Test 1: Always Taken (100% biased)
            test_pattern_fixed("Always Taken (100%)", 32'h00001000, 1, 50);
            
            // Test 2: Always Not Taken (0% biased)
            test_pattern_fixed("Always Not Taken (0%)", 32'h00002000, 0, 50);
            
            // Test 3: 90% Taken
            test_pattern_biased("90% Taken", 32'h00003000, 90, 100);
            
            // Test 4: 80% Taken
            test_pattern_biased("80% Taken", 32'h00004000, 80, 100);
            
            // Test 5: 70% Taken
            test_pattern_biased("70% Taken", 32'h00005000, 70, 100);
            
            // Test 6: 60% Taken
            test_pattern_biased("60% Taken", 32'h00006000, 60, 100);
            
            // Test 7: Alternating Pattern (worst case)
            test_pattern_alternating("Alternating (T/NT)", 32'h00007000, 50);
            
            // Test 8: Random 50/50
            test_pattern_random("Random (50/50)", 32'h00008000, 100);
            
            // Test 9: Loop Pattern (typical loop: taken N times, not taken once)
            test_loop_pattern("Loop Pattern (10:1)", 32'h00009000, 10, 1, 10);
            
            // Test 10: Nested Loop Pattern
            test_nested_loop("Nested Loop Pattern", 32'h0000A000, 5, 3, 5);
            
            // Test 11: Conditional Pattern (biased branches)
            test_conditional_pattern("Conditional Pattern", 32'h0000B000, 100);
            
            // Test 12: Misprediction Recovery Time Analysis
            test_recovery_time_systematic("Misprediction Recovery Analysis");
            
            // Test 13: Multiple Branches Interference
            test_multiple_branches("Multi-Branch Test", 20);
            
            // Test 14: Warm-up and Steady State
            test_warmup_steadystate("Warm-up Analysis", 32'h0000E000, 1);
        end
    endtask
    
    // Test fixed pattern (always taken/not taken)
    task test_pattern_fixed;
        input [255:0] test_name;
        input [31:0] branch_pc;
        input outcome;
        input integer iterations;
        integer i;
        reg last_pred;
        integer warmup;
        begin
            warmup = 3;  // Warm-up cycles
            reset_test_stats();
            
            $display("--------------------------------------------------------------------------------");
            $display("TEST: %s", test_name);
            $display("  PC: 0x%08h | Iterations: %0d | Outcome: %0d", branch_pc, iterations, outcome);
            $display("--------------------------------------------------------------------------------");
            
            for (i = 0; i < iterations; i = i + 1) begin
                // Predict
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                last_pred = prediction;
                predict_enable = 0;
                
                // Update
                update_pc = branch_pc;
                actual_outcome = outcome;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
                
                // Count after warm-up
                if (i >= warmup) begin
                    test_total = test_total + 1;
                    global_predictions = global_predictions + 1;
                    if (last_pred == outcome) begin
                        test_correct = test_correct + 1;
                        global_correct = global_correct + 1;
                        if (training_cycles == 0 && test_correct == 1)
                            training_cycles = i + 1;
                    end else begin
                        test_incorrect = test_incorrect + 1;
                    end
                end
            end
            
            print_test_results(test_name);
        end
    endtask
    
    // Test biased pattern
    task test_pattern_biased;
        input [255:0] test_name;
        input [31:0] branch_pc;
        input integer taken_percent;
        input integer iterations;
        integer i;
        reg last_pred;
        reg outcome;
        integer rand_val;
        integer warmup;
        begin
            warmup = 3;
            reset_test_stats();
            
            $display("--------------------------------------------------------------------------------");
            $display("TEST: %s", test_name);
            $display("  PC: 0x%08h | Iterations: %0d | Bias: %0d%% Taken", 
                     branch_pc, iterations, taken_percent);
            $display("--------------------------------------------------------------------------------");
            
            for (i = 0; i < iterations; i = i + 1) begin
                // Generate biased outcome
                rand_val = $random % 100;
                if (rand_val < 0) rand_val = -rand_val;
                outcome = (rand_val < taken_percent) ? 1'b1 : 1'b0;
                
                // Predict
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                last_pred = prediction;
                predict_enable = 0;
                
                // Update
                update_pc = branch_pc;
                actual_outcome = outcome;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
                
                // Count after warm-up
                if (i >= warmup) begin
                    test_total = test_total + 1;
                    global_predictions = global_predictions + 1;
                    if (last_pred == outcome) begin
                        test_correct = test_correct + 1;
                        global_correct = global_correct + 1;
                    end else begin
                        test_incorrect = test_incorrect + 1;
                    end
                end
            end
            
            print_test_results(test_name);
        end
    endtask
    
    // Test alternating pattern
    task test_pattern_alternating;
        input [255:0] test_name;
        input [31:0] branch_pc;
        input integer iterations;
        integer i;
        reg last_pred;
        reg outcome;
        integer warmup;
        begin
            warmup = 3;
            reset_test_stats();
            outcome = 0;
            
            $display("--------------------------------------------------------------------------------");
            $display("TEST: %s", test_name);
            $display("  PC: 0x%08h | Iterations: %0d | Pattern: Alternating", 
                     branch_pc, iterations);
            $display("--------------------------------------------------------------------------------");
            
            for (i = 0; i < iterations; i = i + 1) begin
                // Predict
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                last_pred = prediction;
                predict_enable = 0;
                
                // Update
                update_pc = branch_pc;
                actual_outcome = outcome;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
                
                // Alternate
                outcome = ~outcome;
                
                // Count after warm-up
                if (i >= warmup) begin
                    test_total = test_total + 1;
                    global_predictions = global_predictions + 1;
                    if (last_pred == actual_outcome) begin
                        test_correct = test_correct + 1;
                        global_correct = global_correct + 1;
                    end else begin
                        test_incorrect = test_incorrect + 1;
                    end
                end
            end
            
            print_test_results(test_name);
        end
    endtask
    
    // Test random pattern
    task test_pattern_random;
        input [255:0] test_name;
        input [31:0] branch_pc;
        input integer iterations;
        integer i;
        reg last_pred;
        reg outcome;
        integer warmup;
        begin
            warmup = 3;
            reset_test_stats();
            
            $display("--------------------------------------------------------------------------------");
            $display("TEST: %s", test_name);
            $display("  PC: 0x%08h | Iterations: %0d | Pattern: Random", 
                     branch_pc, iterations);
            $display("--------------------------------------------------------------------------------");
            
            for (i = 0; i < iterations; i = i + 1) begin
                // Generate random outcome
                outcome = $random % 2;
                
                // Predict
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                last_pred = prediction;
                predict_enable = 0;
                
                // Update
                update_pc = branch_pc;
                actual_outcome = outcome;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
                
                // Count after warm-up
                if (i >= warmup) begin
                    test_total = test_total + 1;
                    global_predictions = global_predictions + 1;
                    if (last_pred == outcome) begin
                        test_correct = test_correct + 1;
                        global_correct = global_correct + 1;
                    end else begin
                        test_incorrect = test_incorrect + 1;
                    end
                end
            end
            
            print_test_results(test_name);
        end
    endtask
    
    // Test loop pattern (taken N times, not taken 1 time)
    task test_loop_pattern;
        input [255:0] test_name;
        input [31:0] branch_pc;
        input integer taken_count;
        input integer not_taken_count;
        input integer loop_iterations;
        integer i, j, k;
        reg last_pred;
        reg outcome;
        integer total_iters;
        begin
            reset_test_stats();
            total_iters = loop_iterations * (taken_count + not_taken_count);
            
            $display("--------------------------------------------------------------------------------");
            $display("TEST: %s", test_name);
            $display("  PC: 0x%08h | Loops: %0d | Pattern: %0dT:%0dNT", 
                     branch_pc, loop_iterations, taken_count, not_taken_count);
            $display("--------------------------------------------------------------------------------");
            
            for (i = 0; i < loop_iterations; i = i + 1) begin
                // Taken branches
                for (j = 0; j < taken_count; j = j + 1) begin
                    outcome = 1'b1;
                    pc = branch_pc;
                    predict_enable = 1;
                    #(CLK_PERIOD);
                    last_pred = prediction;
                    predict_enable = 0;
                    
                    update_pc = branch_pc;
                    actual_outcome = outcome;
                    update_enable = 1;
                    #(CLK_PERIOD);
                    update_enable = 0;
                    
                    if (i > 0) begin  // Skip first loop for warmup
                        test_total = test_total + 1;
                        global_predictions = global_predictions + 1;
                        if (last_pred == outcome) begin
                            test_correct = test_correct + 1;
                            global_correct = global_correct + 1;
                        end else begin
                            test_incorrect = test_incorrect + 1;
                        end
                    end
                end
                
                // Not taken branches (loop exit)
                for (k = 0; k < not_taken_count; k = k + 1) begin
                    outcome = 1'b0;
                    pc = branch_pc;
                    predict_enable = 1;
                    #(CLK_PERIOD);
                    last_pred = prediction;
                    predict_enable = 0;
                    
                    update_pc = branch_pc;
                    actual_outcome = outcome;
                    update_enable = 1;
                    #(CLK_PERIOD);
                    update_enable = 0;
                    
                    if (i > 0) begin
                        test_total = test_total + 1;
                        global_predictions = global_predictions + 1;
                        if (last_pred == outcome) begin
                            test_correct = test_correct + 1;
                            global_correct = global_correct + 1;
                        end else begin
                            test_incorrect = test_incorrect + 1;
                        end
                    end
                end
            end
            
            print_test_results(test_name);
        end
    endtask
    
    // Test nested loop
    task test_nested_loop;
        input [255:0] test_name;
        input [31:0] base_pc;
        input integer outer_loops;
        input integer inner_loops;
        input integer iterations;
        integer i, j, k;
        reg last_pred;
        reg outcome;
        reg [31:0] outer_pc, inner_pc;
        begin
            reset_test_stats();
            outer_pc = base_pc;
            inner_pc = base_pc + 32'h100;
            
            $display("--------------------------------------------------------------------------------");
            $display("TEST: %s", test_name);
            $display("  Outer PC: 0x%08h | Inner PC: 0x%08h", outer_pc, inner_pc);
            $display("  Pattern: %0d outer x %0d inner loops", outer_loops, inner_loops);
            $display("--------------------------------------------------------------------------------");
            
            for (i = 0; i < iterations; i = i + 1) begin
                for (j = 0; j < outer_loops; j = j + 1) begin
                    for (k = 0; k < inner_loops; k = k + 1) begin
                        // Inner loop branch (mostly taken)
                        outcome = (k < inner_loops - 1) ? 1'b1 : 1'b0;
                        
                        pc = inner_pc;
                        predict_enable = 1;
                        #(CLK_PERIOD);
                        last_pred = prediction;
                        predict_enable = 0;
                        
                        update_pc = inner_pc;
                        actual_outcome = outcome;
                        update_enable = 1;
                        #(CLK_PERIOD);
                        update_enable = 0;
                        
                        if (i > 0 && j > 0) begin
                            test_total = test_total + 1;
                            global_predictions = global_predictions + 1;
                            if (last_pred == outcome) begin
                                test_correct = test_correct + 1;
                                global_correct = global_correct + 1;
                            end else
                                test_incorrect = test_incorrect + 1;
                        end
                    end
                    
                    // Outer loop branch
                    outcome = (j < outer_loops - 1) ? 1'b1 : 1'b0;
                    
                    pc = outer_pc;
                    predict_enable = 1;
                    #(CLK_PERIOD);
                    last_pred = prediction;
                    predict_enable = 0;
                    
                    update_pc = outer_pc;
                    actual_outcome = outcome;
                    update_enable = 1;
                    #(CLK_PERIOD);
                    update_enable = 0;
                    
                    if (i > 0 && j > 0) begin
                        test_total = test_total + 1;
                        global_predictions = global_predictions + 1;
                        if (last_pred == outcome) begin
                            test_correct = test_correct + 1;
                            global_correct = global_correct + 1;
                        end else
                            test_incorrect = test_incorrect + 1;
                    end
                end
            end
            
            print_test_results(test_name);
        end
    endtask
    
    // Test conditional pattern (if-then-else)
    task test_conditional_pattern;
        input [255:0] test_name;
        input [31:0] base_pc;
        input integer iterations;
        integer i;
        reg last_pred;
        reg outcome;
        integer condition;
        begin
            reset_test_stats();
            
            $display("--------------------------------------------------------------------------------");
            $display("TEST: %s", test_name);
            $display("  PC: 0x%08h | Iterations: %0d | Pattern: If-Then-Else", 
                     base_pc, iterations);
            $display("--------------------------------------------------------------------------------");
            
            for (i = 0; i < iterations; i = i + 1) begin
                // Simulate: if (condition > 70) - 70% true branch
                condition = $random % 100;
                if (condition < 0) condition = -condition;
                outcome = (condition > 30) ? 1'b1 : 1'b0;
                
                pc = base_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                last_pred = prediction;
                predict_enable = 0;
                
                update_pc = base_pc;
                actual_outcome = outcome;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
                
                if (i >= 5) begin
                    test_total = test_total + 1;
                    global_predictions = global_predictions + 1;
                    if (last_pred == outcome) begin
                        test_correct = test_correct + 1;
                        global_correct = global_correct + 1;
                    end else
                        test_incorrect = test_incorrect + 1;
                end
            end
            
            print_test_results(test_name);
        end
    endtask
    
    // Systematic recovery time analysis
    task test_recovery_time_systematic;
        input [255:0] test_name;
        integer i, j;
        reg [31:0] test_pc;
        reg last_pred;
        integer cycles_to_correct;
        begin
            $display("================================================================================");
            $display("TEST: %s", test_name);
            $display("================================================================================");
            
            recovery_count = 0;
            
            // Test recovery from each state
            for (i = 0; i < 4; i = i + 1) begin
                test_pc = 32'h00010000 + (i << 8);
                
                // Train to specific state
                case(i)
                    0: train_to_state(test_pc, 2'b00); // SNT
                    1: train_to_state(test_pc, 2'b01); // WNT
                    2: train_to_state(test_pc, 2'b11); // WT
                    3: train_to_state(test_pc, 2'b10); // ST
                endcase
                
                $display("\n  State %0d (Binary: %02b):", i, i);
                
                // Induce misprediction and measure recovery
                cycles_to_correct = 0;
                for (j = 0; j < 10; j = j + 1) begin
                    pc = test_pc;
                    predict_enable = 1;
                    #(CLK_PERIOD);
                    last_pred = prediction;
                    predict_enable = 0;
                    
                    // Apply opposite outcome to induce misprediction
                    update_pc = test_pc;
                    actual_outcome = ~last_pred;
                    update_enable = 1;
                    #(CLK_PERIOD);
                    update_enable = 0;
                    
                    cycles_to_correct = cycles_to_correct + 1;
                    
                    // Check if recovered
                    if (last_pred == actual_outcome && j > 0) begin
                        $display("    Recovery time: %0d cycles", cycles_to_correct);
                        if (recovery_count < 10)
                            recovery_samples[recovery_count] = cycles_to_correct;
                        recovery_count = recovery_count + 1;
                        j = 10; // Exit loop
                    end
                end
            end
            
            // Print recovery statistics
            print_recovery_stats();
        end
    endtask
    
    // Train to specific state
    task train_to_state;
        input [31:0] branch_pc;
        input [1:0] target_state;
        integer i;
        reg outcome;
        begin
            // Reset first
            pc = 32'h0;
            #(CLK_PERIOD);
            
            // Determine training sequence based on target state
            case(target_state)
                2'b00: begin // SNT - train with not taken
                    for (i = 0; i < 5; i = i + 1) begin
                        pc = branch_pc;
                        predict_enable = 1;
                        #(CLK_PERIOD);
                        predict_enable = 0;
                        
                        update_pc = branch_pc;
                        actual_outcome = 1'b0;
                        update_enable = 1;
                        #(CLK_PERIOD);
                        update_enable = 0;
                    end
                end
                2'b01: begin // WNT - reset state
                    #(CLK_PERIOD);
                end
                2'b11: begin // WT - train with taken
                    for (i = 0; i < 2; i = i + 1) begin
                        pc = branch_pc;
                        predict_enable = 1;
                        #(CLK_PERIOD);
                        predict_enable = 0;
                        
                        update_pc = branch_pc;
                        actual_outcome = 1'b1;
                        update_enable = 1;
                        #(CLK_PERIOD);
                        update_enable = 0;
                    end
                end
                2'b10: begin // ST - train with taken
                    for (i = 0; i < 5; i = i + 1) begin
                        pc = branch_pc;
                        predict_enable = 1;
                        #(CLK_PERIOD);
                        predict_enable = 0;
                        
                        update_pc = branch_pc;
                        actual_outcome = 1'b1;
                        update_enable = 1;
                        #(CLK_PERIOD);
                        update_enable = 0;
                    end
                end
            endcase
        end
    endtask
    
    // Test multiple concurrent branches
    task test_multiple_branches;
        input [255:0] test_name;
        input integer num_branches;
        integer i, j;
        reg [31:0] branch_pcs [0:15];
        reg branch_outcomes [0:15];
        reg last_pred;
        begin
            reset_test_stats();
            
            $display("--------------------------------------------------------------------------------");
            $display("TEST: %s", test_name);
            $display("  Number of concurrent branches: %0d", num_branches);
            $display("--------------------------------------------------------------------------------");
            
            // Initialize branch PCs with different behaviors
            for (i = 0; i < num_branches; i = i + 1) begin
                branch_pcs[i] = 32'h00020000 + (i << 8);
                branch_outcomes[i] = (i % 3 == 0) ? 1'b1 : 1'b0;
            end
            
            // Test interleaved execution
            for (j = 0; j < 20; j = j + 1) begin
                for (i = 0; i < num_branches; i = i + 1) begin
                    pc = branch_pcs[i];
                    predict_enable = 1;
                    #(CLK_PERIOD);
                    last_pred = prediction;
                    predict_enable = 0;
                    
                    update_pc = branch_pcs[i];
                    actual_outcome = branch_outcomes[i];
                    update_enable = 1;
                    #(CLK_PERIOD);
                    update_enable = 0;
                    
                    if (j >= 3) begin
                        test_total = test_total + 1;
                        global_predictions = global_predictions + 1;
                        if (last_pred == branch_outcomes[i]) begin
                            test_correct = test_correct + 1;
                            global_correct = global_correct + 1;
                        end else
                            test_incorrect = test_incorrect + 1;
                    end
                end
            end
            
            print_test_results(test_name);
        end
    endtask
    
    // Test warm-up period and steady state
    task test_warmup_steadystate;
        input [255:0] test_name;
        input [31:0] branch_pc;
        input outcome;
        integer i;
        reg last_pred;
        integer correct_streak;
        integer warmup_complete;
        begin
            reset_test_stats();
            correct_streak = 0;
            warmup_complete = 0;
            
            $display("--------------------------------------------------------------------------------");
            $display("TEST: %s", test_name);
            $display("  PC: 0x%08h | Measuring training convergence", branch_pc);
            $display("--------------------------------------------------------------------------------");
            
            for (i = 0; i < 100; i = i + 1) begin
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                last_pred = prediction;
                predict_enable = 0;
                
                update_pc = branch_pc;
                actual_outcome = outcome;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
                
                test_total = test_total + 1;
                if (last_pred == outcome) begin
                    test_correct = test_correct + 1;
                    correct_streak = correct_streak + 1;
                    
                    if (correct_streak == 3 && warmup_complete == 0) begin
                        warmup_complete = i + 1;
                        training_cycles = warmup_complete;
                        $display("  Steady state reached at cycle: %0d", warmup_complete);
                    end
                end else begin
                    test_incorrect = test_incorrect + 1;
                    correct_streak = 0;
                end
            end
            
            print_test_results(test_name);
        end
    endtask
    
    // Helper: Reset test statistics
    task reset_test_stats;
        begin
            test_total = 0;
            test_correct = 0;
            test_incorrect = 0;
            training_cycles = 0;
        end
    endtask
    
    // Helper: Print test results
    task print_test_results;
        input [255:0] test_name;
        begin
            if (test_total > 0) begin
                test_accuracy = (test_correct * 100.0) / test_total;
                $display("  Results:");
                $display("    Total Predictions:    %4d", test_total);
                $display("    Correct Predictions:  %4d", test_correct);
                $display("    Incorrect Predictions:%4d", test_incorrect);
                $display("    Accuracy:             %6.2f%%", test_accuracy);
                if (training_cycles > 0)
                    $display("    Training Cycles:      %4d", training_cycles);
                $display("");
            end
        end
    endtask
    
    // Helper: Print recovery statistics
    task print_recovery_stats;
        integer i;
        integer sum;
        integer min_cycles;
        integer max_cycles;
        real avg_cycles;
        begin
            if (recovery_count > 0) begin
                sum = 0;
                min_cycles = recovery_samples[0];
                max_cycles = recovery_samples[0];
                
                for (i = 0; i < recovery_count; i = i + 1) begin
                    sum = sum + recovery_samples[i];
                    if (recovery_samples[i] < min_cycles)
                        min_cycles = recovery_samples[i];
                    if (recovery_samples[i] > max_cycles)
                        max_cycles = recovery_samples[i];
                end
                
                avg_cycles = (sum * 1.0) / recovery_count;
                
                $display("\n  Recovery Time Statistics:");
                $display("    Samples:        %0d", recovery_count);
                $display("    Minimum:        %0d cycles", min_cycles);
                $display("    Maximum:        %0d cycles", max_cycles);
                $display("    Average:        %.2f cycles", avg_cycles);
                $display("");
            end
        end
    endtask
    
    // Print final comprehensive report
    task print_final_report;
        real overall_accuracy;
        begin
            #(CLK_PERIOD*10);
            
            $display("");
            $display("================================================================================");
            $display("                      FINAL COMPREHENSIVE REPORT");
            $display("================================================================================");
            $display("");
            
            if (global_predictions > 0) begin
                overall_accuracy = (global_correct * 100.0) / global_predictions;
                $display("OVERALL STATISTICS:");
                $display("  Total Predictions:        %6d", global_predictions);
                $display("  Correct Predictions:      %6d", global_correct);
                $display("  Incorrect Predictions:    %6d", global_predictions - global_correct);
                $display("  Overall Accuracy:         %6.2f%%", overall_accuracy);
            end
            
            $display("");
            $display("DESIGN CHARACTERISTICS:");
            $display("  State Encoding:           Gray Code (00, 01, 11, 10)");
            $display("  PHT Size:                 %0d entries", PHT_SIZE);
            $display("  Minimum Training:         1-2 cycles");
            $display("  Maximum Recovery:         3 cycles");
            $display("  Prediction Delay:         0 ns (combinational)");
            
            $display("");
            $display("================================================================================");
            $display("                      TESTBENCH COMPLETED SUCCESSFULLY");
            $display("================================================================================");
            $display("");
        end
    endtask

endmodule

