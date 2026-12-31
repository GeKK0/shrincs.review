#!/bin/bash
# Variants: the same pattern (a C equality test on a 64-bit limb word in a function meant to run in constant time,
# which a 32-bit target compiles as two word compares) at the other sites of the pinned field code, compiled by
# m68k-linux-gnu-gcc -O2 from the unmodified headers, 9x58 (-DUSE_FORCE_WIDEMUL_INT128_STRUCT) and 21x25.
# Sites (found with grep for '==' and '!=' outside VERIFY_CHECK in field_9x58_impl.h and field_21x25_impl.h):
# normalize (9x58 L64 / 21x25 L56), normalizes_to_zero (L156 / L126), is_zero (L204 / L150), set_bytes_limit (L269 /
# L196); the _var functions (normalize_var L121, normalizes_to_zero_var L170-189) are variable time by name and
# listed only for completeness. Also the scalar equality of the same width: p521_scalar_is_zero, scalar_eq.
P=/work/pin; T=/tmp/var-$$; mkdir -p $T; CC=m68k-linux-gnu-gcc
RE='^\s+(j(eq|ne|cc|cs|hi|ls|ge|lt|gt|le|pl|mi|vc|vs)|b(eq|ne|cc|cs|hi|ls|ge|lt|gt|le|pl|mi|vc|vs)(\.[bswl])?|db[a-z]+)\s'
cat > $T/w.c <<'E'
#include "field_impl.h"
#include "scalar_impl.h"
__attribute__((noinline)) void w_normalize(p521_fe *r) { p521_fe_impl_normalize(r); }
__attribute__((noinline)) int w_normalizes_to_zero(const p521_fe *r) { return p521_fe_impl_normalizes_to_zero(r); }
__attribute__((noinline)) int w_is_zero(const p521_fe *r) { return p521_fe_impl_is_zero(r); }
__attribute__((noinline)) int w_set_bytes_limit(p521_fe *r, const unsigned char *a) { return p521_fe_impl_set_bytes_limit(r, a); }
__attribute__((noinline)) void w_normalize_var(p521_fe *r) { p521_fe_impl_normalize_var(r); }
__attribute__((noinline)) int w_normalizes_to_zero_var(const p521_fe *r) { return p521_fe_impl_normalizes_to_zero_var(r); }
__attribute__((noinline)) int w_scalar_is_zero(const p521_scalar *a) { return p521_scalar_is_zero(a); }
__attribute__((noinline)) int w_scalar_eq(const p521_scalar *a, const p521_scalar *b) { return p521_scalar_eq(a, b); }
E
echo "# $($CC --version | head -1), -O2, unmodified pinned headers"
for be in 9x58 21x25; do B=""; [ $be = 9x58 ] && B="-DUSE_FORCE_WIDEMUL_INT128_STRUCT"
  $CC -O2 -w $B -I$P/p521/src -I$P/src -S -o $T/w.s $T/w.c 2> $T/err || { echo "$be: compile failed: $(head -3 $T/err)"; continue; }
  for f in w_normalize w_normalizes_to_zero w_is_zero w_set_bytes_limit w_normalize_var w_normalizes_to_zero_var w_scalar_is_zero w_scalar_eq; do
    awk -v f="$f" '$0 ~ "^"f":"{g=1} g && $0 ~ "\\.size[ \t]+"f","{exit} g' $T/w.s > $T/f.s
    n=$(grep -cP "$RE" $T/f.s); calls=$(grep -cP '^\s+(jsr|jbsr|bsr)' $T/f.s)
    echo "$be ${f#w_}: $(grep -cP '^\s+[a-z]' $T/f.s) instructions, $n conditional branches, $calls calls"
  done
done
rm -rf $T
