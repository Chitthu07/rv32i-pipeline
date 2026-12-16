# taken branch: the two instructions after it must not run; not-taken must run
#include "riscv_test.h"
#include "test_macros.h"
RVTEST_RV32U
RVTEST_CODE_BEGIN
  TEST_CASE( 2, x6, 0, addi x5, x0, 0; beq x0, x0, 1f; addi x5, x5, 1; addi x5, x5, 1; 1: addi x6, x5, 0 )
  TEST_CASE( 3, x6, 1, addi x5, x0, 0; bne x0, x0, 1f; addi x5, x5, 1; 1: addi x6, x5, 0 )
  TEST_PASSFAIL
RVTEST_CODE_END
  .data
RVTEST_DATA_BEGIN
  TEST_DATA
tdat: .word 21, 0, 0, 0
RVTEST_DATA_END
