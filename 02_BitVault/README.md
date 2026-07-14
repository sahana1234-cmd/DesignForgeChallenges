# BitVault

## Objective

Design and verify a 4x8 register file using Verilog HDL.

The register file contains four storage locations, with each location storing 8 bits of data.

The design supports synchronous write operations, asynchronous read operations, write-enable protection, and asynchronous reset.

## Design Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | Clock signal |
| reset | Input | 1 bit | Active-high asynchronous reset |
| write_en | Input | 1 bit | Enables writing into the selected register |
| addr | Input | 2 bits | Selects one of four registers |
| data_in | Input | 8 bits | Data written into the selected register |
| data_out | Output | 8 bits | Data stored in the selected register |

## Register Organization

The 2-bit address selects one of four 8-bit registers.

Address 00 selects Register 0.

Address 01 selects Register 1.

Address 10 selects Register 2.

Address 11 selects Register 3.

## Functional Behavior

### Reset Operation

When reset is asserted, all four registers are immediately cleared to 8'h00.

The reset is asynchronous and does not require a rising clock edge.

### Write Operation

A write operation occurs only when write_en is high.

On the rising edge of the clock, data_in is stored in the register selected by addr.

If write_en is low, the contents of the register file remain unchanged.

### Read Operation

The read operation is asynchronous.

data_out continuously displays the contents of the register selected by addr.

Changing addr changes data_out without requiring a clock edge.

## RTL Design

The register file is declared using:

reg [7:0] registers [0:3];

This creates four storage locations, with each location containing eight bits.

The sequential always block implements asynchronous reset and synchronous write behavior.

A for loop is used during reset to clear all four registers.

The continuous assignment:

assign data_out = registers[addr];

implements the asynchronous read operation.

## Verification Strategy

A self-checking Verilog testbench was developed.

The following cases were verified:

1. Asynchronous reset of all registers
2. Writing data into Register 0
3. Writing different values into multiple registers
4. Reading back all stored values
5. Protection against writes when write_en is low
6. Valid overwrite when write_en is high
7. Asynchronous read behavior

The testbench maintains an error counter and automatically reports the final pass/fail result.

## Test Values

Register 0 was written with 8'hA5.

Register 1 was written with 8'h3C.

Register 2 was written with 8'hF0.

Register 3 was written with 8'h5A.

Write-enable protection was tested by attempting to write 8'hFF into Register 0 while write_en was low.

Register 0 correctly retained its previous value.

A valid overwrite was also performed by writing 8'h77 into Register 0 while write_en was high.

## Simulation Commands

Compile:

iverilog -o sim/bit_vault_sim src/bit_vault.v tb/bit_vault_tb.v

Run:

vvp sim/bit_vault_sim

View waveform:

gtkwave sim/bit_vault.vcd

## Simulation Result

All BitVault test cases passed successfully.

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code

## Conclusion

The BitVault register file was successfully designed and verified.

The design correctly implements four 8-bit storage locations, synchronous write operation, asynchronous read operation, write-enable protection, asynchronous reset, multiple writes, readbacks, and valid overwrite behavior.