"""pytest runner: every design x every program in tests/out/.

  pytest tb/ -v -k "single_cycle and simple"      one test
  pytest tb/ -v -k single_cycle -x                one design, stop at first failure
  pytest tb/ -v -k "rtl and not branch and dir_"  directed tests on rtl only
"""
import functools
import pathlib

import pytest
from cocotb_tools.runner import get_runner

ROOT = pathlib.Path(__file__).resolve().parents[1]      # rv32i-pipeline/
OUT = ROOT / "tests" / "out"
DESIGNS = ["single_cycle", "rtl", "rtl_branch"]
PROGS = sorted(p.name.removesuffix("_imem.hex") for p in OUT.glob("*_imem.hex"))
TOP = "riscv_cpu"


def sources(design):
    files = sorted((ROOT / design).glob("*.sv"))
    pkg = [f for f in files if f.name == "rv_pkg.sv"]        # package must compile first
    return pkg + [f for f in files if f.name != "rv_pkg.sv"]


@functools.cache                                              # build each design once per pytest run
def build(design):
    runner = get_runner("verilator")
    runner.build(
        sources=sources(design),
        hdl_toplevel=TOP,
        build_dir=ROOT / "sim_build" / design,
        timescale=("1ns", "1ps"),
        waves=True,
        build_args=["-Wno-UNOPTFLAT"],
    )
    return runner


@pytest.mark.parametrize("prog", PROGS)
@pytest.mark.parametrize("design", DESIGNS)
def test_program(design, prog):
    runner = build(design)
    test_dir = ROOT / "sim_build" / design / "runs" / prog
    test_dir.mkdir(parents=True, exist_ok=True)
    runner.test(
        hdl_toplevel=TOP,
        test_module="tb_cpu",
        plusargs=[f"+IMEM={OUT / (prog + '_imem.hex')}",
                  f"+DMEM={OUT / (prog + '_dmem.hex')}"],
        extra_env={"TEST_NAME": prog, "DESIGN": design,
           "CYCLES_CSV": str(ROOT / "sim_build" / "cycles.csv")},
        test_dir=test_dir,
        waves=True,
    )