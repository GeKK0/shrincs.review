FND-284265 evidence — msp430-elf-gcc 9.3.1.11 lowers 9x58 p521_fe_impl_sub2_unchecked borrows to thirty secret branches

Source: rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1
commit 5576d1da62415864b2046e0e208ad63f89d95258
Pinned blob matches (git hash-object):
  p521/src/field_impl.h        9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46
  p521/src/field_9x58_impl.h   9add48b40288726187fb58d64249f0a3587b246b
  p521/src/field_21x25_impl.h  0ba766e7357c1d18aebd5e841677ca7de5f9924e
  p521/src/field.h             efe0d041af7df28dacd3845e060377612aa9033d
  src/util.h                   3a8797debe09271ebc3a9519e16d6a8fba2d48c3
  src/assumptions.h            c87c74c9cf29e0708b29fd649cf1f818e436b625
  p521/README.md               7a31248104e815790ffd60f8a6753c8530e94a42

Toolchains:
  msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
  avr-gcc (GCC) 7.3.0
  sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
  gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
  Ubuntu clang version 18.1.3 (1ubuntu1)

Probe: sub2c.c includes unmodified util.h and field_impl.h and calls the public
macro form used at the only production call site (group_impl.h:493, m = 1):
  int w(p521_fe *r, const p521_fe *a, const p521_fe *b) { p521_fe_sub2(r, a, b, 1); return 0; }
The macro p521_fe_sub2 (field.h:104) wraps p521_fe_sub2_unchecked through
ASSERT_INT_CONST_AND_DO, so m is a compile-time constant (1) here.
VERIFY is not defined. Compile-only (-S); nothing was linked or run.
-DUSE_FORCE_WIDEMUL_INT128_STRUCT selects the 9x58 backend (field_impl.h:13-14);
without it msp430 falls back to 21x25 (SECP256K1_WIDEMUL_INT64, field_impl.h:15-16).

Conditional branches in the body of w (label w: to .size w):

  file                           total  JLO  JNE  JEQ  note
  sub2c_msp430_s9x58_O1.s           31    26    4    1   30 secret + 1 loop latch
  sub2c_msp430_s9x58_O2.s           31    26    5    0   30 secret + 1 loop latch
  sub2c_msp430_s9x58_O3.s          135   117   18    0   loop unrolled, no latch
  sub2c_msp430_s9x58_Os.s           31    26    5    0   30 secret + 1 loop latch
  sub2c_msp430f5529_s9x58_O1.s      31    26    4    1   -mlarge
  sub2c_msp430f5529_s9x58_O2.s      31    26    5    0   -mlarge
  sub2c_msp430f5529_s9x58_O3.s     135   117   18    0   -mlarge
  sub2c_msp430f5529_s9x58_Os.s      31    26    5    0   -mlarge
  sub2c_msp430_def_O1..Os.s          1     0    1    0   21x25 default: loop latch only
  sub2c_avr_s9x58_O2.s               1     -    -    -   1 breq, loop latch
  sub2c_sh2a_s9x58_O2.s              1     -    -    -   1 bf.s, loop latch
  sub2c_gcc13_s9x58_O2.s             1     -    -    -   1 jne, loop latch
  sub2c_clang18_s9x58_O2.s           0     -    -    -   fully unrolled, no jump

Command pattern (one variant per evidence .s):
  msp430-elf-gcc -mmcu=msp430g2553 -I<p521/src> -I<src> -I<p521/src/curves> \
    [-DUSE_FORCE_WIDEMUL_INT128_STRUCT] -O2 -S -o sub2c_msp430_s9x58_O2.s sub2c.c
  msp430-elf-gcc -mmcu=msp430f5529 -mlarge ...       (f5529 files)
  avr-gcc -mmcu=atmega328p ... -O2 -S                 (avr file)
  sh-elf-gcc -m2a ... -O2 -S                          (sh2a file)
  gcc-13 -fno-asynchronous-unwind-tables ... -O2 -S   (gcc13 file)
  clang-18 ... -O2 -S                                 (clang18 file)

Observed -O2 sequence in sub2c_msp430_s9x58_O2.s, first limb of the loop body:
  MOV.W R14, R15
  ADD.W #-6, R15
  MOV.W R15, 4(R1)
  MOV.W R12, R10
  MOV.B #5, R15
  CMP.W R13, R15 { JLO .L2
  MOV.B #0, R10
.L2:
  MOV.W R8, R15
  ADD.W #-1, R15
  MOV.B #1, R13
  CMP.W #0, R8 { JNE .L3
  MOV.B #0, R13
.L3:
  ADD.W R15, R10
  MOV.W R12, R8
  CMP.W R15, R10 { JLO .L4
  MOV.B #0, R8
.L4:
  BIS.W R8, R13
  ...
  CMP.W 8(R1), R4 { JNE .L17      ; loop latch, public pointer i < 8 (block 0..7)
The loop body adds c (the constant multiple of p) to each secret limb with a
carry chain (JLO) and subtracts the shifted b limb (ADD #-1 / CMP #0 JNE and
further JLO sites) using compare-and-branch carry extraction; all branch
outcomes depend on the secret limb words. The final r->n[8] element is handled
outside the loop with the same compare-and-branch sequences.
