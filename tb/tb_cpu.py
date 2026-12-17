import os
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ReadOnly, RisingEdge

TOHOST = 0X3FFC
MAX_CYCLES = int(os.environ.get("MAX_CYCLES","20000"))

@cocotb.test
async def run_program(dut):
    name = os.environ.get("TEST_NAME", "?")

    Clock(dut.clk, 10, unit="ns").start(start_high=False)

    dut.reset.value = 1
    for _ in range(5):
        await RisingEdge(dut.clk)
    dut.reset.value = 0

    for cycle in range(MAX_CYCLES):
        await RisingEdge(dut.clk)
        await ReadOnly()
        if int(dut.dmem_we.value) != 0 and int(dut.dmem_addr.value) == TOHOST:
            v = int(dut.dmem_data.value)
            dut._log.info("%s: tohost = %#x after %d cycles", name, v, cycle)
            assert v == 1, (
                f"{name}: FAILED at case {v >> 1} (tohost={v:#x}); "
                f"search 'test_{v >> 1}>' in tests/out/{name}.dump"
            )
            with open(os.environ["CYCLES_CSV"], "a") as f:
                f.write(f"{os.environ['DESIGN']},{name},{cycle}\n")
            return

    assert False, f"{name}: timeout, no write to tohost in {MAX_CYCLES} cycles"