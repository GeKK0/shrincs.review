#!/bin/sh
# Paths: SRC is the pinned libsecp521r1 tree, OUT the output directory, TMP scratch.
# Lead on FND-340088's pattern: the generated headers curves/p521_exhaustive_groups.h (gen_exhaustive_groups.py)
# and curves/secp521r1_field_mul.h (gen_curve.py) test the wide-multiplication backend without including util.h.
# Each case is a small translation unit that includes the header first (after <stdint.h>, as a real file would; it defines no SECP256K1_WIDEMUL_* name),
# then the in-tree file that normally includes it, with a control without the first include. The compiler's own
# exit status is printed; with -Werror and without it. SRC is the pinned tree, TMP scratch, CC32 32-bit compilers.
set -u
SRC=${SRC:-$SRC}; T=${TMP:-$TMP/lead}; rm -rf $T; mkdir -p $T
INC="-I$SRC/p521/include -I$SRC/p521/src -I$SRC/src"
WARN="-std=c89 -pedantic -Wall -Wextra -Wno-long-long -Wno-unused-function"
run() { # name cc flags werror(0/1) source
  n=$1; cc=$2; fl=$3; we=$4; printf '%b' "$5" > $T/$n.c
  W="$WARN"; [ "$we" = 1 ] && W="$WARN -Werror"
  $cc -x c $W $INC $fl -fsyntax-only $T/$n.c > $T/$n.log 2>&1; rc=$?
  echo "$n: exit $rc; errors $(grep -c 'error:' $T/$n.log), warnings $(grep -c 'warning:' $T/$n.log) (excess initializers: $(grep -c 'excess elements' $T/$n.log), conflicting types: $(grep -c 'conflicting types' $T/$n.log), overflow: $(grep -c 'overflow\|changes value' $T/$n.log))"
}
S='#include <stdint.h>\n'
EX='#include "curves/p521_exhaustive_groups.h"\n'
FM='#include "curves/secp521r1_field_mul.h"\n'
TU='#include "util.h"\n#include "field_impl.h"\n#include "scalar_impl.h"\n#include "group_impl.h"\n'
PR='#include <stdio.h>\nint main(void){unsigned char b[66]; p521_fe t = p521_const_b; p521_fe_normalize_var(&t); p521_fe_get_bytes(b, &t); {int i; for(i=0;i<8;i++) printf("%02x", b[i]);} printf(" ... "); {int i; for(i=58;i<66;i++) printf("%02x", b[i]);} printf(" on_curve(G)=%d\\n", p521_ge_is_valid_var(&p521_ge_const_g)); return 0;}\n'
prog() { # name flags source: build without -Werror and run, print exit and output
  n=$1; printf '%b' "$3" > $T/$n.c
  if gcc -x c $WARN $INC $2 $T/$n.c -o $T/$n > $T/$n.log 2>&1; then echo "$n: built with $(grep -c 'warning:' $T/$n.log) warnings ($(grep -c 'excess elements' $T/$n.log) excess initializers); b = $($T/$n)"; else echo "$n: build exit $?, $(grep -c 'error:' $T/$n.log) errors"; fi
}
for o in 7 17 61; do
  echo "== exhaustive groups, order $o, default 64-bit (util.h picks SECP256K1_WIDEMUL_INT128)"
  run E$o-first-werror gcc "-DVERIFY -DEXHAUSTIVE_TEST_ORDER=$o" 1 "$S$EX$TU"
  run E$o-control-werror gcc "-DVERIFY -DEXHAUSTIVE_TEST_ORDER=$o" 1 "$TU"
  prog E$o-first-run "-DEXHAUSTIVE_TEST_ORDER=$o" "$S$EX$TU$PR"
  prog E$o-control-run "-DEXHAUSTIVE_TEST_ORDER=$o" "$TU$PR"
done
echo "== exhaustive groups, order 7, -DUSE_FORCE_WIDEMUL_INT64 and on 32-bit: the bare #else is the right branch there"
run E7-int64-first gcc "-DVERIFY -DEXHAUSTIVE_TEST_ORDER=7 -DUSE_FORCE_WIDEMUL_INT64" 1 "$S$EX$TU"
echo "== field_mul, 64-bit default: header first takes the INT64-less branches"
run M-default-first gcc "" 1 "$S$FM"'#include "field_impl.h"\n'
run M-default-control gcc "" 1 '#include "field_impl.h"\n'
run M-int64-first gcc "-DUSE_FORCE_WIDEMUL_INT64" 1 "$S$FM"'#include "field_impl.h"\n'
run M-int64-control gcc "-DUSE_FORCE_WIDEMUL_INT64" 1 '#include "field_impl.h"\n'
for cc in ${CC32:-}; do
  echo "== 32-bit $cc"
  run X-$cc-M-first $cc "" 1 "$S$FM"'#include "field_impl.h"\n'
  run X-$cc-M-control $cc "" 1 '#include "field_impl.h"\n'
  run X-$cc-E7-first $cc "-DVERIFY -DEXHAUSTIVE_TEST_ORDER=7" 1 "$S$EX$TU"
  run X-$cc-E7-control $cc "-DVERIFY -DEXHAUSTIVE_TEST_ORDER=7" 1 "$TU"
done
echo "== the in-tree include sites of the two headers and the include before each"
grep -rn 'curves/p521_exhaustive_groups.h\|curves/secp521r1_field_mul.h' $SRC/p521 --include=*.h --include=*.c | sed "s#$SRC/##" | while IFS=: read f l rest; do echo "$f:$l, previous include: $(head -n $((l-1)) $SRC/$f | grep '#include' | tail -1)"; done
