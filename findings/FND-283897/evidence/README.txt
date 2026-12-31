FND-283897 evidence — msp430-elf-gcc 9.3.1.11 lowers 9x58 p521_fe_impl_add limb carries to five secret branches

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

Probe: add.c includes unmodified util.h and field_impl.h and calls the static
inline wrapper through one function:
  int w(p521_fe *r, const p521_fe *a) { p521_fe_add(r, a); return 0; }
VERIFY is not defined. Compile-only (-S); nothing was linked or run.
-DUSE_FORCE_WIDEMUL_INT128_STRUCT selects the 9x58 backend (field_impl.h:13-14);
without it msp430 falls back to 21x25 (SECP256K1_WIDEMUL_INT64, field_impl.h:15-16).

Conditional branches in the body of w (label w: to .size w):

  file                          total  JLO  JNE  JEQ  note
  add_msp430_s9x58_O1.s            6     5    0    1   5 secret carries + 1 loop latch
  add_msp430_s9x58_O2.s            6     5    1    0   5 secret carries + 1 loop latch
  add_msp430_s9x58_O3.s           45    45    0    0   loop unrolled, no latch
  add_msp430_s9x58_Os.s            6     5    1    0   5 secret carries + 1 loop latch
  add_msp430f5529_s9x58_O1.s       6     5    0    1   -mlarge
  add_msp430f5529_s9x58_O2.s       6     5    1    0   -mlarge
  add_msp430f5529_s9x58_O3.s      45    45    0    0   -mlarge
  add_msp430f5529_s9x58_Os.s       6     5    1    0   -mlarge
  add_msp430_def_O1..Os.s          1     0    1    0   21x25 default: loop latch only
  add_avr_s9x58_O2.s               1     -    -    -   1 breq, loop latch (cp/cpc r30,r8)
  add_sh2a_s9x58_O2.s              1     -    -    -   1 bf.s, loop latch (dt r1)
  add_gcc13_s9x58_O2.s             1     -    -    -   1 jne, loop latch (cmpq $72)
  add_clang18_s9x58_O2.s           0     -    -    -   fully unrolled, no jump

Command pattern (one variant per evidence .s):
  msp430-elf-gcc -mmcu=msp430g2553 -I<p521/src> -I<src> -I<p521/src/curves> \
    [-DUSE_FORCE_WIDEMUL_INT128_STRUCT] -O2 -S -o add_msp430_s9x58_O2.s add.c
  msp430-elf-gcc -mmcu=msp430f5529 -mlarge ...        (f5529 files)
  avr-gcc -mmcu=atmega328p ... -O2 -S                  (avr file)
  sh-elf-gcc -m2a ... -O2 -S                           (sh2a file)
  gcc-13 -fno-asynchronous-unwind-tables ... -O2 -S    (gcc13 file)
  clang-18 ... -O2 -S                                  (clang18 file)

Observed -O2 sequence in add_msp430_s9x58_O2.s (per 9-limb iteration, limb 0):
  MOV.W @R12, R14 ; MOV.W 2(R12), R11 ; MOV.W 4(R12), R5 ; MOV.W 6(R12), R6
  MOV.W @R13, R8  ; MOV.W 2(R13), R10 ; MOV.W 4(R13), R15 ; MOV.W 6(R13), R4
  ADD.W R14, R8
  MOV.W R7, R9
  CMP.W R14, R8 { JLO .L2
  MOV.B #0, R9
.L2:
  ...
  CMP.W @R1, R12 { JNE .L7     ; loop latch, public index i < 9
The five JLO sites compute the carry-out of each 16-bit word add (result <
operand) by compare-and-branch instead of using ADDC, so each branch outcome is
a function of the secret limb words; the loop latch compares the loop pointer
against r->n + 72.

The same compile at -O3 (add_msp430_s9x58_O3.s) unrolls the nine-iteration loop
and leaves 45 JLO carry branches, all on the limb words.
