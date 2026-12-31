#!/bin/sh
# Reproduces the compile-only evidence of candidate a2-1 (model claude-mythos-5-2).
# Usage: sh repro.sh <path to a checkout of rbitcoin-org/libsecp521r1 at 5576d1da62415864b2046e0e208ad63f89d95258>
# Needs: python3 with the ziglang wheel 0.17.1 (bundles clang 22.1.8). Nothing is linked or run on a target;
# avr_run.py interprets the emitted listing on an instruction-level model and counts cycles.
set -e
LIB=${1:?path to libsecp521r1 checkout}
HERE=$(cd "$(dirname "$0")" && pwd)
ZL=$(python3 -c "import ziglang,os;print(os.path.dirname(ziglang.__file__))")
python3 -m ziglang clang --version | head -1
( cd "$LIB" && git rev-parse HEAD )
for O in O1 O2 O3 Os Oz; do
  ( cd "$LIB/p521" && python3 -m ziglang clang -isystem "$ZL/lib/include" --target=avr-unknown-unknown -mmcu=atmega2560 \
      -$O -std=c89 -ffreestanding -isystem "$HERE/stub" -Iinclude -Isrc -I../src -S "$HERE/subb_min.c" -w -o "$HERE/min_c22_$O.s" )
  for F in p521_sc_gte_n a2_sc_gte_n a2_scalar_add; do
    S=$(grep -n "^$F:" "$HERE/min_c22_$O.s" | cut -d: -f1); [ -z "$S" ] && continue
    E=$(awk -v s="$S" 'NR>s && /^\.Lfunc_end/ {print NR; exit}' "$HERE/min_c22_$O.s")
    echo "clang 22.1.8 -$O  $F: brlo=$(sed -n "${S},${E}p" "$HERE/min_c22_$O.s" | grep -c -E '^[[:space:]]*brlo') brsh=$(sed -n "${S},${E}p" "$HERE/min_c22_$O.s" | grep -c -E '^[[:space:]]*brsh')"
  done
done
echo "--- instruction-level runs of the comparison routine (3000 random 9-word values below 2n plus 7 fixed ones)"
for spec in "O1 a2_sc_gte_n" "Os p521_sc_gte_n" "O2 p521_sc_gte_n" "O3 a2_sc_gte_n"; do
  set -- $spec
  echo "== clang 22.1.8 -$1, function $2"
  python3 -I "$HERE/avr_run.py" "$HERE/min_c22_$1.s" "$2" 3000
done
echo "--- model of the nine low-half borrow bits (no library code)"
python3 -I "$HERE/subb_model.py" 100000
