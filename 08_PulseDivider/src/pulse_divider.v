`timescale 1ns/1ps

module pulse_divider (
    input  wire       clk,
    input  wire       reset,
    input  wire [7:0] divide_value,

    output reg        pulse_out
);

    // Counts elapsed input clock cycles.
    reg [7:0] count;


    // --------------------------------------------------
    // Programmable Pulse Divider
    // --------------------------------------------------

    always @(posedge clk or posedge reset) begin

        if (reset) begin

            count     <= 8'h00;
            pulse_out <= 1'b0;

        end
        else begin

            // Default behavior:
            // pulse_out is cleared every clock.
            //
            // Therefore, when asserted, the output pulse
            // lasts exactly one input clock period.

            pulse_out <= 1'b0;


            // divide_value = 0 is treated as disabled.

            if (divide_value == 8'h00) begin

                count <= 8'h00;

            end
            else if (count == (divide_value - 1'b1)) begin

                // Required number of clock cycles reached.

                count     <= 8'h00;
                pulse_out <= 1'b1;

            end
            else begin

                count <= count + 1'b1;

            end

        end

    end

endmodule