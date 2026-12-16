# WB->ID register-file bypass: two instructions between
#include "riscv_test.h"
#include "test_macros.h"
RVTEST_RV32U
RVTEST_CODE_BEGIN
  TEST_CASE( 2, x6, 14, addi x5, x0, 7; nop; nop; add x6, x5, x5 )
  TEST_PASSFAIL
RVTEST_CODE_END
  .data
RVTEST_DATA_BEGIN
  TEST_DATA
tdat: .word 21, 0, 0, 0
RVTEST_DATA_END
