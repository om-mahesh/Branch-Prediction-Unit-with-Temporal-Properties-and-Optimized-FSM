// ============================================================================
// Branch Predictor with Pattern History Table (PHT)
// Author: RTL Design Project
// Description: Implements a branch predictor using PHT indexed by branch PC
//              Each PHT entry contains a 2-bit saturating counter
// ============================================================================

module branch_predictor #(
    parameter ADDR_WIDTH = 8,        // Address bits for PHT indexing
    parameter PHT_SIZE = 256,        // Pattern History Table size (2^ADDR_WIDTH)
    parameter PC_WIDTH = 32          // Program Counter width
)(
    input  wire                 clk,
    input  wire                 rst_n,
    
    // Prediction Interface
    input  wire [PC_WIDTH-1:0]  pc,              // Program Counter for prediction
    input  wire                 predict_enable,   // Enable prediction
    output reg                  prediction,       // Predicted outcome
    output reg  [1:0]           prediction_state, // Current counter state
    
    // Update Interface
    input  wire [PC_WIDTH-1:0]  update_pc,       // PC for counter update
    input  wire                 update_enable,    // Enable update
    input  wire                 actual_outcome,   // Actual branch outcome
    
    // Statistics
    output reg  [31:0]          total_predictions,
    output reg  [31:0]          correct_predictions,
    output reg  [31:0]          mispredictions
);

    // Pattern History Table - Array of 2-bit counters
    reg [1:0] pht [0:PHT_SIZE-1];
    
    // Internal signals
    wire [ADDR_WIDTH-1:0] predict_index;
    wire [ADDR_WIDTH-1:0] update_index;
    reg  [1:0] current_counter;
    reg  [1:0] next_counter;
    reg        last_prediction;
    
    // Index generation from PC (use lower bits)
    assign predict_index = pc[ADDR_WIDTH+1:2];      // Assuming word-aligned addresses
    assign update_index  = update_pc[ADDR_WIDTH+1:2];

    // Initialize PHT
    integer i;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < PHT_SIZE; i = i + 1) begin
                pht[i] <= 2'b01;  // Initialize to weakly not taken
            end
            total_predictions <= 32'd0;
            correct_predictions <= 32'd0;
            mispredictions <= 32'd0;
            prediction <= 1'b0;
            prediction_state <= 2'b01;
            last_prediction <= 1'b0;
        end else begin
            // Prediction Logic
            if (predict_enable) begin
                current_counter = pht[predict_index];
                prediction <= current_counter[1];  // MSB indicates taken/not taken
                prediction_state <= current_counter;
                last_prediction <= current_counter[1];
                total_predictions <= total_predictions + 1;
            end
            
            // Update Logic
            if (update_enable) begin
                current_counter = pht[update_index];
                next_counter = get_next_state(current_counter, actual_outcome);
                pht[update_index] <= next_counter;
                
                // Update statistics
                if (last_prediction == actual_outcome) begin
                    correct_predictions <= correct_predictions + 1;
                end else begin
                    mispredictions <= mispredictions + 1;
                end
            end
        end
    end

    // State transition function for 2-bit saturating counter
    function [1:0] get_next_state;
        input [1:0] state;
        input outcome;
        begin
            case (state)
                2'b00: get_next_state = outcome ? 2'b01 : 2'b00;  // SNT
                2'b01: get_next_state = outcome ? 2'b11 : 2'b00;  // WNT (using Gray code)
                2'b11: get_next_state = outcome ? 2'b10 : 2'b01;  // WT (Gray code)
                2'b10: get_next_state = outcome ? 2'b10 : 2'b11;  // ST (Gray code)
                default: get_next_state = 2'b01;
            endcase
        end
    endfunction

    // Accuracy calculation (wire for monitoring)
    wire [31:0] accuracy_percent;
    assign accuracy_percent = (total_predictions > 0) ? 
                             (correct_predictions * 100) / total_predictions : 0;

    // Formal Verification Properties
    `ifdef FORMAL
        // Property: Prediction should match MSB of counter
        property pred_matches_counter;
            @(posedge clk) disable iff (!rst_n)
            predict_enable |=> (prediction == $past(pht[predict_index][1]));
        endproperty
        
        // Property: Counter values are always valid
        property valid_counter_values;
            @(posedge clk) disable iff (!rst_n)
            (pht[predict_index] <= 2'b11);
        endproperty
        
        // Property: Total predictions equals sum of correct and incorrect
        property prediction_stats;
            @(posedge clk) disable iff (!rst_n)
            (total_predictions == correct_predictions + mispredictions);
        endproperty
        
        assert property (pred_matches_counter);
        assert property (valid_counter_values);
        assert property (prediction_stats);
    `endif

endmodule

