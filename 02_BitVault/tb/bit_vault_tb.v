`timescale 1ns/1ps

module bit_vault_tb;

    reg clk;
    reg reset;
    reg write_en;
    reg [1:0] addr;
    reg [7:0] data_in;

    wire [7:0] data_out;

    integer errors;

    bit_vault dut (
        .clk(clk),
        .reset(reset),
        .write_en(write_en),
        .addr(addr),
        .data_in(data_in),
        .data_out(data_out)
    );


    // Generate 10 ns clock period.
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    // Generate waveform file.
    initial begin
        $dumpfile("sim/bit_vault.vcd");
        $dumpvars(0, bit_vault_tb);
    end


    initial begin

        errors   = 0;
        reset    = 0;
        write_en = 0;
        addr     = 2'b00;
        data_in  = 8'h00;


        // TEST 1: ASYNCHRONOUS RESET

        $display("---------------------------------------");
        $display("TEST 1: ASYNCHRONOUS RESET");
        $display("---------------------------------------");

        #2;
        reset = 1;

        #1;

        addr = 2'b00;
        #1;

        if (data_out !== 8'h00) begin
            $display("FAIL: Register 0 was not reset");
            errors = errors + 1;
        end

        addr = 2'b01;
        #1;

        if (data_out !== 8'h00) begin
            $display("FAIL: Register 1 was not reset");
            errors = errors + 1;
        end

        addr = 2'b10;
        #1;

        if (data_out !== 8'h00) begin
            $display("FAIL: Register 2 was not reset");
            errors = errors + 1;
        end

        addr = 2'b11;
        #1;

        if (data_out !== 8'h00) begin
            $display("FAIL: Register 3 was not reset");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS: All registers cleared by reset");

        reset = 0;


        // TEST 2: WRITE REGISTER 0

        $display("---------------------------------------");
        $display("TEST 2: WRITE REGISTER 0");
        $display("---------------------------------------");

        addr     = 2'b00;
        data_in  = 8'hA5;
        write_en = 1;

        @(posedge clk);
        #1;

        write_en = 0;

        if (data_out !== 8'hA5) begin
            $display("FAIL: Register 0 write failed");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Register 0 contains A5");
        end


        // TEST 3: MULTIPLE WRITES

        $display("---------------------------------------");
        $display("TEST 3: MULTIPLE WRITES");
        $display("---------------------------------------");

        addr     = 2'b01;
        data_in  = 8'h3C;
        write_en = 1;

        @(posedge clk);
        #1;

        addr    = 2'b10;
        data_in = 8'hF0;

        @(posedge clk);
        #1;

        addr    = 2'b11;
        data_in = 8'h5A;

        @(posedge clk);
        #1;

        write_en = 0;

        $display("Writes completed");


        // TEST 4: READBACK ALL REGISTERS

        $display("---------------------------------------");
        $display("TEST 4: READBACK ALL REGISTERS");
        $display("---------------------------------------");

        addr = 2'b00;
        #1;

        if (data_out !== 8'hA5) begin
            $display("FAIL: Register 0 readback incorrect");
            errors = errors + 1;
        end

        addr = 2'b01;
        #1;

        if (data_out !== 8'h3C) begin
            $display("FAIL: Register 1 readback incorrect");
            errors = errors + 1;
        end

        addr = 2'b10;
        #1;

        if (data_out !== 8'hF0) begin
            $display("FAIL: Register 2 readback incorrect");
            errors = errors + 1;
        end

        addr = 2'b11;
        #1;

        if (data_out !== 8'h5A) begin
            $display("FAIL: Register 3 readback incorrect");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS: All register readbacks correct");


        // TEST 5: WRITE PROTECTION

        $display("---------------------------------------");
        $display("TEST 5: WRITE ENABLE LOW PROTECTION");
        $display("---------------------------------------");

        addr     = 2'b00;
        data_in  = 8'hFF;
        write_en = 0;

        @(posedge clk);
        #1;

        if (data_out !== 8'hA5) begin
            $display("FAIL: Register changed while write_en=0");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Register protected when write_en=0");
        end


        // TEST 6: OVERWRITE WITH WRITE ENABLE HIGH

        $display("---------------------------------------");
        $display("TEST 6: VALID OVERWRITE");
        $display("---------------------------------------");

        addr     = 2'b00;
        data_in  = 8'h77;
        write_en = 1;

        @(posedge clk);
        #1;

        write_en = 0;

        if (data_out !== 8'h77) begin
            $display("FAIL: Valid overwrite failed");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Register 0 overwritten with 77");
        end


        // TEST 7: ASYNCHRONOUS READ

        $display("---------------------------------------");
        $display("TEST 7: ASYNCHRONOUS READ");
        $display("---------------------------------------");

        addr = 2'b01;
        #1;

        if (data_out !== 8'h3C) begin
            $display("FAIL: Async read of register 1 failed");
            errors = errors + 1;
        end

        addr = 2'b10;
        #1;

        if (data_out !== 8'hF0) begin
            $display("FAIL: Async read of register 2 failed");
            errors = errors + 1;
        end

        if ((data_out === 8'hF0))
            $display("PASS: Output changes with address without clock");


        // FINAL RESULT

        #10;

        $display("=======================================");

        if (errors == 0)
            $display("ALL BITVAULT TESTS PASSED");
        else
            $display("BITVAULT FAILED WITH %0d ERRORS", errors);

        $display("=======================================");

        $finish;

    end

endmodule