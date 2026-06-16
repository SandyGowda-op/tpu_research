import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import numpy as np


# =========================
# CONFIG (CHANGE HERE ONLY)
# =========================
N = 16              # try 4, 8, 16
DATA_WIDTH = 8     # try 4, 8
TEST_MODE = "normal"   # "normal" / "overflow"


@cocotb.test()
async def test_systolic_parametric(dut):

    # =========================
    # CLOCK
    # =========================
    clock = Clock(dut.clk, 5, unit="ns")
    cocotb.start_soon(clock.start())

    # =========================
    # RESET
    # =========================
    dut.rst_n.value = 0

    for i in range(N):
        dut.a_in[i].value = 0
        dut.b_in[i].value = 0

    for _ in range(5):
        await RisingEdge(dut.clk)

    dut.rst_n.value = 1

    # =========================
    # DATA GENERATION
    # =========================
    if TEST_MODE == "normal":
        A = np.random.randint(-(2**(DATA_WIDTH-1)), 2**(DATA_WIDTH-1), (N, N))
        B = np.random.randint(-(2**(DATA_WIDTH-1)), 2**(DATA_WIDTH-1), (N, N))

    elif TEST_MODE == "overflow":
        max_val = 2**(DATA_WIDTH-1) - 1
        A = np.full((N, N), max_val)
        B = np.full((N, N), max_val)

    else:
        raise ValueError("Invalid TEST_MODE")

    C_expected = A @ B

    cocotb.log.info(f"\n=== CONFIG ===")
    cocotb.log.info(f"N = {N}, DATA_WIDTH = {DATA_WIDTH}, MODE = {TEST_MODE}")
    cocotb.log.info(f"\nExpected Matrix:\n{C_expected}")

    # =========================
    # SYSTOLIC FEED (2-cycle skew)
    # =========================
    for t in range(3 * N):

        for i in range(N):
            val = A[i][t - 2*i] if 2*i <= t < 2*i + N else 0
            dut.a_in[i].value = int(val)

        for j in range(N):
            val = B[t - 2*j][j] if 2*j <= t < 2*j + N else 0
            dut.b_in[j].value = int(val)

        await RisingEdge(dut.clk)

    # =========================
    # FLUSH PIPELINE
    # =========================
    for _ in range(2 * N):
        await RisingEdge(dut.clk)

    # =========================
    # READ OUTPUT
    # =========================
    C_rtl = np.zeros((N, N), dtype=int)
    overflow_matrix = np.zeros((N, N), dtype=int)

    for i in range(N):
        for j in range(N):
            idx = i*N + j
            C_rtl[i][j] = dut.c_out[idx].value.to_signed()
            overflow_matrix[i][j] = int(dut.overflow_out[idx].value)

    # =========================
    # RESULTS
    # =========================
    cocotb.log.info(f"\nRTL Matrix:\n{C_rtl}")
    cocotb.log.info(f"\nOverflow Matrix:\n{overflow_matrix}")

    # =========================
    # VALIDATION
    # =========================
    if TEST_MODE == "normal":
        if np.array_equal(C_rtl, C_expected):
            cocotb.log.info("✅ PASS: Exact match")
        else:
            cocotb.log.error("❌ FAIL: Mismatch detected")

    elif TEST_MODE == "overflow":
        cocotb.log.info("⚠ Overflow test mode — check saturation behavior")