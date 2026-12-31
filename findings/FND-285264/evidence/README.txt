w1515 compile-only assembly evidence for FND-285264

Pin: PIN-EXT-ext-libsecp521r1, rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258.
Source tree used: local checkout at that commit; git hash-object matched pinned blobs
(field_9x58_impl.h 9add48b40288726187fb58d64249f0a3587b246b,
 field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
 field_21x25_impl.h 0ba766e7357c1d18aebd5e841677ca7de5f9924e,
 field.h efe0d041af7df28dacd3845e060377612aa9033d).

Probe: ops.c includes unmodified util.h and field_impl.h; VERIFY not defined;
wneg(p521_fe *r, const p521_fe *a, int m) { p521_fe_negate_unchecked(r, a, m); return 0; }

Compilers (--version first line):
  msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
  avr-gcc (GCC) 7.3.0
  sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
  gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
  Ubuntu clang version 18.1.3 (1ubuntu1)

Commands (example -O2; other levels replace -O2 and output suffix):
  msp430-elf-gcc -mmcu=msp430g2553 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o ops_msp430_s9x58_O2.s ops.c
  msp430-elf-gcc -mmcu=msp430g2553 -DUSE_FORCE_WIDEMUL_INT64 -O2 -S -I <repo>/p521/src -I <repo>/src -o ops_msp430_def_O2.s ops.c
  msp430-elf-gcc -mmcu=msp430f5529 -mlarge -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o ops_msp430f5529_s9x58_O2.s ops.c
  avr-gcc -mmcu=atmega328p -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o ops_avr_s9x58_O2.s ops.c
  sh-elf-gcc -m2a -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o ops_sh2a_s9x58_O2.s ops.c
  gcc-13 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o ops_gcc13_s9x58_O2.s ops.c
  clang-18 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o ops_clang18_s9x58_O2.s ops.c
msp430-elf-gcc and avr-gcc ship their own target headers for stdint.

Conditional branches in the wneg body (regex over branch mnemonics
JLO/JNE/JEQ for msp430, breq/brne for avr, bf for sh, jne for x86, none for clang):
  ops_msp430_s9x58_O1.s   41 = 40 JLO + 1 JEQ (loop latch)
  ops_msp430_s9x58_O2.s   41 = 40 JLO + 1 JNE (loop latch)
  ops_msp430_s9x58_O3.s   75 JLO (loop unrolled)
  ops_msp430_s9x58_Os.s   11 = 10 JLO + 1 JNE (loop latch)
  ops_msp430f5529_s9x58_O1.s 41, _O2.s 41, _O3.s 75, _Os.s 11 (same counts)
  ops_msp430_def_O1..Os.s  1 JNE each (21x25 default, loop latch only)
  ops_avr_s9x58_O2.s       1 brne (loop latch)
  ops_sh2a_s9x58_O2.s      1 bf.s (loop latch, dt r6)
  ops_gcc13_s9x58_O2.s     1 jne (loop latch)
  ops_clang18_s9x58_O2.s   0 conditional branches
