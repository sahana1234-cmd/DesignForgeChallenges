`timescale 1ns/1ps

module edge_guard_tb;

    reg clk;
    reg reset;
    reg signal_in;

    wire rising_edge;
    wire falling_edge;
    wire any_edge;

    integer errors;


    // --------------------------------------------------
    // DUT Instantiation
    // --------------------------------------------------

    edge_guard dut (
        .clk(clk),
        .reset(reset),
        .signal_in(signal_in),
        .rising_edge(rising_edge),
        .falling_edge(falling_edge),
        .any_edge(any_edge)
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

        $dumpfile("sim/edge_guard.vcd");

        $dumpvars(0, edge_guard_tb);

    end


    // --------------------------------------------------
    // Task: Apply Input and Check Outputs
    //
    // Input changes on the negative clock edge.
    // It is therefore stable before the DUT samples it
    // on the next positive clock edge.
    // --------------------------------------------------

    task apply_and_check;

        input new_signal;

        input expected_rising;
        input expected_falling;
        input expected_any;

        begin

            @(negedge clk);

            signal_in = new_signal;

            @(posedge clk);

            #1;


            if ((rising_edge  !== expected_rising)  ||
                (falling_edge !== expected_falling) ||
                (any_edge     !== expected_any)) begin


                $display(
                    "FAIL: IN=%b RISE=%b FALL=%b ANY=%b",
                    signal_in,
                    rising_edge,
                    falling_edge,
                    any_edge
                );


                $display(
                    "      EXPECTED RISE=%b FALL=%b ANY=%b",
                    expected_rising,
                    expected_falling,
                    expected_any
                );


                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: IN=%b RISE=%b FALL=%b ANY=%b",
                    signal_in,
                    rising_edge,
                    falling_edge,
                    any_edge
                );

            end

        end

    endtask


    // --------------------------------------------------
    // Main Test Sequence
    // --------------------------------------------------

    initial begin

        errors    = 0;
        reset     = 0;
        signal_in = 0;


        // ==================================================
        // TEST 1: ASYNCHRONOUS RESET
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 1: ASYNCHRONOUS RESET");
        $display("---------------------------------------");


        #2;

        reset = 1;

        #1;


        if ((rising_edge !== 1'b0) ||
            (falling_edge !== 1'b0) ||
            (any_edge !== 1'b0) ||
            (dut.previous_signal !== 1'b0)) begin

            $display("FAIL: Reset state incorrect");

            errors = errors + 1;

        end
        else begin

            $display("PASS: Edge detector reset correctly");

        end


        @(negedge clk);

        reset = 0;


        // ==================================================
        // TEST 2: STABLE LOW INPUT
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 2: STABLE LOW INPUT");
        $display("---------------------------------------");


        apply_and_check(
            1'b0,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 3: RISING EDGE
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 3: RISING EDGE");
        $display("---------------------------------------");


        apply_and_check(
            1'b1,
            1'b1,
            1'b0,
            1'b1
        );


        // ==================================================
        // TEST 4: RISING PULSE LASTS ONE CLOCK
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 4: RISING PULSE WIDTH");
        $display("---------------------------------------");


        // Input remains high.
        // Therefore no new edge should be detected.

        apply_and_check(
            1'b1,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 5: STABLE HIGH INPUT
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 5: STABLE HIGH INPUT");
        $display("---------------------------------------");


        apply_and_check(
            1'b1,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 6: FALLING EDGE
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 6: FALLING EDGE");
        $display("---------------------------------------");


        apply_and_check(
            1'b0,
            1'b0,
            1'b1,
            1'b1
        );


        // ==================================================
        // TEST 7: FALLING PULSE LASTS ONE CLOCK
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 7: FALLING PULSE WIDTH");
        $display("---------------------------------------");


        apply_and_check(
            1'b0,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 8: MULTIPLE TRANSITIONS
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 8: MULTIPLE TRANSITIONS");
        $display("---------------------------------------");


        // 0 -> 1

        apply_and_check(
            1'b1,
            1'b1,
            1'b0,
            1'b1
        );


        // 1 -> 0

        apply_and_check(
            1'b0,
            1'b0,
            1'b1,
            1'b1
        );


        // 0 -> 1

        apply_and_check(
            1'b1,
            1'b1,
            1'b0,
            1'b1
        );


        // Stable 1

        apply_and_check(
            1'b1,
            1'b0,
            1'b0,
            1'b0
        );


        // 1 -> 0

        apply_and_check(
            1'b0,
            1'b0,
            1'b1,
            1'b1
        );


        // ==================================================
        // TEST 9: ASYNCHRONOUS RESET WHILE INPUT HIGH
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 9: ASYNC RESET WHILE INPUT HIGH");
        $display("---------------------------------------");


        // First produce a rising edge and leave input high.

        apply_and_check(
            1'b1,
            1'b1,
            1'b0,
            1'b1
        );


        // Assert reset away from positive edge.

        #2;

        reset = 1;

        #1;


        if ((rising_edge !== 1'b0) ||
            (falling_edge !== 1'b0) ||
            (any_edge !== 1'b0) ||
            (dut.previous_signal !== 1'b0)) begin

            $display(
                "FAIL: Async reset did not clear detector state"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Async reset cleared detector state"
            );

        end


       // ==================================================
// TEST 10: INPUT HIGH AFTER RESET
// ==================================================

$display("---------------------------------------");
$display("TEST 10: HIGH INPUT AFTER RESET");
$display("---------------------------------------");


// We are currently between clock edges with reset = 1.
//
// signal_in is already high and previous_signal was
// asynchronously cleared to zero.
//
// Deassert reset on a falling edge, then check the
// immediately following rising edge directly.

@(negedge clk);

reset = 0;


// The next positive edge is the FIRST sample after reset.

@(posedge clk);

#1;


if ((rising_edge  !== 1'b1) ||
    (falling_edge !== 1'b0) ||
    (any_edge     !== 1'b1)) begin

    $display(
        "FAIL: First high sample after reset RISE=%b FALL=%b ANY=%b",
        rising_edge,
        falling_edge,
        any_edge
    );

    errors = errors + 1;

end
else begin

    $display(
        "PASS: High input detected as rising edge after reset"
    );

end


// Keep signal high for another clock.
//
// No new transition should occur.

@(posedge clk);

#1;


if ((rising_edge  !== 1'b0) ||
    (falling_edge !== 1'b0) ||
    (any_edge     !== 1'b0)) begin

    $display(
        "FAIL: Edge pulse lasted longer than one clock"
    );

    errors = errors + 1;

end
else begin

    $display(
        "PASS: Edge outputs cleared on next clock"
    );

end

        // Next high sample should produce no pulse.

        apply_and_check(
            1'b1,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 11: OUTPUTS ARE MUTUALLY EXCLUSIVE
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 11: MUTUAL EXCLUSION");
        $display("---------------------------------------");


        if (rising_edge && falling_edge) begin

            $display(
                "FAIL: Rising and falling outputs active together"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Rising and falling outputs are mutually exclusive"
            );

        end


        // ==================================================
        // FINAL RESULT
        // ==================================================

        #10;


        $display("=======================================");


        if (errors == 0) begin

            $display("ALL EDGEGUARD TESTS PASSED");

        end
        else begin

            $display(
                "EDGEGUARD FAILED WITH %0d ERRORS",
                errors
            );

        end


        $display("=======================================");


        $finish;

    end

endmodule