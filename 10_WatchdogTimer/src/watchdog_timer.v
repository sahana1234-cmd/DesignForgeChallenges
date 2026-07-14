`timescale 1ns/1ps

module watchdog_timer (
    input  wire       clk,
    input  wire       reset,
    input  wire       kick,
    input  wire [7:0] timeout_value,

    output reg        timeout
);

    // Counts elapsed clock cycles since the last kick.
    reg [7:0] count;


    // --------------------------------------------------
    // Watchdog Timer Logic
    // --------------------------------------------------

    always @(posedge clk or posedge reset) begin

        if (reset) begin

            count   <= 8'h00;
            timeout <= 1'b0;

        end
        else begin

            // --------------------------------------------------
            // Disabled State
            // --------------------------------------------------

            if (timeout_value == 8'h00) begin

                count   <= 8'h00;
                timeout <= 1'b0;

            end


            // --------------------------------------------------
            // Watchdog Kick
            // --------------------------------------------------

            else if (kick) begin

                count   <= 8'h00;
                timeout <= 1'b0;

            end


            // --------------------------------------------------
            // Timeout Already Active
            // --------------------------------------------------

            else if (timeout) begin

                // Timeout remains asserted until a kick
                // or reset is received.

                count   <= 8'h00;
                timeout <= 1'b1;

            end


            // --------------------------------------------------
            // Terminal Count
            // --------------------------------------------------

            else if (count == (timeout_value - 1'b1)) begin

                count   <= 8'h00;
                timeout <= 1'b1;

            end


            // --------------------------------------------------
            // Normal Counting
            // --------------------------------------------------

            else begin

                count   <= count + 1'b1;
                timeout <= 1'b0;

            end

        end

    end

endmodule