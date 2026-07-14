`timescale 1ns/1ps

module edge_guard (
    input  wire clk,
    input  wire reset,
    input  wire signal_in,

    output reg  rising_edge,
    output reg  falling_edge,
    output reg  any_edge
);

    // Stores the input value sampled during
    // the previous rising clock edge.
    reg previous_signal;


    // --------------------------------------------------
    // Edge Detection Logic
    // --------------------------------------------------

    always @(posedge clk or posedge reset) begin

        if (reset) begin

            previous_signal <= 1'b0;

            rising_edge  <= 1'b0;
            falling_edge <= 1'b0;
            any_edge     <= 1'b0;

        end
        else begin

            // Rising edge:
            // previous value = 0
            // current value  = 1

            rising_edge <= signal_in & ~previous_signal;


            // Falling edge:
            // previous value = 1
            // current value  = 0

            falling_edge <= ~signal_in & previous_signal;


            // Any transition.

            any_edge <= signal_in ^ previous_signal;


            // Save current input for comparison
            // during the next clock cycle.

            previous_signal <= signal_in;

        end

    end

endmodule