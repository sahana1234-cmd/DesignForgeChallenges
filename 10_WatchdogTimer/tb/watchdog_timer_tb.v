`timescale 1ns/1ps

module watchdog_timer_tb;

    reg clk;
    reg reset;
    reg kick;

    reg [7:0] timeout_value;

    wire timeout;

    integer errors;


    // --------------------------------------------------
    // DUT Instantiation
    // --------------------------------------------------

    watchdog_timer dut (
        .clk(clk),
        .reset(reset),
        .kick(kick),
        .timeout_value(timeout_value),
        .timeout(timeout)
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

        $dumpfile("sim/watchdog_timer.vcd");

        $dumpvars(0, watchdog_timer_tb);

    end


    // --------------------------------------------------
    // Task: Check One Clock
    // --------------------------------------------------

    task check_clock;

        input [7:0] expected_count;
        input expected_timeout;

        begin

            @(posedge clk);

            #1;


            if ((dut.count !== expected_count) ||
                (timeout !== expected_timeout)) begin

                $display(
                    "FAIL: count=%0d timeout=%b EXPECTED count=%0d timeout=%b",
                    dut.count,
                    timeout,
                    expected_count,
                    expected_timeout
                );

                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: count=%0d timeout=%b",
                    dut.count,
                    timeout
                );

            end

        end

    endtask


    // --------------------------------------------------
    // Task: Apply Reset
    // --------------------------------------------------

    task apply_reset;

        begin

            @(negedge clk);

            reset = 1;

            #1;


            if ((dut.count !== 8'h00) ||
                (timeout !== 1'b0)) begin

                $display("FAIL: Reset state incorrect");

                errors = errors + 1;

            end


            @(negedge clk);

            reset = 0;

        end

    endtask


    // --------------------------------------------------
    // Task: Apply One Kick
    // --------------------------------------------------

    task apply_kick;

        begin

            @(negedge clk);

            kick = 1;


            @(posedge clk);

            #1;


            if ((dut.count !== 8'h00) ||
                (timeout !== 1'b0)) begin

                $display(
                    "FAIL: Kick did not clear watchdog"
                );

                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: Kick cleared watchdog"
                );

            end


            @(negedge clk);

            kick = 0;

        end

    endtask


    // --------------------------------------------------
    // Main Test Sequence
    // --------------------------------------------------

    initial begin

        errors        = 0;
        reset         = 0;
        kick          = 0;
        timeout_value = 0;


        // ==================================================
        // TEST 1: ASYNCHRONOUS RESET
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 1: ASYNCHRONOUS RESET");
        $display("---------------------------------------");


        #2;

        reset = 1;

        #1;


        if ((dut.count !== 8'h00) ||
            (timeout !== 1'b0)) begin

            $display(
                "FAIL: Asynchronous reset failed"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Watchdog reset correctly"
            );

        end


        @(negedge clk);

        reset = 0;


        // ==================================================
        // TEST 2: DISABLED MODE
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 2: DISABLED MODE");
        $display("---------------------------------------");


        timeout_value = 8'd0;


        check_clock(8'd0, 1'b0);
        check_clock(8'd0, 1'b0);
        check_clock(8'd0, 1'b0);


        $display(
            "PASS: Watchdog remains inactive when disabled"
        );


        // ==================================================
        // TEST 3: TIMEOUT VALUE 4
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 3: TIMEOUT VALUE 4");
        $display("---------------------------------------");


        apply_reset();

        timeout_value = 8'd4;


        check_clock(8'd1, 1'b0);
        check_clock(8'd2, 1'b0);
        check_clock(8'd3, 1'b0);
        check_clock(8'd0, 1'b1);


        // ==================================================
        // TEST 4: TIMEOUT REMAINS ASSERTED
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 4: TIMEOUT LATCH");
        $display("---------------------------------------");


        check_clock(8'd0, 1'b1);
        check_clock(8'd0, 1'b1);


        if (timeout !== 1'b1) begin

            $display(
                "FAIL: Timeout did not remain asserted"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Timeout remains asserted"
            );

        end


        // ==================================================
        // TEST 5: KICK CLEARS ACTIVE TIMEOUT
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 5: KICK CLEARS TIMEOUT");
        $display("---------------------------------------");


        apply_kick();


        // Counting restarts.

        check_clock(8'd1, 1'b0);
        check_clock(8'd2, 1'b0);


        // ==================================================
        // TEST 6: KICK BEFORE TIMEOUT
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 6: PERIODIC KICK");
        $display("---------------------------------------");


        apply_reset();

        timeout_value = 8'd4;


        check_clock(8'd1, 1'b0);
        check_clock(8'd2, 1'b0);


        apply_kick();


        check_clock(8'd1, 1'b0);
        check_clock(8'd2, 1'b0);
        check_clock(8'd3, 1'b0);


        apply_kick();


        check_clock(8'd1, 1'b0);


        if (timeout !== 1'b0) begin

            $display(
                "FAIL: Periodic kick did not prevent timeout"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Periodic kick prevents timeout"
            );

        end


        // ==================================================
        // TEST 7: TIMEOUT VALUE 1
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 7: TIMEOUT VALUE 1");
        $display("---------------------------------------");


        apply_reset();

        timeout_value = 8'd1;


        check_clock(8'd0, 1'b1);


        if (timeout !== 1'b1) begin

            $display(
                "FAIL: timeout_value=1 failed"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: timeout_value=1 times out immediately"
            );

        end


        // ==================================================
        // TEST 8: RESET CLEARS ACTIVE TIMEOUT
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 8: RESET CLEARS ACTIVE TIMEOUT");
        $display("---------------------------------------");


        #2;

        reset = 1;

        #1;


        if ((dut.count !== 8'd0) ||
            (timeout !== 1'b0)) begin

            $display(
                "FAIL: Reset did not clear active timeout"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Reset cleared active timeout immediately"
            );

        end


        @(negedge clk);

        reset = 0;


        // ==================================================
        // TEST 9: DISABLE ACTIVE WATCHDOG
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 9: DISABLE ACTIVE WATCHDOG");
        $display("---------------------------------------");


        timeout_value = 8'd4;


        check_clock(8'd1, 1'b0);
        check_clock(8'd2, 1'b0);


        @(negedge clk);

        timeout_value = 8'd0;


        check_clock(8'd0, 1'b0);
        check_clock(8'd0, 1'b0);


        if ((dut.count !== 8'd0) ||
            (timeout !== 1'b0)) begin

            $display(
                "FAIL: Disabled watchdog state incorrect"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Disabling watchdog clears state"
            );

        end


        // ==================================================
        // TEST 10: ASYNC RESET DURING COUNTING
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 10: RESET DURING COUNTING");
        $display("---------------------------------------");


        apply_reset();

        timeout_value = 8'd5;


        check_clock(8'd1, 1'b0);
        check_clock(8'd2, 1'b0);
        check_clock(8'd3, 1'b0);


        #2;

        reset = 1;

        #1;


        if ((dut.count !== 8'd0) ||
            (timeout !== 1'b0)) begin

            $display(
                "FAIL: Async reset failed during counting"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Async reset cleared watchdog during counting"
            );

        end


        @(negedge clk);

        reset = 0;


        // ==================================================
        // TEST 11: KICK PRIORITY AT TERMINAL COUNT
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 11: KICK AT TERMINAL COUNT");
        $display("---------------------------------------");


        apply_reset();

        timeout_value = 8'd4;


        check_clock(8'd1, 1'b0);
        check_clock(8'd2, 1'b0);
        check_clock(8'd3, 1'b0);


        // Without a kick, the next positive edge would
        // assert timeout.
        //
        // Apply kick before that edge.

        apply_kick();


        if ((dut.count !== 8'd0) ||
            (timeout !== 1'b0)) begin

            $display(
                "FAIL: Kick lost priority at terminal count"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Kick prevents timeout at terminal count"
            );

        end


        // ==================================================
        // TEST 12: CHANGE TIMEOUT VALUE WHILE COUNTING
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 12: CHANGE TIMEOUT VALUE");
        $display("---------------------------------------");


        apply_reset();

        timeout_value = 8'd5;


        check_clock(8'd1, 1'b0);
        check_clock(8'd2, 1'b0);


        // Current count = 2.
        //
        // Change timeout_value to 3.
        //
        // Since terminal count is timeout_value - 1 = 2,
        // the next positive edge should assert timeout.

        @(negedge clk);

        timeout_value = 8'd3;


        check_clock(8'd0, 1'b1);


        if (timeout !== 1'b1) begin

            $display(
                "FAIL: Runtime timeout change not handled"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Runtime timeout change handled correctly"
            );

        end


        // ==================================================
        // FINAL RESULT
        // ==================================================

        #10;


        $display("=======================================");


        if (errors == 0) begin

            $display(
                "ALL WATCHDOGTIMER TESTS PASSED"
            );

        end
        else begin

            $display(
                "WATCHDOGTIMER FAILED WITH %0d ERRORS",
                errors
            );

        end


        $display("=======================================");


        $finish;

    end

endmodule