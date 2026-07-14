# SmartCounter

## Objective

Design and verify an 8-bit counter with asynchronous reset, synchronous load, and enable control using Verilog HDL.

## Design Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | Clock signal |
| reset | Input | 1 bit | Active-high asynchronous reset |
| load | Input | 1 bit | Loads data_in into the counter |
| enable | Input | 1 bit | Enables counter increment |
| data_in | Input | 8 bits | Input value used during load |
| count | Output | 8 bits | Current counter value |

## Functional Behavior

The SmartCounter follows this priority:

reset > load > enable > hold

When reset is asserted, the counter immediately clears to zero without waiting for a clock edge.

When load is asserted, data_in is loaded into the counter on the rising edge of the clock.

When enable is asserted and load is inactive, the counter increments on each rising clock edge.

When load and enable are both inactive, the counter retains its previous value.

If load and enable are asserted simultaneously, load has priority.

The 8-bit counter naturally wraps from 8'hFF to 8'h00.

## RTL Design

The design uses an edge-triggered always block:

always @(posedge clk or posedge reset)

The positive edge of reset implements asynchronous reset behavior.

Nonblocking assignments are used because count represents sequential storage.

## Verification Strategy

A self-checking Verilog testbench was developed.

The following cases were verified:

1. Asynchronous reset
2. Hold behavior
3. Enable and increment operation
4. Load operation
5. Hold after loading
6. Load priority over enable
7. Counter wrap-around from FF to 00
8. Asynchronous reset asserted between clock edges

The testbench maintains an error counter and automatically reports the final pass/fail result.

## Simulation Commands

Compile:

iverilog -o sim/smart_counter_sim src/smart_counter.v tb/smart_counter_tb.v

Run:

vvp sim/smart_counter_sim

View waveform:

gtkwave sim/smart_counter.vcd

## Simulation Result

All SmartCounter test cases passed successfully.

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code

## Conclusion

The SmartCounter was successfully designed and verified. The design correctly implements asynchronous reset, synchronous load, enable-controlled counting, hold behavior, load priority, and 8-bit wrap-around behavior.