#!/bin/sh
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), FRESH a second copy of it made anew for run 2, OUT the output directory, TMP scratch.
# Refute: does the port state these contracts anywhere else? Comments above the definitions in group_impl.h and
# scalar_impl.h, the port's documents, and what UPSTREAM.md says about comments or documentation.
SRC=${SRC:-$SRC}; cd "$SRC/p521"
for pair in group:group scalar:scalar; do
  h=${pair%%:*}
  names=$(grep -oE "p521_[a-z0-9_]+\(" src/$h.h | sed 's/($//' | sort -u)
  n=0; c=0
  for fn in $names; do
    line=$(grep -nE "^(SECP256K1_INLINE )?static [a-z0-9_ *]*\b$fn\(" src/${h}_impl.h | grep -v ';$' | head -1 | cut -d: -f1)
    [ -z "$line" ] && continue
    n=$((n+1)); prev=$(head -n $((line-1)) src/${h}_impl.h | grep -v '^\s*$' | tail -1)
    case "$prev" in *'*/'*) c=$((c+1)); echo "  commented above its definition: $fn: $(echo "$prev" | sed 's/^ *//' | cut -c1-90)";; esac
  done
  echo "src/${h}_impl.h: $n of the header's functions defined here, $c with a comment right above the definition"
done
echo "the port's documents naming add_zinv_var, add_ge, bzinv or a contract of these functions: $(grep -rlE 'add_zinv_var|gej_add_ge|bzinv' doc README.md BENCHMARKING.md UPSTREAM.md 2>/dev/null | tr '\n' ' ')(none if empty)"
echo "UPSTREAM.md on comments or documentation: $(grep -ciE 'comment|documentation|docstring|contract' UPSTREAM.md) line(s)"; grep -niE 'comment|documentation|docstring|contract' UPSTREAM.md | cut -c1-160
echo "comments in the port's tests.c naming bzinv:"; grep -n "bzinv\|zinv recovers\|passing zinv" src/tests.c | cut -c1-140
echo "comments right above the inner p521_gej_impl_/p521_ge_impl_ bodies in group_impl.h:"
grep -nE "^SECP256K1_INLINE static [a-z0-9_ *]*p521_(ge|gej)_impl_[a-z0-9_]+\(" src/group_impl.h | while IFS=: read -r line rest; do
  prev=$(head -n $((line-1)) src/group_impl.h | grep -v '^\s*$' | tail -1)
  case "$prev" in *'*/'*) fn=$(echo "$rest" | grep -oE "p521_[a-z0-9_]+\(" | head -1); echo "  $fn at L$line: comment ends: $(echo "$prev" | sed 's/^ *//' | cut -c1-110)";; esac
done
echo "the comment above p521_gej_impl_add_ge in full:"; sed -n '/Constant-time Brier-Joye/,/branchlessly/p' src/group_impl.h | sed 's/^/  /'
echo "line 758, inside it: $(sed -n 758p src/group_impl.h | sed 's/^ *//')"
