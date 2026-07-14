\# EdgeGuard



\## Objective



Design and verify a synchronous edge detector using Verilog HDL.



\## Design Description



EdgeGuard stores the previous sampled input value and compares it with the current input value on each rising clock edge.



The design detects rising edges, falling edges, and any input transition.



Each detected transition generates a one-clock-cycle output pulse.



\## Verification



The self-checking testbench verifies asynchronous reset, stable inputs, rising-edge detection, falling-edge detection, one-clock pulse width, multiple transitions, reset behavior, and output mutual exclusion.



The design was compiled and simulated using Icarus Verilog. Waveforms were verified using GTKWave.



\## Result



All EdgeGuard test cases passed successfully.



\## Tools Used



\- Verilog HDL

\- Icarus Verilog

\- GTKWave

\- Visual Studio Code

