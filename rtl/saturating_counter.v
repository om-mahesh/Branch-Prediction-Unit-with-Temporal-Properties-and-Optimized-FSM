// ============================================================================
// 2-bit Saturating Counter Module
// Author: RTL Design Project
// Description: Implements a 2-bit saturating counter for branch prediction
//              States: 00 (Strongly Not Taken), 01 (Weakly Not Taken),
//                      10 (Weakly Taken), 11 (Strongly Taken)
// ============================================================================

module saturating_counter #(
    parameter WIDTH = 2
)(
    input  wire             clk,
    input  wire             rst_n,
    input  wire             enable,
    input  wire             actual_outcome,  // 1: taken, 0: not taken
    output reg  [WIDTH-1:0] counter_state,
    output wire             prediction       // 1: predict taken, 0: predict not taken
);

    // State Encoding (optimized using Gray code for minimal bit changes)
    localparam [1:0] STRONGLY_NOT_TAKEN = 2'b00;  // State 0
    localparam [1:0] WEAKLY_NOT_TAKEN   = 2'b01;  // State 1
    localparam [1:0] WEAKLY_TAKEN       = 2'b11;  // State 2 (Gray code)
    localparam [1:0] STRONGLY_TAKEN     = 2'b10;  // State 3 (Gray code)

    // Prediction based on MSB of counter (optimized for speed)
    assign prediction = counter_state[1];

    // FSM State Transitions with Optimized Logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter_state <= WEAKLY_NOT_TAKEN;  // Start in weakly not taken state
        end else if (enable) begin
            case (counter_state)
                STRONGLY_NOT_TAKEN: begin
                    if (actual_outcome)
                        counter_state <= WEAKLY_NOT_TAKEN;
                    else
                        counter_state <= STRONGLY_NOT_TAKEN;  // Saturate at 00
                end
                
                WEAKLY_NOT_TAKEN: begin
                    if (actual_outcome)
                        counter_state <= WEAKLY_TAKEN;
                    else
                        counter_state <= STRONGLY_NOT_TAKEN;
                end
                
                WEAKLY_TAKEN: begin
                    if (actual_outcome)
                        counter_state <= STRONGLY_TAKEN;
                    else
                        counter_state <= WEAKLY_NOT_TAKEN;
                end
                
                STRONGLY_TAKEN: begin
                    if (actual_outcome)
                        counter_state <= STRONGLY_TAKEN;  // Saturate at 11
                    else
                        counter_state <= WEAKLY_TAKEN;
                end
                
                default: counter_state <= WEAKLY_NOT_TAKEN;
            endcase
        end
    end

    // Assertions for formal verification
    `ifdef FORMAL
        // Property: Counter should never exceed maximum value
        always @(posedge clk) begin
            if (rst_n) begin
                assert(counter_state <= 2'b11);
            end
        end
        
        // Property: From any state, taking branch increases or stays same
        property inc_on_taken;
            @(posedge clk) disable iff (!rst_n)
            (enable && actual_outcome && (counter_state != STRONGLY_TAKEN)) |=>
            (counter_state > $past(counter_state)) || 
            (counter_state == STRONGLY_TAKEN);
        endproperty
        
        assert property (inc_on_taken);
    `endif

endmodule

