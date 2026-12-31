w1515 compile-only assembly evidence for FND-285427

Pin: PIN-EXT-ext-libsecp521r1, rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258.
Source tree used: local checkout at that commit; git hash-object matched pinned blobs
(field_9x58_impl.h 9add48b40288726187fb58d64249f0a3587b246b,
 field_21x25_impl.h 0ba766e7357c1d18aebd5e841677ca7de5f9924e,
 field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
 field.h efe0d041af7df28dacd3845e060377612aa9033d).

Probes:
  addint.c:    #include "util.h" / #include "field_impl.h"
               int w(p521_fe *r) { p521_fe_add_int(r, 1); return 0; }
  addint_rt.c: int w(p521_fe *r, volatile int a) { p521_fe_add_int(r, a); return 0; }
VERIFY is not defined. p521_fe_add_int is the non-VERIFY alias in field.h:76;
field_impl.h:134-142 is the VERIFY wrapper around the same impl.

Compilers (--version first line):
  msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
  avr-gcc (GCC) 7.3.0
  sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
  gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
  Ubuntu clang version 18.1.3 (1ubuntu1)

Commands (example -O2; other levels replace -O2 and output suffix):
  msp430-elf-gcc -mmcu=msp430g2553 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o addint_msp430_s9x58_O2.s addint.c
  msp430-elf-gcc -mmcu=msp430g2553 -DUSE_FORCE_WIDEMUL_INT64 -O2 -S -I <repo>/p521/src -I <repo>/src -o addint_msp430_def_O2.s addint.c
  msp430-elf-gcc -mmcu=msp430f5529 -mlarge -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o addint_msp430f5529_s9x58_O2.s addint.c
  msp430-elf-gcc -mmcu=msp430g2553 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o addint_rt_msp430_s9x58_O2.s addint_rt.c
  avr-gcc -mmcu=atmega328p -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o addint_avr_s9x58_O2.s addint.c
  sh-elf-gcc -m2a -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o addint_sh2a_s9x58_O2.s addint.c
  gcc-13 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o addint_gcc13_s9x58_O2.s addint.c
  clang-18 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 -S -I <repo>/p521/src -I <repo>/src -o addint_clang18_s9x58_O2.s addint.c

Conditional branches in the w body (mnemonics JHS/JLO/JNE/JEQ for msp430,
breq/brne for avr, bf for sh, jne for x86, none for clang):
  addint.c (literal a = 1), 9x58 msp430:
    addint_msp430_s9x58_O1.s   3 = 1 JHS + 2 JLO
    addint_msp430_s9x58_O2.s   3 = 1 JHS + 2 JLO
    addint_msp430_s9x58_O3.s   3 = 1 JHS + 2 JLO
    addint_msp430_s9x58_Os.s   3 = 1 JHS + 2 JLO
    addint_msp430f5529_s9x58_O1/O2/O3/Os.s: 3 each (same counts)
  addint.c (literal a = 1), controls:
    addint_msp430_def_O1/O2/O3/Os.s: 0 conditional branches (21x25 default)
    addint_avr_s9x58_O2.s: 0
    addint_sh2a_s9x58_O2.s: 0
    addint_gcc13_s9x58_O2.s: 0
    addint_clang18_s9x58_O2.s: 0
  addint_rt.c (runtime volatile int a), 9x58 msp430:
    addint_rt_msp430_s9x58_O1/O2/O3/Os.s: 5 JLO each
