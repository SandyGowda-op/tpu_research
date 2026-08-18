# TPU / AI Accelerator Hardware Research

## Parameterized Systolic-Array Accelerator with Scratchpad, DMA and Structured-Sparsity Research

This project explores the design and architectural optimization of a hardware accelerator for AI workloads, with **GEMM (General Matrix-Matrix Multiplication)** as the primary compute workload.

The project began with a parameterized systolic-array compute engine and is being progressively extended toward a more complete accelerator architecture incorporating:

* Parameterized systolic-array compute
* Configurable data and accumulator widths
* Overflow detection and saturation
* Scratchpad SRAM
* DMA-based data movement
* Structured 2:4 sparsity
* Dataflow experimentation
* Hardware/software performance analysis
* RTL synthesis and physical-design analysis

The central research objective is to study how **compute architecture, data movement, memory organization and sparsity interact to determine AI accelerator performance**.

---

# 1. Research Motivation

Modern AI workloads perform a large amount of multiply-accumulate computation, particularly matrix multiplication.

A conventional processor repeatedly fetches operands from memory and performs individual instructions:

```text
Memory → Fetch → Multiply → Accumulate → Memory
```

An accelerator can instead exploit the regular structure of matrix multiplication by spatially distributing computation across many Processing Elements (PEs).

The architecture developed in this project uses a **systolic array**, where operands propagate through neighboring PEs while partial sums are accumulated locally.

```text
                 Weights
                   ↓
          ┌────┬────┬────┬────┐
Activation→│ PE │ PE │ PE │ PE │→
          ├────┼────┼────┼────┤
          │ PE │ PE │ PE │ PE │
          ├────┼────┼────┼────┤
          │ PE │ PE │ PE │ PE │
          ├────┼────┼────┼────┤
          │ PE │ PE │ PE │ PE │
          └────┴────┴────┴────┘
                    ↓
               Partial sums
```

The long-term goal is to move from a compute-only systolic array toward a complete accelerator architecture in which **memory hierarchy, data movement and sparsity are treated as first-class architectural problems**.

---

# 2. Current Architecture

The current compute engine consists of a parameterized systolic array constructed from Processing Elements.

Each PE performs a multiply-accumulate operation:

[
PSUM_{out} = PSUM_{in} + A \times W
]

where:

* `A` = activation/input operand
* `W` = weight operand
* `PSUM` = partial sum

Operands are streamed through the array so that data can be reused spatially rather than repeatedly fetched from external memory.

### Current RTL hierarchy

```text
systolic_array_stream
        │
        ▼
systolic_array_4x4
        │
        ├── PE
        ├── PE
        ├── ...
        └── PE
```

The architecture has been parameterized to allow scaling beyond the original 4×4 implementation.

---

# 3. Implemented and Verified

## 3.1 Processing Element

A reusable PE was developed as the fundamental compute unit.

The PE provides:

* Signed multiplication
* Accumulation
* Operand propagation
* Partial-sum propagation
* Configurable arithmetic widths

The PE forms the computational building block for the larger systolic array.

---

## 3.2 4×4 Systolic Array

The initial array consisted of:

[
4 \times 4 = 16\ PEs
]

This stage was used to validate:

* PE interconnection
* Operand movement
* Partial-sum propagation
* Systolic timing
* Matrix multiplication correctness

The 4×4 design established the first functional compute baseline.

---

## 3.3 Streaming Dataflow

The array was subsequently developed to support streaming operands through the PE network.

An important part of the development was debugging incorrect data propagation.

For example, an intermediate implementation repeatedly produced:

```text
27 27 27 27 ...
```

instead of the expected matrix.

This revealed a data-movement problem rather than an arithmetic problem.

The streaming architecture was subsequently corrected and verified against the software reference model.

This debugging stage was particularly important because it established that **correct systolic computation depends not only on the MAC operation but also on precise temporal movement of operands through the array.**

---

# 4. Parameterized Architecture

The design was evolved from a fixed-size implementation into a parameterized architecture.

The main configurable parameters include:

```text
N          → Array dimension
DATA_W     → Input / weight width
ACC_W      → Accumulator width
```

