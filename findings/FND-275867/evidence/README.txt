Evidence for FND-275867 (TASK-107609, LSE-318313)
=================================================

Target: rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
5576d1da62415864b2046e0e208ad63f89d95258. Blobs of the unmodified headers used
(git hash-object): p521/src/field_9x58_impl.h 9add48b40288726187fb58d64249f0a3587b246b,
p521/src/field_21x25_impl.h 0ba766e7357c1d18aebd5e841677ca7de5f9924e,
p521/src/field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
p521/src/field_9x58.h f674335c7fd63473cfa05f61854f4f1e20b59d88,
p521/src/field.h efe0d041af7df28dacd3845e060377612aa9033d,
src/util.h 3a8797debe09271ebc3a9519e16d6a8fba2d48c3.

Probe translation unit (two wrappers over the static helpers, no -DVERIFY):
  #include "util.h"
  #include "field_impl.h"
  void w1415_probe_norm(p521_fe *r) { p521_fe_impl_normalize(r); }
  int  w1415_probe_nz(const p521_fe *r) { return p521_fe_impl_normalizes_to_zero(r); }

Compile-only commands (as recorded in the first two comment lines of every .s):
  msp430-elf-gcc -mmcu=msp430g2553 -I<p521/include> -I<p521/src> -I<src> \
    -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - \
    -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 probe.c
  (and -O1/-O3/-Os; -mmcu=msp430f5529 -mlarge for the large-model control;
   -DUSE_FORCE_WIDEMUL_INT64 for the 21x25 default control)
  gcc-13 -O2 ... -DUSE_FORCE_WIDEMUL_INT128_STRUCT probe.c
  clang-18 -ffreestanding -nostdinc -isystem <shimc> --target=<triple> \
    -O2 ... -DUSE_FORCE_WIDEMUL_INT128_STRUCT probe.c

Compiler versions (first two lines of each file):
  msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
  gcc (Ubuntu 13.3.0-6ubuntu2~24.04) 13.3.0
  Ubuntu clang version 18.1.3
  avr-gcc (GCC) 7.3.0 (atmega328p)
  sh-elf-gcc (GCC) 13.2.0 (-m4)
  or1k-elf-gcc 13.2.0

Conditional-branch counts in the function body (JLO/JNE on msp430,
breq on AVR, bf/bt on SH, l.bf on or1k, jcc on x86/aarch64/arm/thumb/ppc):

  config                                        -O1     -O2     -O3     -Os
  msp430g2553 9x58 nz (9x58, INT128_STRUCT)    60(57+3) 60(51+9) 60(51+9) 60(51+9)
  msp430g2553 9x58 normalize                   100(98+2) 100(94+6) 100(94+6) 100(94+6)
  msp430f5529 -mlarge 9x58 nz / normalize      60/100  60/100  60/100  60/100
  msp430g2553 21x25 nz (default backend)        2 loops 2 loops 0        2 loops
  msp430g2553 21x25 normalize                   4 loops 4 loops 0        4 loops
  avr328p 9x58 nz / normalize                  3/2     3/2     3/2     3/2
  sh4 9x58 nz / normalize                      1/0     3/2     3/2     3/2
  or1k 9x58 nz / normalize                     -       12/20   -       -
  x86_64 gcc-13 9x58 nz / normalize            0       0       0       0
  x86_64 clang-18 9x58 nz / normalize          0       0       0       0
  aarch64 clang-18 9x58 nz / normalize         0       0       0       0
  armv7 clang-18 9x58 nz / normalize           0       0       0       0
  thumbv6m clang-18 9x58 nz / normalize        0       0       0       0
  ppc32 clang-18 9x58 nz / normalize           0       0       0       0
  (-O0: 0 conditional branches in every configuration; all calls are out of line.)

The msp430 9x58 functions contain no C loops; every branch counted is a
compiler-introduced branch. At -O2 the nz sequence starts (verbatim lines):
    MOV.W 70(R12), R10
    AND.W #511, R10
    MOV.W R10, 78(R1)
    MOV.W 64(R12), R8
    MOV.W 66(R12), R9
    MOV.W 68(R12), R10
    MOV.W 70(R12), R11
    MOV.B #57, R12
    CALL #__mspabi_srlll
    ADD.W R12, R6
    MOV.W R6, 50(R1)
    MOV.B #1, R10
    CMP.W R12, R6 { JLO .L104
    MOV.B #0, R10
    .L104:
i.e. 64-bit add carry via CMP.W/JLO, and the three 64-bit equality terms end as
    CMP.W #-1,R4 { JNE .L154 ; MOV.B #0,R10 ; ...
    CMP.W #0,R15 { JNE .L155 ; ...
    CMP.W R9,R12 { JLO .L156 ; ...
with the results combined by BIS/INV/__mspabi_srlll/AND (no branchless setcc
exists on the 16-bit ISA).
