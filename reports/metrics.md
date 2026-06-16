# Dense TPU Baseline

Date: 2026-06-15

Status:
Verified

Array:
Parameterized NxN Systolic Array

Validated Sizes:
4x4
8x8

Processing Elements:
4x4 = 16 PEs
8x8 = 64 PEs

Data Width:
Configurable

Accumulator Width:
Configurable

Verification Framework:
Cocotb + NumPy + Icarus Verilog

Functional Correctness:
PASS

Simulation Time:
420 ns

Tests Passed:
1/1

Failures:
0

Overflow Events:
0

Notes:
Baseline architecture frozen for future comparison against scratchpad and sparse variants.
