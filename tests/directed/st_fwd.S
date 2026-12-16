# store data forwarded into MEM, then load it back
#include "riscv_test.h"
#include "test_macros.h"
RVTEST_RV32U
RVTEST_CODE_BEGIN
  TEST_CASE( 2, x6, 77, la x1, tdat; addi x5, x0, 77; sw x5, 4(x1); lw x6, 4(x1) )
  TEST_PASSFAIL
RVTEST_CODE_END
  .data
RVTEST_DATA_BEGIN
  TEST_DATA
tdat: .word 21, 0, 0, 0
RVTEST_DATA_END
