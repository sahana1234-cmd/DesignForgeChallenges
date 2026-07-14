`timescale 1ns/1ps

module ring_buffer (
    input  wire       clk,
    input  wire       reset,
    input  wire       write_en,
    input  wire       read_en,
    input  wire [7:0] data_in,

    output reg  [7:0] data_out,
    output wire       full,
    output wire       empty
);

    // Four storage locations, each 8 bits wide.
    reg [7:0] memory [0:3];

    // 2-bit pointers naturally wrap from 3 back to 0.
    reg [1:0] write_ptr;
    reg [1:0] read_ptr;

    // Occupancy count:
    // 0 = empty
    // 4 = full
    reg [2:0] count;

    integer i;

    assign empty = (count == 3'd0);
    assign full  = (count == 3'd4);


    always @(posedge clk or posedge reset) begin

        if (reset) begin

            write_ptr <= 2'd0;
            read_ptr  <= 2'd0;
            count     <= 3'd0;
            data_out  <= 8'h00;

            for (i = 0; i < 4; i = i + 1)
                memory[i] <= 8'h00;

        end
        else begin

            // Write operation.
            if (write_en && !full) begin
                memory[write_ptr] <= data_in;
                write_ptr <= write_ptr + 1'b1;
            end

            // Read operation.
            if (read_en && !empty) begin
                data_out <= memory[read_ptr];
                read_ptr <= read_ptr + 1'b1;
            end

            // Occupancy count update.
            case ({
                (write_en && !full),
                (read_en && !empty)
            })

                2'b10:
                    count <= count + 1'b1;

                2'b01:
                    count <= count - 1'b1;

                default:
                    count <= count;

            endcase

        end

    end

endmodule