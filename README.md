# Booth's Multiplier — Computer Architecture Project

**Team 20** · Al-Azhar University, Faculty of Engineering, Systems & Computers

| Serial # | Student name |
| --- | --- |
| 17 | Ahmed Fawzy Aldesoky |
| 53 | Abdallah Elsayed Abdelhay Elsayed |
| 112 | Yousef Abdelmageed Othman |
| 91 | Yousef Mahmoud Hanafy |
| 11 | Ahmed Ragab Kotb |

Live simulator: https://booth-multiplier.vercel.app

Signed (two's complement) N × N → 2N-bit multiplier using Booth's algorithm,
designed in Verilog (datapath + control FSM) with a web simulator that shows every step.

## Structure

```
verilog/
  booth_multiplier.v    top level (controller + datapath), parameter N (default 8)
  booth_datapath.v      registers A (N+1 bits, guard bit), Q, Q_1, M, COUNT; add/sub; arithmetic shift right
  booth_controller.v    Moore FSM: IDLE → LOAD → CHECK → ADD/SUB → SHIFT → … → DONE
  booth_tb.v            testbench: worked example (-7 × 3) + exhaustive test of all pairs
sim/
  test_results.txt      testbench output (4-bit and 8-bit: ALL PASSED)
  crosscheck.js         compares the web simulator's model with the Verilog trace step by step
  booth8.vcd            waveform of the worked example (open with GTKWave)
  vcd2json.py           extracts that waveform (used to verify the bench cycle-for-cycle)
web/
  index.html            the simulator (single file, open in any browser)
  booth-core.js         JS reference model used by the simulator
  template.html, build.py   source of index.html
```

## Run the Verilog tests (Icarus Verilog)

```
iverilog -g2012 -P booth_tb.N=8 -o tb8 verilog/booth_datapath.v verilog/booth_controller.v verilog/booth_multiplier.v verilog/booth_tb.v
vvp tb8
gtkwave booth.vcd
```

In ModelSim: compile the four files in `verilog/`, simulate `booth_tb`, run -all.

## Results

- 8-bit: 65,536 / 65,536 pairs correct (exhaustive)
- 4-bit: 256 / 256 pairs correct (exhaustive)
- 16-bit: 90,000 pairs correct
- Web simulator matches the Verilog register values on all 520 traced shift steps
- Web bench is clock-accurate: 21 / 21 cycles identical to the Icarus Verilog waveform of (-7) x 3

## Why A has a guard bit

When M = −2^(N−1) (e.g. −128 in 8 bits), A − M = +128 does not fit in N bits and the
result overflows. Making A one bit wider (N+1) fixes this; the product is still {A[N−1:0], Q}.
The first version without the guard bit failed exactly these 255 cases in the exhaustive test.
