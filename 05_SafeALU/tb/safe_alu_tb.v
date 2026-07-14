`timescale 1ns/1ps

module safe_alu_tb;

    reg [7:0] a;
    reg [7:0] b;

    reg [2:0] opcode;

    wire [7:0] result;

    wire zero;
    wire carry;
    wire overflow;
    wire invalid;

    integer errors;


    // --------------------------------------------------
    // DUT Instantiation
    // --------------------------------------------------

    safe_alu dut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result),
        .zero(zero),
        .carry(carry),
        .overflow(overflow),
        .invalid(invalid)
    );


    // --------------------------------------------------
    // Waveform Generation
    // --------------------------------------------------

    initial begin

        $dumpfile("sim/safe_alu.vcd");

        $dumpvars(0, safe_alu_tb);

    end


    // --------------------------------------------------
    // Test Task
    // --------------------------------------------------

    task check_alu;

        input [7:0] test_a;
        input [7:0] test_b;

        input [2:0] test_opcode;

        input [7:0] expected_result;

        input expected_zero;
        input expected_carry;
        input expected_overflow;
        input expected_invalid;

        begin

            a      = test_a;
            b      = test_b;
            opcode = test_opcode;

            #1;


            if ((result   !== expected_result)   ||
                (zero     !== expected_zero)     ||
                (carry    !== expected_carry)    ||
                (overflow !== expected_overflow) ||
                (invalid  !== expected_invalid)) begin


                $display(
                    "FAIL: A=%h B=%h OP=%b RESULT=%h Z=%b C=%b V=%b I=%b",
                    a,
                    b,
                    opcode,
                    result,
                    zero,
                    carry,
                    overflow,
                    invalid
                );


                $display(
                    "      EXPECTED RESULT=%h Z=%b C=%b V=%b I=%b",
                    expected_result,
                    expected_zero,
                    expected_carry,
                    expected_overflow,
                    expected_invalid
                );


                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: A=%h B=%h OP=%b RESULT=%h Z=%b C=%b V=%b I=%b",
                    a,
                    b,
                    opcode,
                    result,
                    zero,
                    carry,
                    overflow,
                    invalid
                );

            end


            #1;

        end

    endtask


    // --------------------------------------------------
    // Main Test Sequence
    // --------------------------------------------------

    initial begin

        errors = 0;

        a      = 8'h00;
        b      = 8'h00;
        opcode = 3'b000;


        // ==================================================
        // TEST 1: BASIC ADDITION
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 1: BASIC ADDITION");
        $display("---------------------------------------");


        check_alu(
            8'd10,
            8'd20,
            3'b000,
            8'd30,
            1'b0,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 2: ADDITION WITH CARRY
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 2: ADDITION WITH CARRY");
        $display("---------------------------------------");


        // FF + 01 = 100
        // 8-bit result = 00
        // carry = 1
        // zero = 1

        check_alu(
            8'hFF,
            8'h01,
            3'b000,
            8'h00,
            1'b1,
            1'b1,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 3: POSITIVE ADDITION OVERFLOW
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 3: ADDITION OVERFLOW");
        $display("---------------------------------------");


        // Signed:
        //
        // 127 + 1 = 128
        //
        // 128 cannot be represented as positive signed
        // 8-bit data, so overflow = 1.

        check_alu(
            8'h7F,
            8'h01,
            3'b000,
            8'h80,
            1'b0,
            1'b0,
            1'b1,
            1'b0
        );


        // ==================================================
        // TEST 4: BASIC SUBTRACTION
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 4: BASIC SUBTRACTION");
        $display("---------------------------------------");


        // 20 - 10 = 10
        // A >= B, therefore carry/no-borrow = 1.

        check_alu(
            8'd20,
            8'd10,
            3'b001,
            8'd10,
            1'b0,
            1'b1,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 5: SUBTRACTION WITH BORROW
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 5: SUBTRACTION WITH BORROW");
        $display("---------------------------------------");


        // 5 - 10 = FB in 8-bit two's complement.
        // A < B, therefore carry/no-borrow = 0.

        check_alu(
            8'd5,
            8'd10,
            3'b001,
            8'hFB,
            1'b0,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 6: SUBTRACTION RESULT ZERO
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 6: SUBTRACTION ZERO");
        $display("---------------------------------------");


        check_alu(
            8'h55,
            8'h55,
            3'b001,
            8'h00,
            1'b1,
            1'b1,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 7: SUBTRACTION OVERFLOW
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 7: SUBTRACTION OVERFLOW");
        $display("---------------------------------------");


        // Signed:
        //
        // 127 - (-1) = 128
        //
        // This cannot be represented as signed 8-bit data.

        check_alu(
            8'h7F,
            8'hFF,
            3'b001,
            8'h80,
            1'b0,
            1'b0,
            1'b1,
            1'b0
        );


        // ==================================================
        // TEST 8: AND
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 8: AND");
        $display("---------------------------------------");


        check_alu(
            8'hAA,
            8'h0F,
            3'b010,
            8'h0A,
            1'b0,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 9: OR
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 9: OR");
        $display("---------------------------------------");


        check_alu(
            8'hA0,
            8'h0F,
            3'b011,
            8'hAF,
            1'b0,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 10: XOR
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 10: XOR");
        $display("---------------------------------------");


        check_alu(
            8'hAA,
            8'hFF,
            3'b100,
            8'h55,
            1'b0,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 11: NOT
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 11: NOT");
        $display("---------------------------------------");


        check_alu(
            8'h0F,
            8'h00,
            3'b101,
            8'hF0,
            1'b0,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 12: ZERO FLAG FROM LOGICAL OPERATION
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 12: LOGICAL ZERO FLAG");
        $display("---------------------------------------");


        check_alu(
            8'hF0,
            8'h0F,
            3'b010,
            8'h00,
            1'b1,
            1'b0,
            1'b0,
            1'b0
        );


        // ==================================================
        // TEST 13: INVALID OPCODE 110
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 13: INVALID OPCODE 110");
        $display("---------------------------------------");


        check_alu(
            8'hAA,
            8'h55,
            3'b110,
            8'h00,
            1'b1,
            1'b0,
            1'b0,
            1'b1
        );


        // ==================================================
        // TEST 14: INVALID OPCODE 111
        // ==================================================

        $display("---------------------------------------");
        $display("TEST 14: INVALID OPCODE 111");
        $display("---------------------------------------");


        check_alu(
            8'h12,
            8'h34,
            3'b111,
            8'h00,
            1'b1,
            1'b0,
            1'b0,
            1'b1
        );


        // ==================================================
        // FINAL RESULT
        // ==================================================

        $display("=======================================");


        if (errors == 0) begin

            $display("ALL SAFEALU TESTS PASSED");

        end
        else begin

            $display(
                "SAFEALU FAILED WITH %0d ERRORS",
                errors
            );

        end


        $display("=======================================");


        $finish;

    end

endmodule