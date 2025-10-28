// ============================================================================
// Testbench for 2-bit Saturating Counter
// Author: RTL Design Project
// Description: Comprehensive testbench with coverage and assertions
// ============================================================================

`timescale 1ns/1ps

module tb_saturating_counter;

    // Parameters
    parameter CLK_PERIOD = 10;
    parameter WIDTH = 2;
    
    // Testbench signals
    reg             clk;
    reg             rst_n;
    reg             enable;
    reg             actual_outcome;
    wire [WIDTH-1:0] counter_state;
    wire            prediction;
    
    // Test statistics
    integer test_count;
    integer pass_count;
    integer fail_count;
    
    // Instantiate DUT
    saturating_counter #(
        .WIDTH(WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .actual_outcome(actual_outcome),
        .counter_state(counter_state),
        .prediction(prediction)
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
        fail_count = 0;
        rst_n = 0;
        enable = 0;
        actual_outcome = 0;
        
        // VCD dump for waveform viewing
        $dumpfile("saturating_counter.vcd");
        $dumpvars(0, tb_saturating_counter);
        
        // Display header
        $display("========================================");
        $display("2-bit Saturating Counter Testbench");
        $display("========================================");
        $display("Time\t\tRst\tEn\tOutcome\tState\tPred\tTest");
        $display("------------------------------------------------------------------------");
        
        // Test 1: Reset behavior
        #(CLK_PERIOD*2);
        rst_n = 1;
        #(CLK_PERIOD);
        check_state(2'b01, "Reset to Weakly Not Taken");
        
        // Test 2: State transitions - Not Taken sequence
        // From WNT (01) -> SNT (00)
        enable = 1;
        actual_outcome = 0;
        #(CLK_PERIOD);
        check_state(2'b00, "WNT -> SNT (Not Taken)");
        
        // Test 3: Saturation at Strongly Not Taken
        actual_outcome = 0;
        #(CLK_PERIOD);
        check_state(2'b00, "SNT -> SNT (Saturate)");
        
        // Test 4: Transition from SNT to WNT
        actual_outcome = 1;
        #(CLK_PERIOD);
        check_state(2'b01, "SNT -> WNT (Taken)");
        
        // Test 5: Transition to Weakly Taken
        actual_outcome = 1;
        #(CLK_PERIOD);
        check_state(2'b11, "WNT -> WT (Taken)");
        
        // Test 6: Transition to Strongly Taken
        actual_outcome = 1;
        #(CLK_PERIOD);
        check_state(2'b10, "WT -> ST (Taken)");
        
        // Test 7: Saturation at Strongly Taken
        actual_outcome = 1;
        #(CLK_PERIOD);
        check_state(2'b10, "ST -> ST (Saturate)");
        
        // Test 8: Transition from ST to WT
        actual_outcome = 0;
        #(CLK_PERIOD);
        check_state(2'b11, "ST -> WT (Not Taken)");
        
        // Test 9: Complete cycle - verify all states reachable
        $display("\n--- Testing State Reachability ---");
        rst_n = 0;
        #(CLK_PERIOD);
        rst_n = 1;
        #(CLK_PERIOD);
        
        // Path: WNT -> SNT -> WNT -> WT -> ST
        actual_outcome = 0; #(CLK_PERIOD); check_state(2'b00, "Reach SNT");
        actual_outcome = 1; #(CLK_PERIOD); check_state(2'b01, "Reach WNT");
        actual_outcome = 1; #(CLK_PERIOD); check_state(2'b11, "Reach WT");
        actual_outcome = 1; #(CLK_PERIOD); check_state(2'b10, "Reach ST");
        
        // Test 10: Enable signal control
        $display("\n--- Testing Enable Control ---");
        enable = 0;
        actual_outcome = 0;
        #(CLK_PERIOD);
        check_state(2'b10, "Enable=0 (State unchanged)");
        
        enable = 1;
        #(CLK_PERIOD);
        check_state(2'b11, "Enable=1 (State changed)");
        
        // Test 11: Prediction verification
        $display("\n--- Testing Prediction Output ---");
        // State 00, 01 should predict 0
        rst_n = 0; #(CLK_PERIOD);
        rst_n = 1; #(CLK_PERIOD);
        check_prediction(0, "WNT predicts Not Taken");
        
        actual_outcome = 0; #(CLK_PERIOD);
        check_prediction(0, "SNT predicts Not Taken");
        
        actual_outcome = 1; #(CLK_PERIOD);
        actual_outcome = 1; #(CLK_PERIOD);
        check_prediction(1, "WT predicts Taken");
        
        actual_outcome = 1; #(CLK_PERIOD);
        check_prediction(1, "ST predicts Taken");
        
        // Test 12: Rapid transitions
        $display("\n--- Testing Rapid Transitions ---");
        repeat(10) begin
            actual_outcome = $random % 2;
            #(CLK_PERIOD);
            $display("%0t\t\t%b\t%b\t%b\t%b\t%b\tRandom", 
                     $time, rst_n, enable, actual_outcome, counter_state, prediction);
        end
        
        // Display results
        $display("\n========================================");
        $display("Test Results Summary");
        $display("========================================");
        $display("Total Tests: %0d", test_count);
        $display("Passed:      %0d", pass_count);
        $display("Failed:      %0d", fail_count);
        $display("Success Rate: %0d%%", (pass_count * 100) / test_count);
        $display("========================================");
        
        if (fail_count == 0) begin
            $display("*** ALL TESTS PASSED ***");
        end else begin
            $display("*** SOME TESTS FAILED ***");
        end
        
        #(CLK_PERIOD*5);
        $finish;
    end
    
    // Check state task
    task check_state;
        input [1:0] expected;
        input [200*8:1] test_name;
        begin
            test_count = test_count + 1;
            $display("%0t\t%b\t%b\t%b\t%b\t%b\t%s", 
                     $time, rst_n, enable, actual_outcome, counter_state, prediction, test_name);
            if (counter_state === expected) begin
                pass_count = pass_count + 1;
                $display("\t\t\t\t\t\t\t\t[PASS]");
            end else begin
                fail_count = fail_count + 1;
                $display("\t\t\t\t\t\t\t\t[FAIL] Expected: %b, Got: %b", expected, counter_state);
            end
        end
    endtask
    
    // Check prediction task
    task check_prediction;
        input expected;
        input [200*8:1] test_name;
        begin
            test_count = test_count + 1;
            $display("%0t\t%b\t%b\t%b\t%b\t%b\t%s", 
                     $time, rst_n, enable, actual_outcome, counter_state, prediction, test_name);
            if (prediction === expected) begin
                pass_count = pass_count + 1;
                $display("\t\t\t\t\t\t\t\t[PASS]");
            end else begin
                fail_count = fail_count + 1;
                $display("\t\t\t\t\t\t\t\t[FAIL] Expected: %b, Got: %b", expected, prediction);
            end
        end
    endtask
    
    // Watchdog timer
    initial begin
        #(CLK_PERIOD * 1000);
        $display("ERROR: Simulation timeout!");
        $finish;
    end

endmodule

