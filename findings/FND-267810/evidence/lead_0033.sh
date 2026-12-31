#!/bin/sh
# lead_0033.sh: hashsig.cpp's encode() writes 128/LOGW digits into int digit[MAXL = 72] when SUM is 0,
# and main()'s assertion at L452 checks only L and K.  One argument changed from the pinned SHRINCS
# parameter set of scripts/frontier/search.py:24 therefore writes 56 ints past a stack array.
#
#   search.py:24  SHRINCS       = Params(45, 5, 16, 35, 0, 10, 10 << 13, 0)   LOGW 4, n 32, fits
#   search.py:23  SLH_DSA_128S  = Params(63, 7, 16, 35, 0, 14, 14 << 12, 0)   LOGW 4, n 32, fits
#   w changed to 2                      (45, 5,  2, 35, 0, 10, 81920,   0)    LOGW 1, n 128, overruns
#   w changed to 1                      (45, 5,  1, 35, 0, 10, 81920,   0)    LOGW 0, 128 / 0
set -u
SRC="$1"          # the directory holding the pinned hashsig.cpp
OUT="$2"          # where to build
mkdir -p "$OUT"
cd "$SRC"
echo "== the pinned file =="
sha256sum hashsig.cpp 2>/dev/null || shasum -a 256 hashsig.cpp
sed -n '107,109p;192,199p;207p;425p;450,452p' hashsig.cpp
echo
echo "== build, plain -O2, as search.py:245 builds it =="
g++ -O2 -o "$OUT/hashsig" hashsig.cpp 2>&1 | head -5 && echo "   built"
echo
echo "== build with the address sanitizer =="
g++ -O1 -g -fsanitize=address -fno-omit-frame-pointer -o "$OUT/hashsig-asan" hashsig.cpp 2>&1 | head -5 && echo "   built"
echo
for args in "45 5 16 35 0 10 81920 0" "45 5 8 35 0 10 81920 0" "45 5 4 35 0 10 81920 0" "45 5 2 35 0 10 81920 0"; do
  w=$(echo "$args" | cut -d' ' -f3)
  echo "== w = $w: hashsig count $args =="
  echo "   plain build:"
  "$OUT/hashsig" count $args > "$OUT/plain-w$w.txt" 2>&1
  echo "     exit $?  $(head -c 120 "$OUT/plain-w$w.txt")"
  echo "   sanitized build:"
  ASAN_OPTIONS=detect_leaks=0 "$OUT/hashsig-asan" count $args > "$OUT/asan-w$w.txt" 2>&1
  echo "     exit $?"
  grep -m1 -E 'ERROR: AddressSanitizer|stack-buffer-overflow|WRITE of size|#0 0x' "$OUT/asan-w$w.txt" | sed 's/^/     /'
  grep -m1 -E 'hashsig.cpp:[0-9]+' "$OUT/asan-w$w.txt" | sed 's/^/     /'
  echo
done
echo "== w = 1: the divisor at L194 =="
"$OUT/hashsig" count 45 5 1 35 0 10 81920 0 > "$OUT/plain-w1.txt" 2>&1
echo "   exit $?  $(head -c 200 "$OUT/plain-w1.txt")"
echo
echo "== the arithmetic the two values give =="
python3 - <<'PY'
MAXL = 72
for w in (1, 2, 4, 8, 16, 256):
    logw = w.bit_length() - 1
    if logw == 0:
        print(f"   w {w:3d}: LOGW 0, n = 128 / 0, division by zero at hashsig.cpp:194")
        continue
    n = 128 // logw
    print(f"   w {w:3d}: LOGW {logw}, n = {n:3d} digits into int digit[{MAXL}]"
          f" -> {'fits' if n <= MAXL else f'{n - MAXL} ints ({4 * (n - MAXL)} bytes) past the end'}")
PY
