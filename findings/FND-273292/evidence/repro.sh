#!/bin/sh
# Reproduce the compile-only assembly evidence for FND-273292.
# Source: rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258
# (pinned as PIN-EXT-ext-libsecp521r1). Nothing is executed; compilers run -S only.
#
# Minimal TU for targets where p521/src/secp521r1.c exceeds the 16-bit address
# space (AVR, MSP430):
#   probe_s.c:
#     #include "util.h"
#     #include "field_impl.h"
#     int w1392_probe_sbl(const unsigned char *b, p521_fe *r) { return p521_fe_impl_set_bytes_limit(r, b); }
#
# Positive configurations (default 21x25 on AVR, 9x58 forced on SH and MSP430):
#   avr-gcc -mmcu=atmega328p -I p521/include -I p521/src -I src \
#     -DSECP521R1_BUILD -DSECP256K1_BUILD -fkeep-static-functions -O0|-Og|-O1|-O2|-O3|-Os -S -o - probe_s.c
#   sh-elf-gcc -m2a -DUSE_FORCE_WIDEMUL_INT128_STRUCT ... -O2 -S -o - p521/src/secp521r1.c
#   sh-elf-gcc -m4  -DUSE_FORCE_WIDEMUL_INT128_STRUCT ... -O2 -S -o - p521/src/secp521r1.c
#   msp430-elf-gcc -mmcu=msp430g2553 -DUSE_FORCE_WIDEMUL_INT128_STRUCT ... -O2 -S -o - probe_s.c
#
# Controls:
#   sh-elf-gcc -m2a ... p521/src/secp521r1.c                 (no WIDEMUL override: 21x25)
#   msp430-elf-gcc -mmcu=msp430g2553 ... probe_s.c           (no WIDEMUL override: 21x25)
#   gcc-13 -DUSE_FORCE_WIDEMUL_INT128_STRUCT ... -O2 -S -o - probe_s.c
#   clang-18 --target=x86_64-linux-gnu -ffreestanding -nostdinc -isystem <stubs> ... -O2 -S -o - probe_s.c
#
# Extract the function body and count branches on the equality terms:
#   awk '/^_?p521_fe_impl_set_bytes_limit:/{f=1} f{print} f&&/\.size/{exit}' out.s
# Expected branch mnemonic families: AVR breq/brne; SH cmp/eq + bf.s/bf; MSP430 CMP.W { JNE/JLO.
