`timescale 1ns/1ps

module byte_streamer (
    input  wire       clk,
    input  wire       reset,
    input  wire       serial_in,
    output reg  [7:0] parallel_out
);

    // Serial-In Parallel-Out shift register.
    // New serial bit enters the least significant bit.

    always @(posedge clk or posedge reset) begin
        if (reset)
            parallel_out <= 8'h00;
        else
            parallel_out <= {parallel_out[6:0], serial_in};
    end

endmodule