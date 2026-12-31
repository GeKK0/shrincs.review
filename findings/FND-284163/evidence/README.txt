FND-284163 evidence: p521_fe_impl_normalize_weak and p521_gej_neg compile-only assembly audit
Source: rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258

Pinned blobs (git hash-object verified):
  p521/src/field_9x58_impl.h   9add48b40288726187fb58d64249f0a3587b246b
  p521/src/field_21x25_impl.h  0ba766e7357c1d18aebd5e841677ca7de5f9924e
  p521/src/field_impl.h        9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46
  p521/src/field.h             efe0d041af7df28dacd3845e060377612aa9033d
  p521/src/group_impl.h        e4879a33d4acb762f2fd5531d3a1b34d925a21b7
  src/util.h                   3a8797debe09271ebc3a9519e16d6a8fba2d48c3
  p521/README.md               7a31248104e815790ffd60f8a6753c8530e94a42
  p521/ci/ci.sh                1c1535ab5966037848f9f0b105a8f855d6d91666
  p521/ci/check_repro.sh       b009a517a8769ca4e9ac31d713c40e337f027962
  p521/ci/gcp_worker.py        53cebbcb84f2924533b14af96d979f206aece50c

Toolchains:
  msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
  avr-gcc (GCC) 7.3.0
  sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
  or1k-elf-gcc (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0
  gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
  Ubuntu clang version 18.1.3 (1ubuntu1)

Probe translation units (VERIFY not defined):
  probe_nw.c:     #include "util.h" #include "field_impl.h" void w(p521_fe *r) { p521_fe_normalize_weak(r); }
  probe_gejneg.c: #include "util.h" #include "field_impl.h" #include "scalar_impl.h" #include "group_impl.h"
                  void w(p521_gej *r, const p521_gej *a) { p521_gej_neg(r, a); }

Compile command template (repo checked out at 5576d1da, compile-only -S, no upstream
binary or test executed):
  <cc> -I<pin>/p521/src -I<pin>/src <target flags> -<O1|O2|O3|Os> [-DUSE_FORCE_WIDEMUL_INT128_STRUCT] -g -S -o <file>.s probe_<x>.c

Conditional branches counted inside the body of w:
  probe nw, msp430g2553 9x58:     O1 45, O2 45, O3 45, Os 45  (5 JLO per line field_9x58_impl.h:89..97)
  probe nw, msp430f5529/-mlarge/f2618/-mhwmult=f5series 9x58: 45 at O2/Os
  probe nw, msp430g2553 21x25:    O1..Os 3 fixed-count loop branches (field_21x25_impl.h:73,76,80)
  probe nw, -O0/-Og 9x58:         0 (helpers out of line)
  probe nw, avr-gcc 7.3.0 atmega328p 9x58: 0 at O1..Os; 21x25 O2: 6
  probe nw, sh-elf-gcc 13.2.0 -m2a 9x58: 0 at O1..Os; 21x25 O2: 2
  probe nw, or1k-elf-gcc 13.2.0 9x58: 9 l.bf at O1..Os; 21x25 O2: 1
  probe nw, gcc-13 x86-64 9x58: 0 at O1..Os; clang-18 x86-64 9x58: 0 at O1..Os
  probe gejneg, msp430g2553 9x58: O1 56 (JEQ 1 at :290, 5 JLO :291, 5 JLO :293 + 45), O2 52 (JNE 1 :290, 3 JLO :291, 3 JLO :293 + 45), O3 72 (24 JLO :291, 3 JLO :293 + 45), Os 52
  probe gejneg, msp430f5529/-mlarge/f2618/-mhwmult=f5series 9x58: 52 at O2/Os, 56 at O1, 72 at O3
  probe gejneg, msp430g2553 21x25: O1..Os 4 fixed-count loop branches (field_21x25_impl.h:73,76,80,223)
  probe gejneg, -O0/-Og 9x58: 0
  probe gejneg, avr-gcc 7.3.0 atmega328p 9x58: O1 4, O2 4, O3 3, Os 4 (three brne loop branches and one breq); 21x25 O2: 10
  probe gejneg, sh-elf-gcc 13.2.0 -m2a 9x58: O1 1, O2 1, O3 0, Os 1 (one loop branch at :290); 21x25 O2: 3
  probe gejneg, or1k-elf-gcc 13.2.0 9x58: O1 12, O2 12, O3 18, Os 12 l.bf; 21x25 O2: 2
  probe gejneg, gcc-13 x86-64 9x58: O1 1, O2 1, O3 0, Os 1 (loop branch at :290); 21x25 O2: 1
  probe gejneg, clang-18 x86-64 9x58: O1 1, O2 0, O3 0, Os 1; 21x25 O2: 0

or1k and msp430 probes compiled against the unmodified pinned headers with a
minimal header shim only where the bare-metal toolchain has no libc (or1k:
stdint/string/stdlib/stdio/limits declarations). No source line was changed.

Files (all generated with the command template above; .s verbatim):
  ev_nw_ms_g2553_9x58_O2.s          normalize_weak, msp430g2553 9x58 -O2
  ev_nw_ms_g2553_21x25_O2.s         normalize_weak, msp430g2553 21x25 -O2
  ev_nw_avr_9x58_O2.s, ev_nw_sh2a_9x58_O2.s, ev_nw_or1k_9x58_O2.s,
  ev_nw_x86gcc_9x58_O2.s, ev_nw_clang_9x58_O2.s
  ev_gn_ms_g2553_9x58_O1.s, _O2.s, _O3.s, _Os.s   p521_gej_neg, msp430g2553 9x58
  ev_gn_ms_f5529_large_9x58_O2.s                  p521_gej_neg, msp430f5529 -mlarge 9x58
  ev_gn_ms_g2553_21x25_O2.s                       p521_gej_neg, msp430g2553 21x25
  ev_gn_avr_9x58_O2.s, ev_gn_sh2a_9x58_O2.s, ev_gn_or1k_9x58_O2.s,
  ev_gn_x86gcc_9x58_O2.s, ev_gn_clang_9x58_O2.s
