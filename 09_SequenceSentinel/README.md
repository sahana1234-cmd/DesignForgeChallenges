# SequenceSentinel

## Objective

Design and verify a serial sequence detector using Verilog HDL.

SequenceSentinel detects the four-bit sequence 1011 in a serial input stream.

The design supports overlapping sequence detection and generates a one-clock-cycle detection output.

## Design Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | Clock signal |
| reset | Input | 1 bit | Active-high asynchronous reset |
| serial_in | Input | 1 bit | Serial input data stream |
| detected | Output | 1 bit | Asserted when sequence 1011 has been detected |

## Functional Behavior

SequenceSentinel is implemented as a Moore finite-state machine.

The FSM stores how much of the target sequence 1011 has been matched.

The states are:

IDLE: No useful sequence bits matched.

S1: The sequence prefix 1 has been matched.

S10: The sequence prefix 10 has been matched.

S101: The sequence prefix 101 has been matched.

MATCH: The complete sequence 1011 has been detected.

The detected output is asserted only while the FSM is in the MATCH state.

## Overlapping Sequence Detection

The FSM preserves useful suffixes of previously received data.

For example, the serial stream:

1011011

contains two occurrences of 1011.

The final bit of the first sequence is also the first bit of the second sequence.

After entering MATCH, receiving zero transitions the FSM to S10 because the suffix 10 can be the beginning of another valid sequence.

Receiving one transitions the FSM to S1 because the final one may begin another sequence.

The transition from S101 to S10 when zero is received also preserves a useful partial match.

## Reset Behavior

The active-high asynchronous reset immediately returns the FSM to the IDLE state.

Any partial sequence match is discarded.

The detected output becomes low because IDLE is not the MATCH state.

## RTL Design

The design uses three logical blocks.

The sequential state register updates current_state on the rising clock edge and supports asynchronous reset.

The combinational next-state logic determines next_state from current_state and serial_in.

The combinational Moore output logic asserts detected only when current_state equals MATCH.

Safe default transitions return illegal states toward IDLE.

## Verification Strategy

A self-checking Verilog testbench was developed.

The following cases were verified:

1. Asynchronous reset
2. Repeated zero inputs
3. Detection of one complete 1011 sequence
4. One-clock-cycle detection pulse
5. Rejection of an incorrect sequence
6. Overlapping sequence detection
7. Partial-match recovery
8. Repeated one inputs
9. Multiple separate sequence detections
10. Asynchronous reset during a partial match
11. Safe recovery from an illegal FSM state

The testbench changes serial input data on falling clock edges to avoid timing races.

The detection output and internal FSM state are automatically checked.

An error counter reports the final pass/fail result.

## Simulation Commands

Compile:

iverilog -o sim/sequence_sentinel_sim src/sequence_sentinel.v tb/sequence_sentinel_tb.v

Run:

vvp sim/sequence_sentinel_sim

View waveform:

gtkwave sim/sequence_sentinel.vcd

## Simulation Result

All SequenceSentinel test cases passed successfully.

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code

## Conclusion

SequenceSentinel was successfully designed and verified.

The design correctly detects the serial sequence 1011, supports overlapping sequences, preserves useful partial matches, generates a Moore-style detection output, responds immediately to asynchronous reset, and safely recovers from illegal states.