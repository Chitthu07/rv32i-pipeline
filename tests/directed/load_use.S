# load-use stall + WB forward (rs1 and rs2), and load with one gap
#include "riscv_test.h"
#include "test_macros.h"
RVTEST_RV32U
RVTEST_CODE_BEGIN
  TEST_CASE( 2, x6, 42, la x1, tdat; lw x5, 0(x1); add x6, x5, x5 )
  TEST_CASE( 3, x6, 21, la x1, tdat; lw x5, 0(x1); add x6, x0, x5 )
  TEST_CASE( 4, x6, 42, la x1, tdat; lw x5, 0(x1); nop; add x6, x5, x5 )
  TEST_PASSFAIL
RVTEST_CODE_END
  .data
RVTEST_DATA_BEGIN
  TEST_DATA
tdat: .word 21, 0, 0, 0
RVTEST_DATA_END