This allows the same architectural concept to be evaluated at different scales.

Validated configurations include:

```text
4×4
8×8
```

with larger configurations such as:

```text
16×16
```

planned for future architectural studies.

The parameterized approach is intentional: rather than building independent RTL implementations for every matrix size, the same architecture can be evaluated under different compute-resource configurations.

---

# 5. Numerical Robustness

AI accelerators frequently use reduced-precision arithmetic to increase compute density and reduce memory bandwidth.

Reduced-width arithmetic introduces the possibility of numerical overflow.

The project therefore includes:

### Overflow Detection

The design detects when an accumulated result exceeds the representable range.

### Saturation

Instead of allowing arithmetic overflow to wrap around, the result can be clamped to the representable maximum or minimum.

Conceptually:

```text
Positive overflow:

MAX + Δ → MAX

Negative overflow:

MIN - Δ → MIN
```

This provides a more controlled numerical behavior than two's-complement wraparound.

---

# 6. Stress and Boundary Testing

The accelerator has been subjected to stress-oriented verification rather than relying solely on small hand-written matrices.

Test conditions included:

* Randomized matrices
* Positive and negative operands
* Mixed-sign arithmetic
* Large-magnitude values
* Accumulator boundary conditions
* Overflow conditions
* Saturation behavior

The objective was to establish a robust dense-compute baseline before introducing additional architectural complexity.

---

# 7. Verification Methodology

The project uses a Python-based verification environment built around:

```text
Cocotb
NumPy
Icarus Verilog
```

The verification flow is:

```text
             Random / Directed Inputs
                       │
                       ├───────────────┐
                       ↓               ↓
                  NumPy Model       RTL
                       │               │
                       ↓               ↓
                  Expected C        RTL C
                       │               │
                       └───────┬───────┘
                               ↓
                         Element-wise
                           comparison
                               ↓
                         PASS / FAIL
```

NumPy acts as the software golden model.

For a matrix multiplication:

[
C_{expected}=A\times B
]

The RTL-generated matrix is then compared element-by-element against the expected matrix.

This prevents visual inspection of simulation output from being treated as verification.

---

# 8. Baseline Verification Status

The dense compute architecture has successfully passed the current functional verification suite.

| Verification                  | Status |
| ----------------------------- | ------ |
| PE computation                | PASS   |
| 4×4 systolic computation      | PASS   |
| Streaming data movement       | PASS   |
| Parameterized operation       | PASS   |
| 8×8 operation                 | PASS   |
| Signed arithmetic             | PASS   |
| Randomized testing            | PASS   |
| Stress testing                | PASS   |
| Overflow testing              | PASS   |
| Saturation testing            | PASS   |
| NumPy golden-model comparison | PASS   |

The dense implementation is therefore treated as the **baseline reference architecture** for subsequent experiments.

---

# 9. Why the Baseline Is Important

The project deliberately freezes the dense systolic implementation before introducing memory and sparsity optimizations.

This establishes a controlled reference point.

Future versions will be compared against the same baseline using common workloads and verification infrastructure.

The intended progression is:

```text
Dense Systolic Array
        │
        ▼
Scratchpad SRAM
        │
        ▼
DMA Data Movement
        │
        ▼
Memory + Compute Integration
        │
        ▼
2:4 Structured Sparsity
        │
        ▼
Dataflow Experiments
        │
        ▼
Architecture / Performance Study
```

This allows improvements and regressions to be quantified rather than judged only from simulation correctness.

---

# 10. Scratchpad SRAM Research

The next architectural phase introduces a local scratchpad memory.

The planned architecture is:

```text
External / Host Memory
          │
          ▼
         DMA
          │
          ▼
   ┌───────────────┐
   │ Scratchpad    │
   │ SRAM          │
   └───────────────┘
          │
          ▼
   Systolic Array
```

The scratchpad is intended to provide predictable, local storage for:

* Input activations
* Weights
* Outputs

The initial planning assumes approximately:

[
3N^2
]

words for an (N\times N) systolic workload, corresponding to conceptual input, weight and output storage.

The exact memory organization will be evaluated as the architecture develops.

---

# 11. DMA Research

