# JALR redirect flushes, and its rs1 is forwarded
#include "riscv_test.h"
#include "test_macros.h"
RVTEST_RV32U
RVTEST_CODE_BEGIN
  TEST_CASE( 2, x6, 0, addi x5, x0, 0; la x2, 1f; jalr x0, 0(x2); addi x5, x5, 1; addi x5, x5, 1; 1: addi x6, x5, 0 )
  TEST_PASSFAIL
RVTEST_CODE_END
  .data
RVTEST_DATA_BEGIN
  TEST_DATA
tdat: .word 21, 0, 0, 0
RVTEST_DATA_END
