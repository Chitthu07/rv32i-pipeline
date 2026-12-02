// Minimal riscv-tests environment for a bare RV32I core:
// no CSRs, no traps, no ecall. Result is written to TOHOST_ADDR.
#ifndef _ENV_BARE_H
#define _ENV_BARE_H

#ifndef TOHOST_ADDR
#define TOHOST_ADDR 0x00003FFC   // <-- change to a dmem address your core really has
#endif

#define RVTEST_RV32U .macro init; .endm
#define RVTEST_RV64U RVTEST_RV32U
#define TESTNUM gp

#define RVTEST_CODE_BEGIN .section .text.init; .align 2; .globl _start; _start: \
        li TESTNUM, 0;
#define RVTEST_CODE_END   unimp

// pass: gp = 1 ; fail: gp = (testnum << 1) | 1
#define RVTEST_PASS  li TESTNUM, 1; li t0, TOHOST_ADDR; sw TESTNUM, 0(t0); 1: j 1b;
#define RVTEST_FAIL  sll TESTNUM, TESTNUM, 1; or TESTNUM, TESTNUM, 1; \
                     li t0, TOHOST_ADDR; sw TESTNUM, 0(t0); 1: j 1b;

#define EXTRA_DATA
#define RVTEST_DATA_BEGIN EXTRA_DATA .align 4;
#define RVTEST_DATA_END
#endif
