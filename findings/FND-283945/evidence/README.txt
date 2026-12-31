FND-283945 evidence: p521_fe_impl_half (9x58 and 21x25) compile-only assembly audit
Source: rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258

Pinned blobs (git hash-object verified):
  p521/src/field_9x58_impl.h   9add48b40288726187fb58d64249f0a3587b246b
  p521/src/field_21x25_impl.h  0ba766e7357c1d18aebd5e841677ca7de5f9924e
  p521/src/field_impl.h        9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46
  p521/src/field.h             efe0d041af7df28dacd3845e060377612aa9033d
  p521/src/field_9x58.h        f674335c7fd63473cfa05f61854f4f1e20b59d88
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

Probe translation unit probe_half.c (VERIFY not defined):
  #include "util.h"
  #include "field_impl.h"
  void w(p521_fe *r) { p521_fe_half(r); }

Compile command template (repo checked out at 5576d1da, compile-only -S, no upstream
binary or test executed):
  <cc> -I<pin>/p521/src -I<pin>/src <target flags> -<O1|O2|O3|Os> [-DUSE_FORCE_WIDEMUL_INT128_STRUCT] -g -S -o <file>.s probe_half.c

Without -DUSE_FORCE_WIDEMUL_INT128_STRUCT the 16-bit targets select the 21x25
backend (-DUSE_FORCE_WIDEMUL_INT64); with it they select the 9x58
INT128_STRUCT backend. x86-64 selects native int128 (9x58 backend) by default.

Conditional branches counted inside the body of w (branches on fixed loop
counters are included in the totals and noted):
  variant                    -O1  -O2  -O3  -Os
  msp430g2553 9x58            71   48   48   48   (O2: 3 JNE at field_9x58_impl.h:446, 45 JLO at :448-450)
  msp430f5529 -mlarge 9x58    71   48   48   48
  msp430g2553 21x25            2    2    2    2   (fixed loops at field_21x25_impl.h:411,414)
  avr-gcc 7.3.0 atmega328p 9x58   0    0    0    0
  avr-gcc 7.3.0 atmega328p 21x25  3    3    3    3   (2 brne loops + memclear loop)
  sh-elf-gcc 13.2.0 -m2a 9x58     0    0    0    0
  sh-elf-gcc 13.2.0 -m2a 21x25    3    3    2    2   (loops; extra memclear loop at O1/O2)
  sh-elf-gcc 13.2.0 -m4 9x58      0    0    0    0
  sh-elf-gcc 13.2.0 -m4 21x25     2    2    2    2
  or1k-elf-gcc 13.2.0 9x58       10   10   10   10   (l.bf borrow branches in l.sub chains)
  or1k-elf-gcc 13.2.0 21x25       2    2    2    2   (loops)
  gcc-13 x86-64 9x58              0    0    0    0
  gcc-13 x86-64 21x25             0    0    0    0
  clang-18 x86-64 9x58            0    0    0    0
  clang-18 x86-64 21x25           0    0    0    0
  msp430g2553 9x58 -O0 and -Og: 0 conditional branches (helpers out of line)
  msp430f5529, msp430f2618 -mlarge, -mhwmult=f5series 9x58 -O2..-Os: 48 each (O1: 71)

or1k-elf-gcc and the msp430 probes compiled against the unmodified pinned
headers with a minimal header shim only where the bare-metal toolchain has no
libc (or1k: stdint/string/stdlib/stdio/limits declarations). No source line
was changed.

Files (all generated with the command template above; .s verbatim):
  ev_ms_g2553_9x58_O1.s, _O2.s, _O3.s, _Os.s   msp430g2553 9x58
  ev_ms_f5529_large_9x58_O2.s                  msp430f5529 -mlarge 9x58
  ev_ms_g2553_21x25_O2.s                       msp430g2553 21x25 default
  ev_avr_9x58_O2.s, ev_avr_21x25_O2.s         avr-gcc 7.3.0 atmega328p
  ev_sh2a_9x58_O2.s, ev_sh2a_21x25_O2.s       sh-elf-gcc 13.2.0 -m2a
  ev_or1k_9x58_O2.s, ev_or1k_21x25_O2.s       or1k-elf-gcc 13.2.0
  ev_x86gcc_9x58_O2.s, ev_x86gcc_21x25_O2.s   gcc-13 x86-64
  ev_clang_9x58_O2.s, ev_clang_21x25_O2.s     clang-18 x86-64
