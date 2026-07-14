`timescale 1ns/1ps

module smart_counter (
    input  wire       clk,
    input  wire       reset,
    input  wire       load,
    input  wire       enable,
    input  wire [7:0] data_in,
    output reg  [7:0] count
);

    // Priority: reset > load > enable > hold
    always @(posedge clk or posedge reset) begin
        if (reset)
            count <= 8'h00;
        else if (load)
            count <= data_in;
        else if (enable)
            count <= count + 1'b1;
    end

endmodule