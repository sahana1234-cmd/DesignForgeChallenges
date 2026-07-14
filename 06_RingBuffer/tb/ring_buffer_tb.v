`timescale 1ns/1ps

module ring_buffer_tb;

    reg clk;
    reg reset;
    reg write_en;
    reg read_en;
    reg [7:0] data_in;

    wire [7:0] data_out;
    wire full;
    wire empty;

    integer errors;


    ring_buffer dut (
        .clk(clk),
        .reset(reset),
        .write_en(write_en),
        .read_en(read_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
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
        $dumpfile("sim/ring_buffer.vcd");
        $dumpvars(0, ring_buffer_tb);
    end


    // --------------------------------------------------
    // Task: Write One Byte
    // --------------------------------------------------

    task write_byte;

        input [7:0] value;

        begin

            @(negedge clk);

            data_in  = value;
            write_en = 1;
            read_en  = 0;

            @(posedge clk);
            #1;

            @(negedge clk);

            write_en = 0;

        end

    endtask


    // --------------------------------------------------
    // Task: Read and Check One Byte
    // --------------------------------------------------

    task read_and_check;

        input [7:0] expected_value;

        begin

            @(negedge clk);

            write_en = 0;
            read_en  = 1;

            @(posedge clk);
            #1;

            if (data_out !== expected_value) begin

                $display(
                    "FAIL: Expected read=%h actual=%h",
                    expected_value,
                    data_out
                );

                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: Read value %h",
                    data_out
                );

            end

            @(negedge clk);

            read_en = 0;

        end

    endtask


    initial begin

        errors   = 0;
        reset    = 0;
        write_en = 0;
        read_en  = 0;
        data_in  = 8'h00;


        // ==================================================
        // TEST 1: ASYNCHRONOUS RESET
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 1: ASYNCHRONOUS RESET");
        $display("---------------------------------------");

        #2;
        reset = 1;

        #1;

        if ((empty !== 1'b1) ||
            (full !== 1'b0) ||
            (dut.count !== 3'd0) ||
            (dut.write_ptr !== 2'd0) ||
            (dut.read_ptr !== 2'd0)) begin

            $display("FAIL: Reset state incorrect");
            errors = errors + 1;

        end
        else begin

            $display("PASS: FIFO reset to empty state");

        end

        @(negedge clk);
        reset = 0;


        // ==================================================
        // TEST 2: WRITE ONE VALUE
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 2: WRITE ONE VALUE");
        $display("---------------------------------------");

        write_byte(8'hA1);

        if ((empty !== 1'b0) ||
            (full !== 1'b0) ||
            (dut.count !== 3'd1)) begin

            $display("FAIL: FIFO state incorrect after one write");
            errors = errors + 1;

        end
        else begin

            $display("PASS: One value stored correctly");

        end


        // ==================================================
        // TEST 3: READ ONE VALUE
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 3: READ ONE VALUE");
        $display("---------------------------------------");

        read_and_check(8'hA1);

        if ((empty !== 1'b1) ||
            (dut.count !== 3'd0)) begin

            $display("FAIL: FIFO should be empty after read");
            errors = errors + 1;

        end
        else begin

            $display("PASS: FIFO empty after reading stored value");

        end


        // ==================================================
        // TEST 4: FIFO ORDER
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 4: FIFO ORDER");
        $display("---------------------------------------");

        write_byte(8'h11);
        write_byte(8'h22);
        write_byte(8'h33);

        read_and_check(8'h11);
        read_and_check(8'h22);
        read_and_check(8'h33);

        if (empty !== 1'b1) begin
            $display("FAIL: FIFO not empty after FIFO-order test");
            errors = errors + 1;
        end
        else begin
            $display("PASS: FIFO ordering verified");
        end


        // ==================================================
        // TEST 5: FULL FLAG
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 5: FULL FLAG");
        $display("---------------------------------------");

        write_byte(8'h10);
        write_byte(8'h20);
        write_byte(8'h30);
        write_byte(8'h40);

        if ((full !== 1'b1) ||
            (empty !== 1'b0) ||
            (dut.count !== 3'd4)) begin

            $display("FAIL: FIFO full state incorrect");
            errors = errors + 1;

        end
        else begin

            $display("PASS: Full flag asserted correctly");

        end


        // ==================================================
        // TEST 6: BLOCK WRITE WHEN FULL
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 6: WRITE PROTECTION WHEN FULL");
        $display("---------------------------------------");

        @(negedge clk);

        data_in  = 8'hFF;
        write_en = 1;
        read_en  = 0;

        @(posedge clk);
        #1;

        @(negedge clk);

        write_en = 0;

        if ((full !== 1'b1) ||
            (dut.count !== 3'd4)) begin

            $display("FAIL: FIFO changed after write while full");
            errors = errors + 1;

        end
        else begin

            $display("PASS: Write blocked while FIFO full");

        end


        // ==================================================
        // TEST 7: READ FULL FIFO IN ORDER
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 7: READ FULL FIFO");
        $display("---------------------------------------");

        read_and_check(8'h10);
        read_and_check(8'h20);
        read_and_check(8'h30);
        read_and_check(8'h40);

        if (empty !== 1'b1) begin

            $display("FAIL: FIFO not empty after four reads");
            errors = errors + 1;

        end
        else begin

            $display("PASS: Full FIFO read in correct order");

        end


        // ==================================================
        // TEST 8: BLOCK READ WHEN EMPTY
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 8: READ PROTECTION WHEN EMPTY");
        $display("---------------------------------------");

        // Save previous output value.
        // Last successful read produced 40.

        @(negedge clk);

        read_en  = 1;
        write_en = 0;

        @(posedge clk);
        #1;

        @(negedge clk);

        read_en = 0;

        if ((empty !== 1'b1) ||
            (dut.count !== 3'd0) ||
            (data_out !== 8'h40)) begin

            $display("FAIL: Empty read changed FIFO state/output");
            errors = errors + 1;

        end
        else begin

            $display("PASS: Read blocked while FIFO empty");

        end


        // ==================================================
        // TEST 9: POINTER WRAP-AROUND
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 9: POINTER WRAP-AROUND");
        $display("---------------------------------------");

        write_byte(8'hA0);
        write_byte(8'hB0);
        write_byte(8'hC0);

        read_and_check(8'hA0);
        read_and_check(8'hB0);

        // Two free locations now exist.
        // These writes force pointer reuse/wrap behavior.

        write_byte(8'hD0);
        write_byte(8'hE0);

        read_and_check(8'hC0);
        read_and_check(8'hD0);
        read_and_check(8'hE0);

        if (empty !== 1'b1) begin

            $display("FAIL: FIFO not empty after wrap-around test");
            errors = errors + 1;

        end
        else begin

            $display("PASS: Pointer wrap-around verified");

        end


        // ==================================================
        // TEST 10: SIMULTANEOUS READ AND WRITE
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 10: SIMULTANEOUS READ AND WRITE");
        $display("---------------------------------------");

        write_byte(8'h55);
        write_byte(8'h66);

        // FIFO currently contains:
        // 55, 66
        //
        // Simultaneously read 55 and write 77.
        // Count should remain 2.

        @(negedge clk);

        data_in  = 8'h77;
        write_en = 1;
        read_en  = 1;

        @(posedge clk);
        #1;

        if (data_out !== 8'h55) begin

            $display(
                "FAIL: Simultaneous read expected 55 actual=%h",
                data_out
            );

            errors = errors + 1;

        end
        else if (dut.count !== 3'd2) begin

            $display(
                "FAIL: Count changed during simultaneous operation"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: Simultaneous read/write completed correctly"
            );

        end

        @(negedge clk);

        write_en = 0;
        read_en  = 0;

        // Remaining FIFO contents should be:
        // 66, 77

        read_and_check(8'h66);
        read_and_check(8'h77);

        if (empty !== 1'b1) begin

            $display(
                "FAIL: FIFO not empty after simultaneous test"
            );

            errors = errors + 1;

        end
        else begin

            $display(
                "PASS: FIFO order preserved after simultaneous operation"
            );

        end


        // ==================================================
        // FINAL RESULT
        // ==================================================

        #10;

        $display("=======================================");

        if (errors == 0)
            $display("ALL RINGBUFFER TESTS PASSED");
        else
            $display(
                "RINGBUFFER FAILED WITH %0d ERRORS",
                errors
            );

        $display("=======================================");

        $finish;

    end

endmodule