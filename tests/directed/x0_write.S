# writes to x0 are ignored, also through forwarding
#include "riscv_test.h"
#include "test_macros.h"
RVTEST_RV32U
RVTEST_CODE_BEGIN
  TEST_CASE( 2, x6, 0, addi x0, x0, 5; add x6, x0, x0 )
  TEST_CASE( 3, x6, 0, addi x0, x0, 5; nop; nop; add x6, x0, x0 )
  TEST_PASSFAIL
RVTEST_CODE_END
  .data
RVTEST_DATA_BEGIN
  TEST_DATA
tdat: .word 21, 0, 0, 0
RVTEST_DATA_END
