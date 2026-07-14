`timescale 1ns/1ps

module bit_vault (
    input  wire       clk,
    input  wire       reset,
    input  wire       write_en,
    input  wire [1:0] addr,
    input  wire [7:0] data_in,
    output wire [7:0] data_out
);

    // Four registers, each 8 bits wide.
    reg [7:0] registers [0:3];

    integer i;

    // Synchronous write with asynchronous reset.
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 4; i = i + 1)
                registers[i] <= 8'h00;
        end
        else if (write_en) begin
            registers[addr] <= data_in;
        end
    end

    // Asynchronous read.
    assign data_out = registers[addr];

endmodule