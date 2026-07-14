`timescale 1ns/1ps

module smart_counter_tb;

    reg clk;
    reg reset;
    reg load;
    reg enable;
    reg [7:0] data_in;

    wire [7:0] count;

    integer errors;

    smart_counter dut (
        .clk(clk),
        .reset(reset),
        .load(load),
        .enable(enable),
        .data_in(data_in),
        .count(count)
    );

    // Generate a 10 ns clock period.
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Generate waveform file.
    initial begin
        $dumpfile("sim/smart_counter.vcd");
        $dumpvars(0, smart_counter_tb);
    end

    initial begin

        errors  = 0;
        reset   = 0;
        load    = 0;
        enable  = 0;
        data_in = 8'h00;


        // TEST 1: ASYNCHRONOUS RESET

        $display("---------------------------------------");
        $display("TEST 1: ASYNCHRONOUS RESET");
        $display("---------------------------------------");

        #2;
        reset = 1;

        #1;

        if (count !== 8'h00) begin
            $display("FAIL: Async reset did not clear counter");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Async reset cleared counter");
        end

        #2;
        reset = 0;


        // TEST 2: HOLD BEHAVIOR

        $display("---------------------------------------");
        $display("TEST 2: HOLD BEHAVIOR");
        $display("---------------------------------------");

        @(posedge clk);
        #1;

        if (count !== 8'h00) begin
            $display("FAIL: Counter changed while disabled");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Counter held its value");
        end


        // TEST 3: ENABLE AND INCREMENT

        $display("---------------------------------------");
        $display("TEST 3: ENABLE AND INCREMENT");
        $display("---------------------------------------");

        enable = 1;

        repeat (5)
            @(posedge clk);

        #1;

        if (count !== 8'd5) begin
            $display(
                "FAIL: Expected count=5, actual count=%0d",
                count
            );

            errors = errors + 1;
        end
        else begin
            $display("PASS: Counter incremented five times");
        end

        enable = 0;


        // TEST 4: LOAD OPERATION

        $display("---------------------------------------");
        $display("TEST 4: LOAD OPERATION");
        $display("---------------------------------------");

        data_in = 8'hA5;
        load = 1;

        @(posedge clk);
        #1;

        load = 0;

        if (count !== 8'hA5) begin
            $display(
                "FAIL: Expected A5, actual=%h",
                count
            );

            errors = errors + 1;
        end
        else begin
            $display("PASS: Counter loaded A5");
        end


        // TEST 5: HOLD LOADED VALUE

        $display("---------------------------------------");
        $display("TEST 5: HOLD LOADED VALUE");
        $display("---------------------------------------");

        repeat (2)
            @(posedge clk);

        #1;

        if (count !== 8'hA5) begin
            $display("FAIL: Counter did not hold A5");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Counter held A5");
        end


        // TEST 6: LOAD PRIORITY OVER ENABLE

        $display("---------------------------------------");
        $display("TEST 6: LOAD PRIORITY OVER ENABLE");
        $display("---------------------------------------");

        data_in = 8'h55;
        load    = 1;
        enable  = 1;

        @(posedge clk);
        #1;

        load   = 0;
        enable = 0;

        if (count !== 8'h55) begin
            $display("FAIL: Load did not have priority");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Load has priority over enable");
        end


        // TEST 7: WRAP-AROUND

        $display("---------------------------------------");
        $display("TEST 7: COUNTER WRAP-AROUND");
        $display("---------------------------------------");

        data_in = 8'hFF;
        load    = 1;

        @(posedge clk);
        #1;

        load   = 0;
        enable = 1;

        @(posedge clk);
        #1;

        enable = 0;

        if (count !== 8'h00) begin
            $display("FAIL: Counter did not wrap FF to 00");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Counter wrapped FF to 00");
        end


        // TEST 8: ASYNC RESET BETWEEN CLOCK EDGES

        $display("---------------------------------------");
        $display("TEST 8: RESET BETWEEN CLOCK EDGES");
        $display("---------------------------------------");

        data_in = 8'hCC;
        load    = 1;

        @(posedge clk);
        #1;

        load = 0;

        // Assert reset away from the positive clock edge.
        #2;
        reset = 1;

        #1;

        if (count !== 8'h00) begin
            $display("FAIL: Async reset failed between clock edges");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Async reset worked between clock edges");
        end

        reset = 0;


        // FINAL RESULT

        #10;

        $display("=======================================");

        if (errors == 0)
            $display("ALL SMARTCOUNTER TESTS PASSED");
        else
            $display("SMARTCOUNTER FAILED WITH %0d ERRORS", errors);

        $display("=======================================");

        $finish;

    end

endmodule