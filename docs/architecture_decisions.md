# ADR-001

Decision:
Use a parameterized systolic array as the baseline compute engine.

Alternatives Considered:

* Fixed 4x4 design
* SIMD vector engine
* Sequential MAC engine

Reason:
A parameterized systolic array scales naturally from 4x4 to 8x8 and 16x16 while preserving dataflow behavior and enabling architectural studies.

Expected Benefits:

* Scalability
* Reusable RTL
* Direct comparison across array sizes
* Suitable for future scratchpad and sparsity integration

Status:
Accepted


# Dense TPU Baseline Metrics

## Baseline Verification

Status: PASS

Verification Environment:

* Cocotb 2.0.1
* NumPy Golden Model
* Icarus Verilog 12.0

---

## Functional GEMM Verification

Objective:
Verify matrix multiplication correctness against NumPy reference model.

Result:
PASS

Observed Behavior:
RTL output matched NumPy golden output exactly.

---

## Parameterization Verification

Objective:
Verify architecture scales correctly with configurable array dimensions and widths.

Verified Features:

* Configurable array size (N×N)
* Configurable DATA_WIDTH
* Configurable ACC_WIDTH

Result:
PASS

---

## Overflow Detection Verification

Objective:
Verify accumulator overflow detection logic.

Method:
Stress accumulator with extreme operand values approaching accumulator limits.

Features Tested:

* Overflow flag generation
* Saturation arithmetic behavior
* Boundary conditions

Result:
PASS

Observed Overflow Events:
Detected correctly when accumulator exceeded representable range.

Saturation Behavior:
Accumulator saturated to maximum/minimum representable value as designed.

---

## Stress Testing

Objective:
Evaluate architecture behavior under extreme operating conditions.

Test Cases:

* Large positive values
* Large negative values
* Mixed-sign matrices
* Randomized matrix generation
* Maximum dynamic range inputs

Result:
PASS

Observed Behavior:

* No functional mismatches
* No simulation failures
* Stable accumulation behavior
* Correct handling of signed arithmetic

---

## Baseline Reference Architecture

Array Type:
Parameterized Systolic Array

Validated Configurations:

* 4×4
* 8×8

Processing Elements:

* 16 PE (4×4)
* 64 PE (8×8)

Status:
Frozen Baseline for Future Comparisons

Future Comparison Targets:

* Scratchpad SRAM Integration
* DMA Integration
* 16×16 Scaling
* 2:4 Structured Sparsity
* Area/Power Evaluation
* Throughput Evaluation
