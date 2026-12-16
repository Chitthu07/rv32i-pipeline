# sb with imm[4:0]=5 in WB must not bypass into a read of x5
#include "riscv_test.h"
#include "test_macros.h"
RVTEST_RV32U
RVTEST_CODE_BEGIN
  TEST_CASE( 2, x6, 9, la x1, tdat; addi x5, x0, 9; nop; nop; nop; nop; sb x0, 5(x1); nop; nop; add x6, x5, x0 )
  TEST_PASSFAIL
RVTEST_CODE_END
  .data
RVTEST_DATA_BEGIN
  TEST_DATA
tdat: .word 21, 0, 0, 0
RVTEST_DATA_END
