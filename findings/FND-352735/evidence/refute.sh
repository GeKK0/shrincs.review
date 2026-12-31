#!/bin/sh
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), OUT the output directory, TMP scratch.
# Refute: is the magnitude bound of mul and sqr stated anywhere in the port? Comments naming it in p521/src and
# the port's documents, beside the checks that enforce it in VERIFY builds only.
SRC=${SRC:-$SRC}; cd "$SRC/p521"
echo "comments in p521/src and p521/doc naming a magnitude bound of 8 for mul or sqr:"
grep -rnE "magnitude[^;]*\b8\b|\b8\b[^;]*magnitude" src doc README.md 2>/dev/null | grep -E "/\*|^\S+:[0-9]+: *\*" | cut -c1-170 | sed 's/^/  /'
echo "the VERIFY-only checks (P521_FE_VERIFY_MAGNITUDE is a no-op outside VERIFY, field_impl.h):"
grep -n "P521_FE_VERIFY_MAGNITUDE(a, 8)\|P521_FE_VERIFY_MAGNITUDE(b, 8)" src/field_impl.h | sed 's/^/  /'
grep -n "static void p521_fe_verify_magnitude(const p521_fe \*a, int m) { (void)a; (void)m; }" src/field_impl.h | sed 's/^/  no-op outside VERIFY: /'
echo "the port's field.h around fe_mul and fe_sqr:"; grep -n -B2 "p521_fe_mul(\|p521_fe_sqr(" src/field.h | sed 's/^/  /'
