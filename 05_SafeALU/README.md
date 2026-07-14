# SafeALU

## Objective

Design and verify an 8-bit Arithmetic Logic Unit using Verilog HDL.

SafeALU supports arithmetic operations, logical operations, status flags, and deterministic handling of unsupported operation codes.

## Design Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| a | Input | 8 bits | First ALU operand |
| b | Input | 8 bits | Second ALU operand |
| opcode | Input | 3 bits | Selects the ALU operation |
| result | Output | 8 bits | Result of the selected operation |
| zero | Output | 1 bit | Indicates that result equals zero |
| carry | Output | 1 bit | Addition carry or subtraction no-borrow flag |
| overflow | Output | 1 bit | Signed arithmetic overflow flag |
| invalid | Output | 1 bit | Indicates an unsupported opcode |

## Supported Operations

| Opcode | Operation |
|---|---|
| 000 | Addition |
| 001 | Subtraction |
| 010 | Bitwise AND |
| 011 | Bitwise OR |
| 100 | Bitwise XOR |
| 101 | Bitwise NOT of operand A |
| 110 | Invalid operation |
| 111 | Invalid operation |

## Functional Behavior

SafeALU is a combinational circuit.

The output changes whenever the operands or opcode change.

Addition produces an 8-bit result and an unsigned carry flag.

Subtraction produces an 8-bit result and defines carry as a no-borrow flag.

The zero flag is asserted whenever the final result equals 8'h00.

The overflow flag detects signed arithmetic overflow for addition and subtraction.

Logical operations clear carry and overflow.

Unsupported opcodes produce a safe result of zero, clear carry and overflow, and assert the invalid flag.

## Addition Overflow

Signed addition overflow occurs when both operands have the same sign and the result has the opposite sign.

The implemented expression is:

overflow = (~(a[7] ^ b[7])) & (result[7] ^ a[7]);

## Subtraction Overflow

Signed subtraction overflow occurs when the operands have different signs and the result sign differs from operand A.

The implemented expression is:

overflow = (a[7] ^ b[7]) & (result[7] ^ a[7]);

## Verification Strategy

A self-checking Verilog testbench was developed.

The following cases were verified:

1. Basic addition
2. Addition with unsigned carry
3. Signed addition overflow
4. Basic subtraction
5. Subtraction with borrow
6. Subtraction producing zero
7. Signed subtraction overflow
8. Bitwise AND
9. Bitwise OR
10. Bitwise XOR
11. Bitwise NOT
12. Zero flag for a logical operation
13. Invalid opcode 110
14. Invalid opcode 111

The testbench compares the result and all status flags against expected values.

An error counter automatically reports the final pass/fail result.

## Simulation Commands

Compile:

iverilog -o sim/safe_alu_sim src/safe_alu.v tb/safe_alu_tb.v

Run:

vvp sim/safe_alu_sim

View waveform:

gtkwave sim/safe_alu.vcd

## Simulation Result

All SafeALU test cases passed successfully.

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code

## Conclusion

SafeALU was successfully designed and verified.

The design correctly implements arithmetic operations, logical operations, zero detection, unsigned carry and no-borrow behavior, signed overflow detection, and deterministic handling of invalid operation codes.
