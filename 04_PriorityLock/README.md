# PriorityLock

## Objective

Design and verify a 4-request round-robin arbiter using Verilog HDL.

## Design Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | Clock signal |
| reset | Input | 1 bit | Active-high asynchronous reset |
| request | Input | 4 bits | Request signals from four requesters |
| grant | Output | 4 bits | One-hot grant output |

## Functional Behavior

PriorityLock implements round-robin arbitration between four requesters.

Only one requester can receive a grant at a time.

The grant output is one-hot.

After reset, requester 0 has the highest priority.

After a requester is granted access, priority moves to the requester immediately after the winner.

For example, after requester 1 is granted, the next priority order is:

requester 2, requester 3, requester 0, requester 1.

If no requests are active, grant is 4'b0000 and the priority pointer retains its current value.

## RTL Design

The design contains combinational arbitration logic and sequential priority-state logic.

The combinational logic searches requesters starting from the current priority pointer and selects the first active requester.

The sequential logic updates the priority pointer on the rising clock edge after a valid grant.

The priority pointer is asynchronously reset to requester 0.

## Verification Strategy

A self-checking Verilog testbench was developed.

The following cases were verified:

1. Asynchronous reset
2. No active requests
3. Individual requester operation
4. Round-robin operation with all requesters active
5. Arbitration between selected active requesters
6. Fairness between continuously active requesters
7. One-hot grant behavior

The testbench automatically reports the final pass/fail result.

## Simulation Commands

Compile:

iverilog -o sim/priority_lock_sim src/priority_lock.v tb/priority_lock_tb.v

Run:

vvp sim/priority_lock_sim

View waveform:

gtkwave sim/priority_lock.vcd

## Simulation Result

All PriorityLock test cases passed successfully.

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code

## Conclusion

PriorityLock was successfully designed and verified.

The design correctly implements four-request round-robin arbitration, one-hot grant generation, rotating priority, no-request behavior, and fairness between continuously active requesters.