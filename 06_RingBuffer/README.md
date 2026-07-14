# RingBuffer

## Objective

Design and verify a 4-entry, 8-bit synchronous FIFO buffer using Verilog HDL.

The FIFO supports write operations, read operations, full and empty status flags, protection against overflow and underflow, pointer wrap-around, and simultaneous read/write operation.

## Design Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | Clock signal |
| reset | Input | 1 bit | Active-high asynchronous reset |
| write_en | Input | 1 bit | Requests a write operation |
| read_en | Input | 1 bit | Requests a read operation |
| data_in | Input | 8 bits | Data written into the FIFO |
| data_out | Output | 8 bits | Data produced by a successful read |
| full | Output | 1 bit | Indicates that all four FIFO entries are occupied |
| empty | Output | 1 bit | Indicates that the FIFO contains no valid entries |

## FIFO Organization

RingBuffer contains four storage locations, each eight bits wide.

A write pointer identifies the location used by the next accepted write.

A read pointer identifies the location used by the next accepted read.

A 3-bit occupancy counter tracks the number of valid entries stored in the FIFO.

The FIFO is empty when count equals zero.

The FIFO is full when count equals four.

## Functional Behavior

### Reset

The active-high asynchronous reset clears the FIFO state.

The write pointer, read pointer, occupancy count, and data output are reset to zero.

### Write Operation

A write is accepted only when write_en is high and the FIFO is not full.

The input value is stored at the current write pointer location.

The write pointer then advances to the next location.

A write attempted while full is ignored.

### Read Operation

A read is accepted only when read_en is high and the FIFO is not empty.

The oldest stored value is transferred to data_out.

The read pointer then advances to the next location.

A read attempted while empty is ignored.

### FIFO Ordering

RingBuffer implements First-In First-Out behavior.

The first accepted value written into the FIFO is the first value returned by a successful read.

### Pointer Wrap-Around

The read and write pointers are two bits wide.

After reaching location 3, incrementing the pointer naturally wraps it back to location 0.

This allows the four memory locations to be reused as a circular buffer.

### Simultaneous Read and Write

When a valid read and valid write occur on the same rising clock edge, both operations are performed.

The read pointer and write pointer both advance.

The occupancy count remains unchanged because one value enters while one value leaves.

## RTL Design

The FIFO storage is declared as:

reg [7:0] memory [0:3];

Two 2-bit pointers are used:

write_ptr

read_ptr

A 3-bit count register tracks FIFO occupancy.

The full and empty flags are generated using continuous assignments:

assign empty = (count == 3'd0);

assign full = (count == 3'd4);

Sequential logic performs writes, reads, pointer updates, and occupancy-count updates.

Nonblocking assignments are used because the FIFO contains sequential storage.

## Verification Strategy

A self-checking Verilog testbench was developed.

The following cases were verified:

1. Asynchronous reset
2. Writing one value
3. Reading one value
4. FIFO ordering
5. Full flag generation
6. Write protection while full
7. Reading a full FIFO in correct order
8. Read protection while empty
9. Read and write pointer wrap-around
10. Simultaneous read and write operation

The testbench automatically compares read values and FIFO state against expected behavior.

An error counter reports the final pass/fail result.

## Simulation Commands

Compile:

iverilog -o sim/ring_buffer_sim src/ring_buffer.v tb/ring_buffer_tb.v

Run:

vvp sim/ring_buffer_sim

View waveform:

gtkwave sim/ring_buffer.vcd

## Simulation Result

All RingBuffer test cases passed successfully.

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code

## Conclusion

RingBuffer was successfully designed and verified.

The design correctly implements synchronous FIFO behavior, First-In First-Out ordering, full and empty status generation, overflow and underflow protection, circular pointer wrap-around, and simultaneous read/write operation.