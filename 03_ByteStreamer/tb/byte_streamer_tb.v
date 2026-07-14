`timescale 1ns/1ps

module byte_streamer_tb;

    reg clk;
    reg reset;
    reg serial_in;

    wire [7:0] parallel_out;

    integer errors;


    // DUT instantiation
    byte_streamer dut (
        .clk(clk),
        .reset(reset),
        .serial_in(serial_in),
        .parallel_out(parallel_out)
    );


    // --------------------------------------------------
    // Clock Generation
    // 10 ns clock period
    // --------------------------------------------------

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    // --------------------------------------------------
    // Waveform Generation
    // --------------------------------------------------

    initial begin
        $dumpfile("sim/byte_streamer.vcd");
        $dumpvars(0, byte_streamer_tb);
    end


    // --------------------------------------------------
    // Task: Send One Serial Bit
    //
    // serial_in is changed on the falling clock edge.
    // This ensures it is stable before the next rising
    // edge, when the DUT shifts the bit.
    // --------------------------------------------------

    task send_bit;

        input bit_value;

        begin

            @(negedge clk);

            serial_in = bit_value;

            @(posedge clk);

            #1;

        end

    endtask


    // --------------------------------------------------
    // Main Test Sequence
    // --------------------------------------------------

    initial begin

        errors    = 0;
        reset     = 0;
        serial_in = 0;


        // ==================================================
        // TEST 1: ASYNCHRONOUS RESET
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 1: ASYNCHRONOUS RESET");
        $display("---------------------------------------");


        // Assert reset between clock edges.

        #2;

        reset = 1;

        #1;


        if (parallel_out !== 8'h00) begin

            $display(
                "FAIL: Reset did not clear shift register"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Reset cleared shift register"
            );

        end


        // Deassert reset on falling edge to avoid
        // race condition with the positive clock edge.

        @(negedge clk);

        reset = 0;



        // ==================================================
        // TEST 2: SHIFT ONE BIT
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 2: SHIFT ONE BIT");
        $display("---------------------------------------");


        send_bit(1'b1);


        if (parallel_out !== 8'h01) begin

            $display(
                "FAIL: Expected 01, actual=%h",
                parallel_out
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: One bit shifted correctly"
            );

        end



        // ==================================================
        // RESET BEFORE NEXT TEST
        // ==================================================

        #2;

        reset = 1;

        #1;


        if (parallel_out !== 8'h00) begin

            $display(
                "FAIL: Reset before A5 test failed"
            );

            errors = errors + 1;

        end


        @(negedge clk);

        reset = 0;



        // ==================================================
        // TEST 3: RECEIVE BYTE A5
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 3: RECEIVE BYTE A5");
        $display("---------------------------------------");


        // A5 = 10100101
        //
        // Bits transmitted MSB first:
        //
        // 1 0 1 0 0 1 0 1


        send_bit(1'b1);

        send_bit(1'b0);

        send_bit(1'b1);

        send_bit(1'b0);

        send_bit(1'b0);

        send_bit(1'b1);

        send_bit(1'b0);

        send_bit(1'b1);


        if (parallel_out !== 8'hA5) begin

            $display(
                "FAIL: Expected A5, actual=%h",
                parallel_out
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Received byte A5 correctly"
            );

        end



        // ==================================================
        // TEST 4: CONTINUOUS SHIFTING
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 4: CONTINUOUS SHIFTING");
        $display("---------------------------------------");


        // Current value:
        //
        // A5 = 10100101
        //
        // Shift in 1:
        //
        // 01001011 = 4B


        send_bit(1'b1);


        if (parallel_out !== 8'h4B) begin

            $display(
                "FAIL: Expected 4B, actual=%h",
                parallel_out
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Continuous shifting works"
            );

        end



        // ==================================================
        // RESET BEFORE NEXT TEST
        // ==================================================

        #2;

        reset = 1;

        #1;


        @(negedge clk);

        reset = 0;



        // ==================================================
        // TEST 5: RECEIVE BYTE 3C
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 5: RECEIVE BYTE 3C");
        $display("---------------------------------------");


        // 3C = 00111100
        //
        // Bits transmitted MSB first:
        //
        // 0 0 1 1 1 1 0 0


        send_bit(1'b0);

        send_bit(1'b0);

        send_bit(1'b1);

        send_bit(1'b1);

        send_bit(1'b1);

        send_bit(1'b1);

        send_bit(1'b0);

        send_bit(1'b0);


        if (parallel_out !== 8'h3C) begin

            $display(
                "FAIL: Expected 3C, actual=%h",
                parallel_out
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Received byte 3C correctly"
            );

        end



        // ==================================================
        // RESET BEFORE NEXT TEST
        // ==================================================

        #2;

        reset = 1;

        #1;


        @(negedge clk);

        reset = 0;



        // ==================================================
        // TEST 6: RECEIVE FF
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 6: RECEIVE FF");
        $display("---------------------------------------");


        repeat (8) begin

            send_bit(1'b1);

        end


        if (parallel_out !== 8'hFF) begin

            $display(
                "FAIL: Expected FF, actual=%h",
                parallel_out
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Received FF correctly"
            );

        end



        // ==================================================
        // TEST 7: RECEIVE 00
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 7: RECEIVE 00");
        $display("---------------------------------------");


        // No reset is performed here.
        //
        // This verifies that eight zero bits can
        // completely shift the previous FF value out.


        repeat (8) begin

            send_bit(1'b0);

        end


        if (parallel_out !== 8'h00) begin

            $display(
                "FAIL: Expected 00, actual=%h",
                parallel_out
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Received 00 correctly"
            );

        end



        // ==================================================
        // TEST 8: ASYNCHRONOUS RESET BETWEEN CLOCK EDGES
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 8: RESET BETWEEN CLOCK EDGES");
        $display("---------------------------------------");


        // First load some non-zero data.

        send_bit(1'b1);

        send_bit(1'b0);

        send_bit(1'b1);


        // Wait away from the positive clock edge.

        #2;

        reset = 1;

        #1;


        if (parallel_out !== 8'h00) begin

            $display(
                "FAIL: Async reset failed between clock edges"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Async reset worked between clock edges"
            );

        end


        reset = 0;



        // ==================================================
        // FINAL RESULT
        // ==================================================

        #10;


        $display("=======================================");


        if (errors == 0) begin

            $display(
                "ALL BYTESTREAMER TESTS PASSED"
            );

        end
        else begin

            $display(
                "BYTESTREAMER FAILED WITH %0d ERRORS",
                errors
            );

        end


        $display("=======================================");


        $finish;

    end


endmodule