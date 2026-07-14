`timescale 1ns/1ps

module priority_lock_tb;

    reg clk;
    reg reset;

    reg [3:0] request;

    wire [3:0] grant;

    integer errors;


    priority_lock dut (
        .clk(clk),
        .reset(reset),
        .request(request),
        .grant(grant)
    );


    // 10 ns clock.
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    // Waveform generation.
    initial begin
        $dumpfile("sim/priority_lock.vcd");
        $dumpvars(0, priority_lock_tb);
    end


    // Apply request safely before active clock edge.
    task apply_request;

        input [3:0] request_value;

        begin

            @(negedge clk);

            request = request_value;

            #1;

        end

    endtask


    // Check current combinational grant.
    task check_grant;

        input [3:0] expected_grant;

        begin

            #1;

            if (grant !== expected_grant) begin

                $display(
                    "FAIL: request=%b expected=%b actual=%b",
                    request,
                    expected_grant,
                    grant
                );

                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: request=%b grant=%b",
                    request,
                    grant
                );

            end

        end

    endtask


    initial begin

        errors  = 0;
        reset   = 0;
        request = 4'b0000;


        // ==================================================
        // TEST 1: ASYNCHRONOUS RESET
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 1: ASYNCHRONOUS RESET");
        $display("---------------------------------------");

        #2;
        reset = 1;

        #1;

        if (dut.priority_pointer !== 2'd0) begin
            $display("FAIL: Priority pointer did not reset");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Priority pointer reset to requester 0");
        end

        @(negedge clk);
        reset = 0;


        // ==================================================
        // TEST 2: NO REQUESTS
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 2: NO REQUESTS");
        $display("---------------------------------------");

        apply_request(4'b0000);
        check_grant(4'b0000);


        // ==================================================
        // TEST 3: SINGLE REQUESTS
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 3: SINGLE REQUESTS");
        $display("---------------------------------------");

        apply_request(4'b0001);
        check_grant(4'b0001);

        @(posedge clk);
        #1;

        apply_request(4'b0010);
        check_grant(4'b0010);

        @(posedge clk);
        #1;

        apply_request(4'b0100);
        check_grant(4'b0100);

        @(posedge clk);
        #1;

        apply_request(4'b1000);
        check_grant(4'b1000);

        @(posedge clk);
        #1;


        // ==================================================
        // TEST 4: ALL REQUESTERS ACTIVE
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 4: ROUND-ROBIN WITH ALL REQUESTS");
        $display("---------------------------------------");

        // Pointer should currently be 0.

        apply_request(4'b1111);
        check_grant(4'b0001);

        @(posedge clk);
        #1;

        check_grant(4'b0010);

        @(posedge clk);
        #1;

        check_grant(4'b0100);

        @(posedge clk);
        #1;

        check_grant(4'b1000);

        @(posedge clk);
        #1;

        check_grant(4'b0001);


        // ==================================================
        // TEST 5: MULTIPLE SELECTIVE REQUESTS
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 5: SELECTIVE REQUESTS");
        $display("---------------------------------------");

        // Commit current requester 0 grant.
        @(posedge clk);
        #1;

        // Pointer becomes 1.
        // Active requesters: 0 and 2.
        // Search: 1 -> 2 -> 3 -> 0.
        // Therefore requester 2 wins.

        apply_request(4'b0101);
        check_grant(4'b0100);

        @(posedge clk);
        #1;

        // Pointer becomes 3.
        // Active requesters: 0 and 2.
        // Search: 3 -> 0 -> 1 -> 2.
        // Therefore requester 0 wins.

        check_grant(4'b0001);


        // ==================================================
        // TEST 6: FAIRNESS
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 6: FAIRNESS CHECK");
        $display("---------------------------------------");

        // Reset pointer before fairness test.

        #2;
        reset = 1;

        #1;

        @(negedge clk);
        reset = 0;

        request = 4'b1111;

        #1;
        check_grant(4'b0001);

        @(posedge clk);
        #1;
        check_grant(4'b0010);

        @(posedge clk);
        #1;
        check_grant(4'b0100);

        @(posedge clk);
        #1;
        check_grant(4'b1000);


        // ==================================================
        // TEST 7: ONE-HOT GRANT CHECK
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 7: ONE-HOT GRANT");
        $display("---------------------------------------");

        if ((grant != 4'b0000) &&
            ((grant & (grant - 1'b1)) != 4'b0000)) begin

            $display("FAIL: Grant is not one-hot");
            errors = errors + 1;

        end
        else begin

            $display("PASS: Grant output is one-hot");
        end


        // ==================================================
        // FINAL RESULT
        // ==================================================

        request = 4'b0000;

        #10;

        $display("=======================================");

        if (errors == 0)
            $display("ALL PRIORITYLOCK TESTS PASSED");
        else
            $display(
                "PRIORITYLOCK FAILED WITH %0d ERRORS",
                errors
            );

        $display("=======================================");

        $finish;

    end

endmodule