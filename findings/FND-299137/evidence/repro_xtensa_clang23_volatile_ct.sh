#!/usr/bin/env bash
set -euo pipefail
# Environment: Debian Sid with standard `clang-23` package (Debian clang version 23.1.8 (1)).
# SRC points to rbitcoin-org/libsecp521r1 checked out at 5576d1da62415864b2046e0e208ad63f89d95258.
SRC="${1:-.}"
STUBS=$(mktemp -d)
cat > "$STUBS/string.h" <<EOF
#pragma once
#include <stddef.h>
void *memcpy(void*,const void*,size_t);
void *memmove(void*,const void*,size_t);
void *memset(void*,int,size_t);
int memcmp(const void*,const void*,size_t);
EOF
cat > "$STUBS/stdlib.h" <<EOF
#pragma once
#include <stddef.h>
void *malloc(size_t); void free(void*); void abort(void);
EOF
cat > "$STUBS/limits.h" <<EOF
#pragma once
#define CHAR_BIT 8
#define INT_MAX __INT_MAX__
EOF
cat > "$STUBS/stdio.h" <<EOF
#pragma once
#include <stddef.h>
typedef struct _F FILE; extern FILE *stderr;
int fprintf(FILE*,const char*,...);
EOF
clang-23 --version | head -n 1
for OPT in -O1 -O2 -O3 -Os; do
  for MODE in "" "-DUSE_FORCE_WIDEMUL_INT128_STRUCT=1"; do
    OUT="$STUBS/secp_${OPT}_${MODE:+9x58}.s"
    clang-23 --target=xtensa-unknown-elf -ffreestanding -isystem "$STUBS" "$OPT" -g1 -S       -I"$SRC/src" -I"$SRC/p521/src" -I"$SRC/p521/include"       -DENABLE_MODULE_SCHNORRSIG=1 -DENABLE_MODULE_EXTRAKEYS=1 $MODE       "$SRC/p521/src/secp521r1.c" -o "$OUT"
    echo "=== $OPT ${MODE:-21x25} ==="
    awk "/^p521_scalar_half:|^p521_sc_csub_n:/{p=1;print} p&&/memw|l32i|bne |beq /{print} p&&/ret\.n|retw/{p=0}" "$OUT" | head -n 22
  done
done
rm -rf "$STUBS"
