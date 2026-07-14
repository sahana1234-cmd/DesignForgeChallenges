# WatchdogTimer

## Objective

Design and verify an 8-bit programmable watchdog timer using Verilog HDL.

WatchdogTimer monitors whether a system periodically provides a service signal called kick.

If a valid kick is not received within the configured timeout period, the watchdog asserts a timeout output.

## Design Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | Clock signal |
| reset | Input | 1 bit | Active-high asynchronous reset |
| kick | Input | 1 bit | Watchdog service signal |
| timeout_value | Input | 8 bits | Number of clock cycles allowed before timeout |
| timeout | Output | 1 bit | Indicates that the watchdog timeout period expired |

## Functional Behavior

WatchdogTimer contains an 8-bit counter.

When the watchdog is enabled and no kick is received, the counter advances on each rising clock edge.

When the counter reaches timeout_value minus one, timeout is asserted and the counter is cleared.

The timeout output remains asserted until a kick is received, reset is asserted, or the watchdog is disabled.

## Kick Operation

When kick is asserted, the counter is immediately cleared on the next rising clock edge.

Any active timeout condition is also cleared.

The watchdog then restarts its timeout interval.

Periodic kicks prevent the watchdog from reaching its terminal count.

## Disabled Mode

When timeout_value equals zero, the watchdog enters a safe disabled state.

The internal counter remains zero.

The timeout output remains low.

## Reset Behavior

The active-high asynchronous reset immediately clears the internal counter and timeout output.

The watchdog restarts after reset is deasserted.

## Timeout Latching

After timeout is asserted, it remains high until a kick, reset, or disabled condition clears it.

This ensures that a timeout event is not missed by external logic.

## Priority Order

The watchdog uses the following priority order:

1. Asynchronous reset
2. Disabled mode
3. Kick
4. Existing timeout condition
5. Terminal count detection
6. Normal counting

A kick therefore prevents timeout even when the counter is at its terminal value.

## RTL Design

The design uses sequential logic triggered by:

always @(posedge clk or posedge reset)

An 8-bit register named count tracks elapsed clock cycles since the last kick.

Nonblocking assignments are used because count and timeout are sequential registers.

The terminal count condition is:

count == timeout_value - 1

When this condition occurs without a kick, timeout is asserted.

## Verification Strategy

A self-checking Verilog testbench was developed.

The following cases were verified:

1. Asynchronous reset
2. Disabled mode
3. Normal timeout operation
4. Latched timeout behavior
5. Kick clearing an active timeout
6. Periodic kicks preventing timeout
7. Minimum timeout value of one
8. Reset clearing an active timeout
9. Disabling an active watchdog
10. Asynchronous reset during counting
11. Kick priority at the terminal count
12. Changing timeout value while counting

The testbench automatically checks the internal counter and timeout output.

Control signals are changed away from active clock edges to avoid timing races.

An error counter reports the final pass/fail result.

## Simulation Commands

Compile:

iverilog -o sim/watchdog_timer_sim src/watchdog_timer.v tb/watchdog_timer_tb.v

Run:

vvp sim/watchdog_timer_sim

View waveform:

gtkwave sim/watchdog_timer.vcd

## Simulation Result

All WatchdogTimer test cases passed successfully.

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code

## Conclusion

WatchdogTimer was successfully designed and verified.

The design correctly implements programmable timeout monitoring, periodic servicing through the kick input, latched timeout behavior, safe disabled operation, asynchronous reset, terminal-count kick priority, and runtime timeout configuration changes.