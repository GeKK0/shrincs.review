FND-282925 evidence — msp430-elf-gcc 9.3.1 branches 9x58 p521_fe_storage_cmov on the volatile vflag mask

Source: rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1
commit 5576d1da62415864b2046e0e208ad63f89d95258
Pinned blob matches (git hash-object):
  p521/src/field_9x58_impl.h   9add48b40288726187fb58d64249f0a3587b246b
  p521/src/field_21x25_impl.h  0ba766e7357c1d18aebd5e841677ca7de5f9924e
  p521/src/field_impl.h        9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46
  p521/src/group_impl.h        e4879a33d4acb762f2fd5531d3a1b34d925a21b7
  p521/src/ecmult_gen_impl.h   4aff7f1cfacda0895129a00726ce293943824a68
  p521/src/ctime_tests.c       ae2df246c225fc0d39776ca1858ed25c598b32b4
  src/util.h                   3a8797debe09271ebc3a9519e16d6a8fba2d48c3
  src/assumptions.h            c87c74c9cf29e0708b29fd649cf1f818e436b625
  p521/README.md               7a31248104e815790ffd60f8a6753c8530e94a42

Toolchains:
  msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
  avr-gcc (GCC) 7.3.0
  sh-elf-gcc (GCC) 13.2.0
  gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
  Ubuntu clang version 18.1.3

Probe: scmov.c includes unmodified util.h, field_impl.h and group_impl.h
(-I p521/src -I src -I p521/src/curves) and defines two wrappers:
  void fsc(p521_fe_storage *r, const p521_fe_storage *a, int f) { p521_fe_storage_cmov(r, a, f); }
  void gsc(p521_ge_storage *r, const p521_ge_storage *a, int f) { p521_ge_storage_cmov(r, a, f); }
VERIFY is not defined. Compile-only (-S); nothing was linked or run.

Command pattern (each evidence .s was produced by one variant):
  msp430-elf-gcc -mmcu=msp430g2553 -O2 -S -o scmov_msp430_s9x58_O2.s scmov.c
  (-DUSE_FORCE_WIDEMUL_INT128_STRUCT selects the 9x58 backend; the "def"
   files omit it and select the default 21x25 backend)
  avr-gcc -mmcu=atmega328p ...
  sh-elf-gcc -m2a ... / sh-elf-gcc -m4 ...
  gcc-13 -fno-asynchronous-unwind-tables ...
  clang-18 ...

Conditional-branch counts in the wrapper body (msp430 counts include the
"{ JNE/JLO" conditional jump form; s9x58 = -DUSE_FORCE_WIDEMUL_INT128_STRUCT):

toolchain / target            variant  level  p521_fe_storage_cmov  p521_ge_storage_cmov
msp430-elf-gcc 9.3.1.11 g2553  9x58     -O1    11 (7 JLO + 4 JNE)     22 (14 JLO + 8 JNE)
msp430-elf-gcc 9.3.1.11 g2553  9x58     -O2    11 (5 JLO + 6 JNE)     22 (10 JLO + 12 JNE)
msp430-elf-gcc 9.3.1.11 g2553  9x58     -O3    10 (5 JLO + 5 JNE)     20 (10 JLO + 10 JNE)
msp430-elf-gcc 9.3.1.11 g2553  9x58     -Os    11 out-of-line helper   gsc calls the 11-branch helper twice
msp430-elf-gcc 9.3.1.11 f5529 -mlarge 9x58 -O1..-Os  same counts as g2553
msp430-elf-gcc 9.3.1.11 g2553  21x25    -O1    1 (loop latch)         2 (loop latches)
msp430-elf-gcc 9.3.1.11 g2553  21x25    -O2    1 (loop latch)         2 (loop latches)
msp430-elf-gcc 9.3.1.11 g2553  21x25    -O3    0                      0
msp430-elf-gcc 9.3.1.11 g2553  21x25    -Os    0                      0
avr-gcc 7.3.0 atmega328p       9x58     -O2    1 (breq loop latch)    2 (breq loop latches)
avr-gcc 7.3.0 atmega328p       21x25    -O2    1 (brne loop latch)    2 (brne loop latches)
sh-elf-gcc 13.2.0 -m2a         9x58     -O2    1 (bf.s loop latch)    2 (bf.s loop latches)
sh-elf-gcc 13.2.0 -m4          9x58     -O2    1 (bf/s loop latch)    2 (bf/s loop latches)
gcc 13.3.0 x86-64              9x58     -O2    1 (jne loop latch)     2 (jne loop latches)
clang 18.1.3 x86-64            9x58     -O2    0 (fully unrolled, 0 in gsc too; no branches emitted because the
                                                 loop is unrolled and the mask uses register and/neg only)

Relocation check on the msp430g2553 -O2 9x58 object:
  msp430-elf-objdump -r shows 11 R_MSP430_10_PCREL relocations inside fsc
  (offsets 0x46..0x12e) and 22 inside gsc (0x18a..0x3b0); the 21x25 object
  has 1 and 2 (the loop latches).

At -O2 the first mask branch is:
  MOV.W R14, 14(R1)      ; volatile store of flag
  MOV.W 14(R1), R10      ; volatile reload
  ...
  MOV.W R10, R14
  ADD.W #-1, R14
  CMP.W #0, R10 { JNE .L2   ; taken exactly when vflag != 0

Files:
  scmov.c
  scmov_msp430_s9x58_O1.s / _O2.s / _O3.s / _Os.s
  scmov_msp430f5529_s9x58_O1.s / _O2.s / _O3.s / _Os.s
  scmov_msp430_def_O1.s / _O2.s / _O3.s / _Os.s   (21x25 default)
  scmov_avr_s9x58_O2.s, scmov_avr_def_O2.s
  scmov_sh2a_s9x58_O2.s, scmov_sh4_s9x58_O2.s
  scmov_gcc13_s9x58_O2.s, scmov_clang18_s9x58_O2.s
