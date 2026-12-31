w1515 compile-only assembly evidence for FND-285566

Pin: PIN-EXT-ext-libsecp521r1, rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258.
Source tree used: local checkout at that commit; git hash-object matched pinned blobs
(scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
 scalar.h 164c97e260fc3186ec65b413963686a74d06971b,
 scalar_low_impl.h f8f7771f2433ba5a622a35dcaa225e986225c1fe,
 assumptions.h c87c74c9cf29e0708b29fd649cf1f818e436b625).

Probe: scal.c includes unmodified util.h and scalar_impl.h; VERIFY not defined.
  int wcmov(p521_scalar *r, const p521_scalar *a, int flag) { p521_scalar_cmov(r, a, flag); return 0; }
  int whigh(const p521_scalar *a) { return p521_scalar_is_high(a); }
  int wzero(const p521_scalar *a) { return p521_scalar_is_zero(a); }
  int wneg(p521_scalar *r, const p521_scalar *a) { p521_scalar_negate(r, a); return 0; }

Compilers (--version first line):
  msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
  avr-gcc (GCC) 7.3.0
  sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
  gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
  Ubuntu clang version 18.1.3 (1ubuntu1)

Commands (example -O2; other levels replace -O2 and output suffix):
  msp430-elf-gcc -mmcu=msp430g2553 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o scal_msp430_s9x58_O2.s scal.c
  msp430-elf-gcc -mmcu=msp430g2553 -O2 -S -I <repo>/p521/src -I <repo>/src -o scal_msp430_def_O2.s scal.c
  avr-gcc -mmcu=atmega328p -O2 -S -I <repo>/p521/src -I <repo>/src -o scal_avr_O2.s scal.c
  sh-elf-gcc -m2a -O2 -S -I <repo>/p521/src -I <repo>/src -o scal_sh2a_O2.s scal.c
  gcc-13 -O2 -S -I <repo>/p521/src -I <repo>/src -o scal_gcc13_O2.s scal.c
  clang-18 -O2 -S -I <repo>/p521/src -I <repo>/src -o scal_clang18_O2.s scal.c
The scalar_impl.h path is independent of the field widemul choice; the def and s9x58 msp430 files are identical
for wcmov (byte-for-byte same branch inventory).

Conditional branches in the wcmov body (mnemonics JHS/JLO/JNE/JEQ for msp430, breq/brne for avr,
bf for sh, jne for x86, none for clang):
  scal_msp430_s9x58_O1.s   11 = 10 secret (3 JNE + 7 JLO) + 1 JNE loop latch
  scal_msp430_s9x58_O2.s   11 = 10 secret (5 JNE + 5 JLO) + 1 JNE loop latch
  scal_msp430_s9x58_O3.s   10 = 10 secret (5 JNE + 5 JLO), loop unrolled
  scal_msp430_s9x58_Os.s   11 = 10 secret (5 JNE + 5 JLO) + 1 JNE loop latch
  scal_msp430_def_O1/O2/O3/Os.s: same counts as the s9x58 files
  scal_avr_O2.s            1 breq (loop latch, cp/cpc r30,r24 against 72)
  scal_sh2a_O2.s           1 bf.s (loop latch, dt r7)
  scal_gcc13_O2.s          1 jne (loop latch, cmpq $72, %rax)
  scal_clang18_O2.s        0 conditional branches (fully unrolled)
