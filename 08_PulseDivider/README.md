# PulseDivider

## Objective

Design and verify an 8-bit programmable pulse divider using Verilog HDL.

PulseDivider generates a one-clock-cycle output pulse after a programmable number of input clock cycles.

## Design Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | Input clock |
| reset | Input | 1 bit | Active-high asynchronous reset |
| divide_value | Input | 8 bits | Number of input clock cycles between output pulses |
| pulse_out | Output | 1 bit | One-clock-cycle periodic output pulse |

## Functional Behavior

PulseDivider contains an 8-bit counter.

When divide_value is nonzero, the counter advances on every rising clock edge.

When the counter reaches divide_value minus one, pulse_out is asserted for one clock cycle and the counter returns to zero.

For example, when divide_value equals four, an output pulse is generated every four rising clock edges.

When divide_value equals one, pulse_out is asserted on every rising clock edge.

When divide_value equals zero, the divider enters a safe disabled state. The counter remains zero and pulse_out remains low.

## Reset Behavior

The active-high asynchronous reset immediately clears the internal counter and pulse output.

Counting restarts from zero after reset is deasserted.

## RTL Design

The design uses sequential logic triggered by:

always @(posedge clk or posedge reset)

An 8-bit register named count stores the number of elapsed input clock cycles.

pulse_out is cleared by default during every active clock edge.

When count equals divide_value minus one, count is cleared and pulse_out is asserted.

Because pulse_out is cleared on the following clock edge, each generated pulse lasts exactly one clock period.

## Verification Strategy

A self-checking Verilog testbench was developed.

The following cases were verified:

1. Asynchronous reset
2. Disabled behavior when divide_value equals zero
3. Divide-by-one operation
4. Divide-by-two operation
5. Divide-by-four operation
6. One-clock-cycle output pulse width
7. Divide-by-five operation
8. Asynchronous reset during active counting
9. Changing the divide value while running
10. Disabling the divider while running

The testbench checks pulse_out and internal counter behavior against expected values.

Input configuration changes are applied away from active clock edges to avoid timing races.

An error counter automatically reports the final pass/fail result.

## Simulation Commands

Compile:

iverilog -o sim/pulse_divider_sim src/pulse_divider.v tb/pulse_divider_tb.v

Run:

vvp sim/pulse_divider_sim

View waveform:

gtkwave sim/pulse_divider.vcd

## Simulation Result

All PulseDivider test cases passed successfully.

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code

## Conclusion

PulseDivider was successfully designed and verified.

The design correctly generates programmable one-clock-cycle output pulses, supports divide values of one and greater, provides safe disabled behavior for divide value zero, responds immediately to asynchronous reset, and supports runtime configuration changes.