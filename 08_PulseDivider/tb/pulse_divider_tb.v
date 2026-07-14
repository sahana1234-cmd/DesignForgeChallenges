`timescale 1ns/1ps

module pulse_divider_tb;

    reg clk;
    reg reset;

    reg [7:0] divide_value;

    wire pulse_out;

    integer errors;
    integer cycle_number;


    // --------------------------------------------------
    // DUT Instantiation
    // --------------------------------------------------

    pulse_divider dut (
        .clk(clk),
        .reset(reset),
        .divide_value(divide_value),
        .pulse_out(pulse_out)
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

        $dumpfile("sim/pulse_divider.vcd");

        $dumpvars(0, pulse_divider_tb);

    end


    // --------------------------------------------------
    // Task: Apply Asynchronous Reset
    // --------------------------------------------------

    task apply_reset;

        begin

            // Assert reset away from positive clock edge.

            @(negedge clk);

            reset = 1;

            #1;


            if ((pulse_out !== 1'b0) ||
                (dut.count !== 8'h00)) begin

                $display("FAIL: Reset state incorrect");

                errors = errors + 1;

            end


            @(negedge clk);

            reset = 0;

        end

    endtask


    // --------------------------------------------------
    // Task: Check One Clock Cycle
    // --------------------------------------------------

    task check_cycle;

        input expected_pulse;

        begin

            @(posedge clk);

            #1;


            if (pulse_out !== expected_pulse) begin

                $display(
                    "FAIL: cycle=%0d divide=%0d count=%0d expected_pulse=%b actual_pulse=%b",
                    cycle_number,
                    divide_value,
                    dut.count,
                    expected_pulse,
                    pulse_out
                );

                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: cycle=%0d divide=%0d count=%0d pulse=%b",
                    cycle_number,
                    divide_value,
                    dut.count,
                    pulse_out
                );

            end


            cycle_number = cycle_number + 1;

        end

    endtask


    // --------------------------------------------------
    // Main Test Sequence
    // --------------------------------------------------

    initial begin

        errors       = 0;
        cycle_number = 1;

        reset        = 0;
        divide_value = 8'd0;


        // ==================================================
        // TEST 1: ASYNCHRONOUS RESET
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 1: ASYNCHRONOUS RESET");
        $display("---------------------------------------");


        #2;

        reset = 1;

        #1;


        if ((pulse_out !== 1'b0) ||
            (dut.count !== 8'h00)) begin

            $display("FAIL: Asynchronous reset failed");

            errors = errors + 1;

        end
        else begin

            $display("PASS: Divider reset correctly");

        end


        @(negedge clk);

        reset = 0;


        // ==================================================
        // TEST 2: DIVIDE VALUE ZERO
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 2: DIVIDE VALUE ZERO");
        $display("---------------------------------------");


        divide_value = 8'd0;

        cycle_number = 1;


        repeat (4) begin

            check_cycle(1'b0);

        end


        if (dut.count !== 8'h00) begin

            $display("FAIL: Counter changed while divider disabled");

            errors = errors + 1;

        end
        else begin

            $display("PASS: divide_value=0 disables divider");

        end


        // ==================================================
        // TEST 3: DIVIDE BY 1
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 3: DIVIDE BY 1");
        $display("---------------------------------------");


        apply_reset();

        divide_value = 8'd1;

        cycle_number = 1;


        repeat (5) begin

            check_cycle(1'b1);

        end


        // ==================================================
        // TEST 4: DIVIDE BY 2
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 4: DIVIDE BY 2");
        $display("---------------------------------------");


        apply_reset();

        divide_value = 8'd2;

        cycle_number = 1;


        check_cycle(1'b0);
        check_cycle(1'b1);

        check_cycle(1'b0);
        check_cycle(1'b1);

        check_cycle(1'b0);
        check_cycle(1'b1);


        // ==================================================
        // TEST 5: DIVIDE BY 4
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 5: DIVIDE BY 4");
        $display("---------------------------------------");


        apply_reset();

        divide_value = 8'd4;

        cycle_number = 1;


        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b1);

        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b1);


        // ==================================================
        // TEST 6: ONE-CLOCK PULSE WIDTH
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 6: ONE-CLOCK PULSE WIDTH");
        $display("---------------------------------------");


        // Continue divide-by-4 operation.
        //
        // Previous test ended with a pulse and count=0.

        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b1);
        check_cycle(1'b0);


        if (pulse_out !== 1'b0) begin

            $display("FAIL: Output pulse lasted too long");

            errors = errors + 1;

        end
        else begin

            $display("PASS: Output pulse lasts one clock cycle");

        end


        // ==================================================
        // TEST 7: DIVIDE BY 5
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 7: DIVIDE BY 5");
        $display("---------------------------------------");


        apply_reset();

        divide_value = 8'd5;

        cycle_number = 1;


        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b1);

        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b1);


        // ==================================================
        // TEST 8: ASYNCHRONOUS RESET DURING COUNTING
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 8: ASYNC RESET DURING COUNTING");
        $display("---------------------------------------");


        apply_reset();

        divide_value = 8'd4;

        cycle_number = 1;


        check_cycle(1'b0);
        check_cycle(1'b0);


        // Counter should now be 2.

        #2;

        reset = 1;

        #1;


        if ((dut.count !== 8'h00) ||
            (pulse_out !== 1'b0)) begin

            $display(
                "FAIL: Async reset failed during counting"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Async reset cleared divider during counting"
            );

        end


        @(negedge clk);

        reset = 0;


        // Verify counting restarts from zero.

        cycle_number = 1;

        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b1);


        // ==================================================
        // TEST 9: CHANGE DIVIDE VALUE WHILE RUNNING
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 9: CHANGE DIVIDE VALUE");
        $display("---------------------------------------");


        apply_reset();

        divide_value = 8'd4;

        cycle_number = 1;


        check_cycle(1'b0);
        check_cycle(1'b0);


        // Change the divider value safely on falling edge.
        //
        // Current count = 2.
        //
        // Changing to divide_value=3 means the next
        // positive edge should generate a pulse because
        // count == divide_value - 1.

        @(negedge clk);

        divide_value = 8'd3;


        check_cycle(1'b1);

        check_cycle(1'b0);
        check_cycle(1'b0);
        check_cycle(1'b1);


        // ==================================================
        // TEST 10: DISABLE WHILE RUNNING
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 10: DISABLE WHILE RUNNING");
        $display("---------------------------------------");


        apply_reset();

        divide_value = 8'd4;

        cycle_number = 1;


        check_cycle(1'b0);
        check_cycle(1'b0);


        @(negedge clk);

        divide_value = 8'd0;


        check_cycle(1'b0);


        if ((dut.count !== 8'h00) ||
            (pulse_out !== 1'b0)) begin

            $display(
                "FAIL: Divider did not enter disabled state"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Divider disabled and counter cleared"
            );

        end


        check_cycle(1'b0);
        check_cycle(1'b0);


        // ==================================================
        // FINAL RESULT
        // ==================================================

        #10;


        $display("=======================================");


        if (errors == 0) begin

            $display("ALL PULSEDIVIDER TESTS PASSED");

        end
        else begin

            $display(
                "PULSEDIVIDER FAILED WITH %0d ERRORS",
                errors
            );

        end


        $display("=======================================");


        $finish;

    end

endmodule