// ============================================================================
// Testbench for Branch Predictor with PHT
// Author: RTL Design Project
// Description: Comprehensive testbench with realistic branch patterns
// ============================================================================

`timescale 1ns/1ps

module tb_branch_predictor;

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
    
    // Test statistics
    integer test_count;
    integer pass_count;
    real    accuracy;
    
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
    
    // Test sequence
    initial begin
        // Initialize signals
        test_count = 0;
        pass_count = 0;
        rst_n = 0;
        pc = 32'h00000000;
        predict_enable = 0;
        update_pc = 32'h00000000;
        update_enable = 0;
        actual_outcome = 0;
        
        // VCD dump
        $dumpfile("branch_predictor.vcd");
        $dumpvars(0, tb_branch_predictor);
        
        // Display header
        $display("========================================");
        $display("Branch Predictor with PHT Testbench");
        $display("========================================");
        
        // Reset
        #(CLK_PERIOD*3);
        rst_n = 1;
        #(CLK_PERIOD*2);
        
        // Test 1: Single branch - repeated taken pattern
        $display("\n=== Test 1: Repeated Taken Pattern ===");
        test_branch_pattern(32'h1000, 1, 10, "Always Taken");
        
        // Test 2: Single branch - repeated not taken pattern
        $display("\n=== Test 2: Repeated Not Taken Pattern ===");
        test_branch_pattern(32'h2000, 0, 10, "Always Not Taken");
        
        // Test 3: Alternating pattern
        $display("\n=== Test 3: Alternating Pattern ===");
        test_alternating_pattern(32'h3000, 10);
        
        // Test 4: Multiple branches with different behaviors
        $display("\n=== Test 4: Multiple Branches ===");
        test_branch_pattern(32'h4000, 1, 5, "Branch 1: Taken");
        test_branch_pattern(32'h5000, 0, 5, "Branch 2: Not Taken");
        test_branch_pattern(32'h6000, 1, 5, "Branch 3: Taken");
        
        // Test 5: Training period followed by prediction
        $display("\n=== Test 5: Training and Prediction ===");
        test_training_and_prediction(32'h7000);
        
        // Test 6: PHT conflict test (same index, different PCs)
        $display("\n=== Test 6: PHT Index Aliasing ===");
        test_pht_aliasing();
        
        // Test 7: Recovery from misprediction
        $display("\n=== Test 7: Misprediction Recovery ===");
        test_misprediction_recovery(32'h8000);
        
        // Test 8: Stress test with random patterns
        $display("\n=== Test 8: Random Pattern Stress Test ===");
        test_random_patterns(100);
        
        // Display final statistics
        #(CLK_PERIOD*5);
        display_statistics();
        
        #(CLK_PERIOD*5);
        $finish;
    end
    
    // Task: Test a branch with consistent pattern
    task test_branch_pattern;
        input [31:0] branch_pc;
        input outcome;
        input integer iterations;
        input [200*8:1] test_name;
        integer i;
        begin
            $display("Testing: %s (PC=0x%h)", test_name, branch_pc);
            for (i = 0; i < iterations; i = i + 1) begin
                // Predict
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                predict_enable = 0;
                
                // Update
                update_pc = branch_pc;
                actual_outcome = outcome;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
                
                if (i >= 2) begin  // After training period
                    test_count = test_count + 1;
                    if (prediction == outcome)
                        pass_count = pass_count + 1;
                end
            end
            $display("  Completed %0d iterations", iterations);
        end
    endtask
    
    // Task: Test alternating pattern (challenging for 2-bit predictor)
    task test_alternating_pattern;
        input [31:0] branch_pc;
        input integer iterations;
        integer i;
        reg outcome;
        begin
            $display("Testing: Alternating Pattern (PC=0x%h)", branch_pc);
            outcome = 0;
            for (i = 0; i < iterations; i = i + 1) begin
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                predict_enable = 0;
                
                update_pc = branch_pc;
                actual_outcome = outcome;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
                
                outcome = ~outcome;
                
                if (i >= 2) begin
                    test_count = test_count + 1;
                end
            end
            $display("  Completed %0d iterations (alternating is challenging)", iterations);
        end
    endtask
    
    // Task: Training period followed by consistent predictions
    task test_training_and_prediction;
        input [31:0] branch_pc;
        integer i;
        reg last_pred;
        begin
            $display("Testing: Training Period (PC=0x%h)", branch_pc);
            
            // Training: 5 taken branches
            for (i = 0; i < 5; i = i + 1) begin
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                predict_enable = 0;
                
                update_pc = branch_pc;
                actual_outcome = 1;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
            end
            
            // Now predict - should consistently predict taken
            $display("  After training, predictions should be TAKEN");
            for (i = 0; i < 5; i = i + 1) begin
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                last_pred = prediction;
                predict_enable = 0;
                
                test_count = test_count + 1;
                if (last_pred == 1'b1) begin
                    pass_count = pass_count + 1;
                    $display("    Iteration %0d: Correctly predicted TAKEN", i);
                end else begin
                    $display("    Iteration %0d: ERROR - predicted NOT TAKEN", i);
                end
                
                update_pc = branch_pc;
                actual_outcome = 1;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
            end
        end
    endtask
    
    // Task: Test PHT aliasing
    task test_pht_aliasing;
        reg [31:0] pc1, pc2;
        integer same_index;
        begin
            // Two PCs that map to same PHT index
            pc1 = 32'h00001000;
            pc2 = 32'h00041000;  // Same lower bits, different upper bits
            same_index = (pc1[ADDR_WIDTH+1:2] == pc2[ADDR_WIDTH+1:2]);
            
            $display("Testing PHT Aliasing: PC1=0x%h, PC2=0x%h, Same Index=%0d", 
                     pc1, pc2, same_index);
            
            // Train pc1 as taken
            test_branch_pattern(pc1, 1, 5, "PC1 Training");
            
            // Access pc2 - will interfere if same index
            test_branch_pattern(pc2, 0, 5, "PC2 Training");
            
            // Check pc1 again - prediction might be affected
            pc = pc1;
            predict_enable = 1;
            #(CLK_PERIOD);
            $display("  PC1 prediction after PC2 access: %b (may be affected by aliasing)", prediction);
            predict_enable = 0;
            #(CLK_PERIOD);
        end
    endtask
    
    // Task: Test recovery from misprediction
    task test_misprediction_recovery;
        input [31:0] branch_pc;
        integer i;
        begin
            $display("Testing Misprediction Recovery (PC=0x%h)", branch_pc);
            
            // Train as strongly taken
            for (i = 0; i < 5; i = i + 1) begin
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                predict_enable = 0;
                
                update_pc = branch_pc;
                actual_outcome = 1;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
            end
            
            $display("  Trained to Strongly Taken state");
            
            // Introduce mispredictions (actually not taken)
            for (i = 0; i < 3; i = i + 1) begin
                pc = branch_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                $display("    Misprediction %0d: Predicted=%b, Actual=0", i, prediction);
                predict_enable = 0;
                
                update_pc = branch_pc;
                actual_outcome = 0;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
            end
            
            // Check recovery
            pc = branch_pc;
            predict_enable = 1;
            #(CLK_PERIOD);
            $display("  After recovery: Prediction=%b, State=%b", prediction, prediction_state);
            predict_enable = 0;
            #(CLK_PERIOD);
        end
    endtask
    
    // Task: Random pattern testing
    task test_random_patterns;
        input integer iterations;
        integer i;
        reg [31:0] random_pc;
        reg random_outcome;
        begin
            $display("Testing Random Patterns (%0d iterations)", iterations);
            for (i = 0; i < iterations; i = i + 1) begin
                random_pc = {$random} & 32'h0000FFFF;  // Random PC
                random_outcome = $random % 2;
                
                pc = random_pc;
                predict_enable = 1;
                #(CLK_PERIOD);
                predict_enable = 0;
                
                update_pc = random_pc;
                actual_outcome = random_outcome;
                update_enable = 1;
                #(CLK_PERIOD);
                update_enable = 0;
            end
            $display("  Random testing completed");
        end
    endtask
    
task display_statistics;
    real accuracy, test_success_rate;
    begin
        if (total_predictions > 0)
            accuracy = (correct_predictions * 100.0) / total_predictions;
        else
            accuracy = 0.0;

        if (test_count > 0)
            test_success_rate = (pass_count * 100.0) / test_count;
        else
            test_success_rate = 0.0;

        $display("\n========================================");
        $display("Simulation Statistics");
        $display("========================================");
        $display("Total Predictions:    %0d", total_predictions);
        $display("Correct Predictions:  %0d", correct_predictions);
        $display("Mispredictions:       %0d", mispredictions);
        $display("Accuracy:             %f%%", accuracy);
        $display("========================================");
        $display("Functional Tests:     %0d", test_count);
        $display("Tests Passed:         %0d", pass_count);
        $display("Test Success Rate:    %f%%", test_success_rate);
        $display("========================================");
    end
endtask

    
    // Watchdog timer
    initial begin
        #(CLK_PERIOD * 10000);
        $display("ERROR: Simulation timeout!");
        $finish;
    end

endmodule