A DMA controller will be introduced to move data between external memory and the accelerator's scratchpad without requiring the compute engine to explicitly manage every transfer.

The planned DMA interface will include concepts such as:

```text
Source address
Destination / scratchpad offset
Transfer length
Start / Go
Status / completion
```

The objective is to study the effect of explicit data movement on:

* Memory traffic
* Transfer latency
* Compute utilization
* Effective bandwidth

DMA correctness will be established before sparsity is introduced.

---

# 12. Structured 2:4 Sparsity

A future accelerator variant will investigate **2:4 structured sparsity**.

In a 2:4 sparse representation, every group of four weights contains exactly two non-zero values.

For example:

```text
Dense:

[w0, 0, w2, 0]

Compressed:

[w0, w2] + position metadata
```

The six valid two-of-four patterns are:

```text
{0,1}
{0,2}
{0,3}
{1,2}
{1,3}
{2,3}
```

The proposed architecture will contain:

```text
Compressed weights
        │
        ▼
Metadata decoder
        │
        ▼
Dense / valid-weight representation
        │
        ▼
Sparse-aware PE
        │
        ▼
Systolic compute array
```

The research objective is not simply to demonstrate sparsity, but to quantify its architectural consequences.

---

# 13. Planned Sparsity Measurements

The sparse architecture will be evaluated using:

### Compute

* Effective MAC operations
* Skipped MAC operations
* PE utilization
* Execution latency
* Effective throughput

### Memory

* Weight traffic
* Weight bandwidth
* Metadata overhead
* Scratchpad traffic

### Hardware

* Decoder area
* PE/control overhead
* Timing impact
* Power where measurable

### Verification

* All six 2:4 patterns
* Random sparse matrices
* Dense-vs-sparse numerical equivalence
* Boundary cases

---

# 14. Proposed Research Studies

The project is intended to go beyond a single implementation.

The following experiments are planned.

## 14.1 Array Scaling Study

Evaluate:

```text
4×4
8×8
16×16
```

and quantify:

* PE count
* Latency
* Throughput
* Memory requirements
* Resource utilization
* Timing

---

## 14.2 Precision / Bitwidth Study

Evaluate different:

```text
DATA_W
ACC_W
```

configurations.

Measure:

* Numerical range
* Overflow frequency
* Accuracy implications
* Hardware cost
* Throughput/resource trade-offs

---

## 14.3 Sparsity Sweep

Sweep structured sparsity levels and study effective throughput.

The goal is to determine where additional sparsity stops translating proportionally into performance because of:

* Metadata processing
* Control overhead
* Memory formatting
* PE utilization
* Data movement limitations

---

## 14.4 Dense vs Sparse Roofline Analysis

A future roofline analysis will compare the dense and sparse architectures using:

* Arithmetic intensity
* Effective throughput
* Memory bandwidth
* Compute ceiling

The objective is to determine whether sparsity shifts the accelerator toward a more compute-efficient operating region or whether memory/control overhead becomes dominant.

---

# 15. Proposed Research Question: Dataflow vs Sparsity

One of the longer-term research directions is to investigate whether the benefit of structured sparsity depends on the underlying dataflow.

Candidate dataflows include:

```text
Weight Stationary (WS)
Output Stationary (OS)
```

The proposed experiment is:

```text
Same matrices
Same array dimensions
Same precision
Same sparsity pattern
Same sparsity ratio

        ↓

       WS                  OS
        │                   │
        ▼                   ▼
   Sparse TPU          Sparse TPU
        │                   │
        └─────────┬─────────┘
                  ▼
             Compare
```

Metrics:

* Throughput gain
* PE utilization
* Execution latency
* Weight movement
* Activation movement
* Partial-sum movement
* Memory traffic

The key research question is:

> **Does the performance benefit of 2:4 structured sparsity remain consistent across different systolic-array dataflows?**

This is currently classified as a **future investigation**, not a completed contribution.

---

# 16. Roofline + Sparsity + Dataflow Research

The longer-term study can combine three dimensions:

```text
                  Dataflow
                 /        \
                WS         OS
                 \        /
                  Sparsity
                     │
              Dense → 2:4
                     │
                     ▼
               Performance
```

