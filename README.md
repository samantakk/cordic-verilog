# cordic-verilog

This project implements the CORDIC algorithm in Verilog to calculate sine and cosine values using fixed-point arithmetic.

I made this project while learning Verilog and digital design concepts. The main goal was to understand how trigonometric functions can be computed in hardware without using multipliers.

The implementation uses:
- iterative vector rotations
- signed bit shifting
- an arctangent lookup table
- fixed-point arithmetic

The design currently performs 8 iterations and generates approximate sine and cosine outputs for input angles between 0° and 90°.

## Simulation

Compile:
```bash
iverilog -o cordic_sim cordic_top.v cordic_top_tb.v
```

Run:
```bash
vvp cordic_sim
```

Waveforms can be viewed using GTKWave:
```bash
gtkwave cordic.vcd
```

## Results

The outputs were compared against expected trigonometric values using a custom Verilog testbench.

![Results](results.png)

The implementation gives good accuracy for most tested angles despite using limited iterations and fixed-point representation.

## Future Work

Some improvements I want to add later:
- more iterations for better precision
- better angle scaling
- support for all quadrants
- FPGA testing
