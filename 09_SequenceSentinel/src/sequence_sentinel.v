`timescale 1ns/1ps

module sequence_sentinel (
    input  wire clk,
    input  wire reset,
    input  wire serial_in,

    output reg  detected
);

    // --------------------------------------------------
    // State Encoding
    // --------------------------------------------------

    localparam IDLE  = 3'd0;
    localparam S1    = 3'd1;
    localparam S10   = 3'd2;
    localparam S101  = 3'd3;
    localparam MATCH = 3'd4;

    reg [2:0] current_state;
    reg [2:0] next_state;


    // --------------------------------------------------
    // Sequential State Register
    // --------------------------------------------------

    always @(posedge clk or posedge reset) begin

        if (reset)
            current_state <= IDLE;
        else
            current_state <= next_state;

    end


    // --------------------------------------------------
    // Combinational Next-State Logic
    // --------------------------------------------------

    always @(*) begin

        // Safe default.

        next_state = IDLE;

        case (current_state)

            IDLE: begin

                if (serial_in)
                    next_state = S1;
                else
                    next_state = IDLE;

            end


            S1: begin

                if (serial_in)
                    next_state = S1;
                else
                    next_state = S10;

            end


            S10: begin

                if (serial_in)
                    next_state = S101;
                else
                    next_state = IDLE;

            end


            S101: begin

                if (serial_in)
                    next_state = MATCH;
                else
                    next_state = S10;

            end


            MATCH: begin

                // Overlap support.
                //
                // The detected sequence 1011 ends in 1.
                //
                // If next input is 1:
                // it can begin a new sequence.
                //
                // If next input is 0:
                // suffix "10" is already matched.

                if (serial_in)
                    next_state = S1;
                else
                    next_state = S10;

            end


            default: begin

                next_state = IDLE;

            end

        endcase

    end


    // --------------------------------------------------
    // Moore Output Logic
    // --------------------------------------------------

    always @(*) begin

        if (current_state == MATCH)
            detected = 1'b1;
        else
            detected = 1'b0;

    end

endmodule