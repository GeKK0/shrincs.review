FND-288042 evidence — or1k-elf-gcc 13.2.0 lowers the 9x58 p521_fe_impl_cmov volatile flag mask to two branches

Source: rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258
(PIN-EXT-ext-libsecp521r1). git hash-object:
  p521/src/field_9x58_impl.h  9add48b40288726187fb58d64249f0a3587b246b
  p521/src/field_impl.h       9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46
  p521/src/field.h            efe0d041af7df28dacd3845e060377612aa9033d
  p521/src/ecmult_gen_impl.h  4aff7f1cfacda0895129a00726ce293943824a68
  src/util.h                  3a8797debe09271ebc3a9519e16d6a8fba2d48c3
  p521/README.md              7a31248104e815790ffd60f8a6753c8530e94a42

Toolchains:
  or1k-elf-gcc (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0
  sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
  avr-gcc (GCC) 7.3.0
  msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
  gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
  Ubuntu clang version 18.1.3 (1ubuntu1)

Translation unit w1542_probe.c includes unmodified util.h, field_impl.h, scalar_impl.h and
defines wfecmov(p521_fe *r, const p521_fe *a, int f) { p521_fe_cmov(r, a, f); }.
VERIFY and EXHAUSTIVE_TEST_ORDER are not defined.

Commands (compile-only, -S):
  or1k-elf-gcc -O{1,2,3,s} -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT \
    -I <p521/src> -I <src> -isystem shim-or1k w1542_probe.c       -> w1542_or1k_s9x58_O*.s
  or1k-elf-gcc -O2 -S (no -D; default 21x25) ...                  -> w1542_or1k_def_O2.s
  sh-elf-gcc -m2a -O2 -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT ...    -> w1542_fe_sh2a_O2.s
  sh-elf-gcc -m4  -O2 -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT ...    -> w1542_fe_sh4_O2.s
  avr-gcc -mmcu=atmega328p -O2 -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT ... -> w1542_fe_avr_O2.s
  msp430-elf-gcc -mmcu=msp430g2553 -O2 -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT ... -> w1542_fe_msp430_O2.s
  gcc-13 -O2 -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT ... (x86-64)    -> w1542_fe_gcc13_O2.s
  clang-18 -O2 -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT ... (x86_64)  -> w1542_fe_clang18_O2.s

wfecmov conditional branches:
  or1k 9x58  -O1 3 (2 flag: l.sfne r17, r21/l.bnf .L11, l.sfne r27, r17/l.bnf .L14; latch l.bf .L9)
  or1k 9x58  -O2 3 (2 flag: l.sfne r25, r17/l.bnf .L14, l.sfne r25, r17/l.bf .L13; latch l.bf .L10)
  or1k 9x58  -O3 2 (2 flag: l.sfne r25, r19/l.bnf .L10, l.sfne r17, r25/l.bf .L9; loop unrolled)
  or1k 9x58  -Os 3 (2 flag: l.sfne r19, r21/l.bnf .L16, l.sfne r19, r21/l.bf .L13; latch l.bf .L10)
  or1k default 21x25 -O2 1 (loop latch l.sfne r3, r31/l.bf .L10; no flag branch)
  msp430 -O2 11 (5 JNE + 5 JLO on flag plus 1 JNE latch)
  avr -O2 1 breq (loop latch)
  sh-elf -m2a -O2 1 bf.s (loop latch, dt r7)
  sh-elf -m4  -O2 1 bf/s (loop latch, dt r7)
  gcc-13 -O2 1 jne (loop latch)
  clang-18 -O2 0

Files: w1542_probe.c, w1542_scal.c, shim-or1k/, w1542_or1k_s9x58_O1.s, w1542_or1k_s9x58_O2.s,
w1542_or1k_s9x58_O3.s, w1542_or1k_s9x58_Os.s, w1542_or1k_def_O2.s, w1542_fe_msp430_O2.s,
w1542_fe_avr_O2.s, w1542_fe_sh2a_O2.s, w1542_fe_sh4_O2.s, w1542_fe_gcc13_O2.s, w1542_fe_clang18_O2.s.
Static assembly inspection only; no upstream code was executed or simulated.
