`timescale 1ns/1ps

module sequence_sentinel_tb;

    reg clk;
    reg reset;
    reg serial_in;

    wire detected;

    integer errors;


    // --------------------------------------------------
    // DUT Instantiation
    // --------------------------------------------------

    sequence_sentinel dut (
        .clk(clk),
        .reset(reset),
        .serial_in(serial_in),
        .detected(detected)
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

        $dumpfile("sim/sequence_sentinel.vcd");

        $dumpvars(0, sequence_sentinel_tb);

    end


    // --------------------------------------------------
    // Task: Send One Serial Bit and Check Detection
    //
    // serial_in changes on the negative edge so that it
    // is stable before the DUT samples it on the next
    // positive clock edge.
    // --------------------------------------------------

    task send_bit_and_check;

        input bit_value;
        input expected_detected;

        begin

            @(negedge clk);

            serial_in = bit_value;

            @(posedge clk);

            #1;


            if (detected !== expected_detected) begin

                $display(
                    "FAIL: INPUT=%b STATE=%0d EXPECTED_DETECT=%b ACTUAL_DETECT=%b",
                    serial_in,
                    dut.current_state,
                    expected_detected,
                    detected
                );

                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: INPUT=%b STATE=%0d DETECT=%b",
                    serial_in,
                    dut.current_state,
                    detected
                );

            end

        end

    endtask


    // --------------------------------------------------
    // Task: Reset FSM Safely
    // --------------------------------------------------

    task reset_fsm;

        begin

            @(negedge clk);

            reset = 1;

            #1;


            if ((dut.current_state !== 3'd0) ||
                (detected !== 1'b0)) begin

                $display("FAIL: FSM reset state incorrect");

                errors = errors + 1;

            end


            @(negedge clk);

            reset = 0;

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


        #2;

        reset = 1;

        #1;


        if ((dut.current_state !== 3'd0) ||
            (detected !== 1'b0)) begin

            $display("FAIL: Asynchronous reset failed");

            errors = errors + 1;

        end
        else begin

            $display("PASS: FSM reset to IDLE state");

        end


        @(negedge clk);

        reset = 0;


        // ==================================================
        // TEST 2: STABLE ZERO INPUT
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 2: ZERO INPUTS");
        $display("---------------------------------------");


        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b0, 1'b0);


        // ==================================================
        // TEST 3: DETECT SINGLE 1011
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 3: DETECT SINGLE 1011");
        $display("---------------------------------------");


        reset_fsm();


        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b1, 1'b1);


        // ==================================================
        // TEST 4: DETECTED PULSE LASTS ONE CLOCK
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 4: DETECTED PULSE WIDTH");
        $display("---------------------------------------");


        // MATCH + input 1 -> S1

        send_bit_and_check(1'b1, 1'b0);


        if (detected !== 1'b0) begin

            $display("FAIL: detected lasted longer than one clock");

            errors = errors + 1;

        end
        else begin

            $display("PASS: detected pulse lasted one clock");

        end


        // ==================================================
        // TEST 5: WRONG SEQUENCE
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 5: WRONG SEQUENCE");
        $display("---------------------------------------");


        reset_fsm();


        // 1001 should not produce detection.

        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b1, 1'b0);


        // ==================================================
        // TEST 6: OVERLAPPING SEQUENCES
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 6: OVERLAPPING SEQUENCES");
        $display("---------------------------------------");


        reset_fsm();


        // Stream:
        //
        // 1 0 1 1 0 1 1
        //
        // First  1011 = bits 1-4
        // Second 1011 = bits 4-7
        //
        // The sequences share the final/first 1.

        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b1, 1'b1);

        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b1, 1'b1);


        // ==================================================
        // TEST 7: PARTIAL MATCH RECOVERY
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 7: PARTIAL MATCH RECOVERY");
        $display("---------------------------------------");


        reset_fsm();


        // Stream:
        //
        // 1 0 1 0 1 1
        //
        // After 1010, the final "10" remains useful.
        //
        // Therefore the final two input bits complete 1011.

        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b1, 1'b1);


        // ==================================================
        // TEST 8: REPEATED ONES
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 8: REPEATED ONES");
        $display("---------------------------------------");


        reset_fsm();


        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b1, 1'b0);


        // ==================================================
        // TEST 9: MULTIPLE SEPARATE SEQUENCES
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 9: MULTIPLE SEPARATE SEQUENCES");
        $display("---------------------------------------");


        reset_fsm();


        // First 1011.

        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b1, 1'b1);


        // Noise: 000.

        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b0, 1'b0);


        // Second 1011.

        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b1, 1'b1);


        // ==================================================
        // TEST 10: ASYNC RESET DURING PARTIAL MATCH
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 10: RESET DURING PARTIAL MATCH");
        $display("---------------------------------------");


        reset_fsm();


        // Reach S101.

        send_bit_and_check(1'b1, 1'b0);
        send_bit_and_check(1'b0, 1'b0);
        send_bit_and_check(1'b1, 1'b0);


        // Assert asynchronous reset away from positive edge.

        #2;

        reset = 1;

        #1;


        if ((dut.current_state !== 3'd0) ||
            (detected !== 1'b0)) begin

            $display(
                "FAIL: Reset did not clear partial match"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Reset cleared partial match immediately"
            );

        end


        @(negedge clk);

        reset = 0;


        // ==================================================
        // TEST 11: SAFE DEFAULT STATE RECOVERY
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 11: SAFE DEFAULT STATE");
        $display("---------------------------------------");


        // Force illegal state for one simulation check.

        @(negedge clk);

        dut.current_state = 3'b111;

        #1;


        if (dut.next_state !== 3'd0) begin

            $display(
                "FAIL: Illegal state did not recover toward IDLE"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Illegal state recovers toward IDLE"
            );

        end


        // Restore DUT using reset.

        reset = 1;

        #1;

        reset = 0;


        // ==================================================
        // FINAL RESULT
        // ==================================================

        #10;


        $display("=======================================");


        if (errors == 0) begin

            $display(
                "ALL SEQUENCESENTINEL TESTS PASSED"
            );

        end
        else begin

            $display(
                "SEQUENCESENTINEL FAILED WITH %0d ERRORS",
                errors
            );

        end


        $display("=======================================");


        $finish;

    end

endmodule