\# ByteStreamer



\## Objective



Design and verify an 8-bit serial-to-parallel shift register using Verilog HDL.



\## Design Description



ByteStreamer receives serial input bits and shifts them into an 8-bit register on each rising clock edge.



After eight bits are shifted into the register, the complete byte can be observed at the parallel output.



\## Features



\- 8-bit shift register

\- Serial data input

\- Parallel data output

\- Clock-controlled shifting

\- Active-high asynchronous reset

\- Continuous shifting operation



\## Verification



A self-checking Verilog testbench was used to verify:



\- Asynchronous reset

\- Single-bit shifting

\- Reception of byte A5

\- Continuous shifting

\- Reception of byte 3C

\- Reception of FF

\- Reception of 00



The design was compiled and simulated using Icarus Verilog.



Waveforms were inspected using GTKWave.



\## Tools Used



\- Verilog HDL

\- Icarus Verilog

\- GTKWave

\- Visual Studio Code



\## Result



All ByteStreamer test cases passed successfully.



\## Conclusion



ByteStreamer was successfully implemented and verified using Verilog HDL.

