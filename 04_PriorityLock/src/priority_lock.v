`timescale 1ns/1ps

module priority_lock (
    input  wire       clk,
    input  wire       reset,
    input  wire [3:0] request,
    output reg  [3:0] grant
);

    // Stores the requester that should receive
    // the highest priority during the next arbitration.
    reg [1:0] priority_pointer;

    reg [1:0] selected_requester;
    reg       grant_valid;


    // --------------------------------------------------
    // Combinational Round-Robin Arbitration Logic
    // --------------------------------------------------

    always @(*) begin

        grant              = 4'b0000;
        selected_requester = 2'b00;
        grant_valid        = 1'b0;

        case (priority_pointer)

            2'd0: begin

                if (request[0]) begin
                    grant              = 4'b0001;
                    selected_requester = 2'd0;
                    grant_valid        = 1'b1;
                end
                else if (request[1]) begin
                    grant              = 4'b0010;
                    selected_requester = 2'd1;
                    grant_valid        = 1'b1;
                end
                else if (request[2]) begin
                    grant              = 4'b0100;
                    selected_requester = 2'd2;
                    grant_valid        = 1'b1;
                end
                else if (request[3]) begin
                    grant              = 4'b1000;
                    selected_requester = 2'd3;
                    grant_valid        = 1'b1;
                end

            end


            2'd1: begin

                if (request[1]) begin
                    grant              = 4'b0010;
                    selected_requester = 2'd1;
                    grant_valid        = 1'b1;
                end
                else if (request[2]) begin
                    grant              = 4'b0100;
                    selected_requester = 2'd2;
                    grant_valid        = 1'b1;
                end
                else if (request[3]) begin
                    grant              = 4'b1000;
                    selected_requester = 2'd3;
                    grant_valid        = 1'b1;
                end
                else if (request[0]) begin
                    grant              = 4'b0001;
                    selected_requester = 2'd0;
                    grant_valid        = 1'b1;
                end

            end


            2'd2: begin

                if (request[2]) begin
                    grant              = 4'b0100;
                    selected_requester = 2'd2;
                    grant_valid        = 1'b1;
                end
                else if (request[3]) begin
                    grant              = 4'b1000;
                    selected_requester = 2'd3;
                    grant_valid        = 1'b1;
                end
                else if (request[0]) begin
                    grant              = 4'b0001;
                    selected_requester = 2'd0;
                    grant_valid        = 1'b1;
                end
                else if (request[1]) begin
                    grant              = 4'b0010;
                    selected_requester = 2'd1;
                    grant_valid        = 1'b1;
                end

            end


            default: begin

                if (request[3]) begin
                    grant              = 4'b1000;
                    selected_requester = 2'd3;
                    grant_valid        = 1'b1;
                end
                else if (request[0]) begin
                    grant              = 4'b0001;
                    selected_requester = 2'd0;
                    grant_valid        = 1'b1;
                end
                else if (request[1]) begin
                    grant              = 4'b0010;
                    selected_requester = 2'd1;
                    grant_valid        = 1'b1;
                end
                else if (request[2]) begin
                    grant              = 4'b0100;
                    selected_requester = 2'd2;
                    grant_valid        = 1'b1;
                end

            end

        endcase

    end


    // --------------------------------------------------
    // Priority Pointer Update
    //
    // After a successful grant, the next requester
    // receives highest priority.
    // --------------------------------------------------

    always @(posedge clk or posedge reset) begin

        if (reset) begin

            priority_pointer <= 2'd0;

        end
        else if (grant_valid) begin

            case (selected_requester)

                2'd0:
                    priority_pointer <= 2'd1;

                2'd1:
                    priority_pointer <= 2'd2;

                2'd2:
                    priority_pointer <= 2'd3;

                default:
                    priority_pointer <= 2'd0;

            endcase

        end

    end

endmodule