This enables analysis of whether the benefit of sparsity is affected by both:

1. The sparsity pattern / ratio
2. The dataflow used to exploit the sparse operands

This would move the project from simply implementing accelerator features toward **architecture-level experimentation**.

---

# 17. Physical Design Analysis

After functional architecture development, the RTL will be evaluated using an open-source hardware flow.

Planned tools include:

```text
Yosys
OpenSTA
OpenROAD
```

Potential measurements include:

* Cell area
* Timing
* Critical path
* Maximum operating frequency
* Resource scaling
* Decoder overhead
* Scratchpad overhead

This allows architectural improvements to be evaluated not only by simulation performance but also by hardware cost.

---

# 18. Research Methodology

Every major architectural feature follows the same workflow:

```text
THEORY
  ↓
ARCHITECTURE
  ↓
RTL
  ↓
FUNCTIONAL VERIFICATION
  ↓
STRESS / RANDOM TESTING
  ↓
SYNTHESIS
  ↓
METRICS
  ↓
COMPARISON
  ↓
ARCHITECTURAL CONCLUSION
```

The project therefore treats each optimization as an experiment rather than simply adding features.

---

# 19. Reproducibility

The project is maintained using Git with separate development phases.

Current conceptual branch structure:

```text
main
 │
 ├── dense-baseline
 │
 ├── scratchpad-dma
 │
 ├── sparse-2to4
 │
 ├── dataflow-study
 │
 └── physical-design
```

The dense implementation is preserved as the reference baseline.

Python verification is isolated in a project-specific virtual environment.

Current verification stack:

```text
Python 3.12
Cocotb 2.0.1
NumPy
Icarus Verilog 12.0
```

---

# 20. Repository Structure

```text
tpu_research/
│
├── rtl/
│   ├── pe.v
│   ├── systolic_array_4x4.v
│   └── systolic_array_stream.v
│
├── tb/
│   ├── test_dense_baseline.py
│   ├── test_overflow.py
│   ├── test_stress.py
│   └── Makefile
│
├── docs/
│   ├── research_log.md
│   └── architecture_decisions.md
│
├── reports/
│   ├── metrics.md
│   ├── benchmark_suite.md
│   └── project_report.md
│
├── synthesis/
├── scripts/
└── waveforms/
```

---

# 21. Current Project Status

### Completed

* [x] PE-based MAC architecture
* [x] 4×4 systolic array
* [x] Streaming dataflow
* [x] Parameterized array architecture
* [x] 8×8 scaling
* [x] Configurable arithmetic widths
* [x] Overflow detection
* [x] Saturation behavior
* [x] Randomized verification
* [x] Stress testing
* [x] Cocotb + NumPy verification
* [x] Dense baseline frozen
* [x] Git/GitHub research workflow established

### In Progress

* [ ] Scratchpad SRAM
* [ ] DMA controller
* [ ] Scratchpad/array integration

### Planned

* [ ] 16×16 scaling
* [ ] 2:4 structured sparsity
* [ ] Sparsity decoder
* [ ] Sparse PE
* [ ] Sparse performance characterization
* [ ] Roofline analysis
* [ ] Area/timing analysis
* [ ] WS vs OS dataflow study
* [ ] Physical-design analysis

---

# 22. Research Philosophy

The objective of this project is not simply to maximize the number of RTL modules.

The objective is to understand:

> **Where does the performance of an AI accelerator actually come from?**

The project therefore studies the interaction between:

```text
Compute
  +
Dataflow
  +
Memory
  +
Data Movement
  +
Precision
  +
Sparsity
  +
Hardware Cost
```

A feature is considered successful only when its effect can be demonstrated through measurable architectural metrics.

---

# 23. Long-Term Objective

The final accelerator is intended to provide a platform for experimentally studying the trade-offs between:

```text
Dense vs Sparse computation
Compute vs Memory bottlenecks
WS vs OS dataflows
Precision vs Hardware cost
Array size vs Utilization
Bandwidth vs Throughput
Performance vs Area
```

The project ultimately aims to transition from a functional GEMM accelerator into a **research platform for exploring AI accelerator microarchitecture**.
