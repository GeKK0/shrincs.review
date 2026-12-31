#!/usr/bin/env bash
set -euo pipefail

CHECKOUT="<CRYPTO_NOTES_OR_REF_REPO:anthropic-000011>"
SRC="$CHECKOUT/notes/000011-bitcoin-upgrade/scripts/validation/verify_time.c"
VEC="$CHECKOUT/notes/000011-bitcoin-upgrade/scripts/schnorr/vectors.out"
OPENSSL_DIR="$(brew --prefix openssl)"
GMP_DIR="$(brew --prefix gmp)"

echo "=== Commit & line 454-458 check ==="
git -C "$CHECKOUT" rev-parse HEAD
nl -ba "$SRC" | sed -n '190p;451,459p'

echo ""
echo "=== 1. Unmodified verify_time.c under clang -O2 -fsanitize=address,undefined ==="
clang -O2 -g -fsanitize=address,undefined -fno-omit-frame-pointer \
  -I"$OPENSSL_DIR/include" -I"$GMP_DIR/include" \
  -L"$OPENSSL_DIR/lib" -L"$GMP_DIR/lib" \
  "$SRC" -lcrypto -lgmp -o /tmp/w_a000011_c_unmod
/tmp/w_a000011_c_unmod "$VEC" 2>&1

echo ""
echo "=== 2. Unmodified verify_time.c with -fno-sanitize-recover=all (fail-fast) ==="
clang -O2 -g -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer \
  -I"$OPENSSL_DIR/include" -I"$GMP_DIR/include" \
  -L"$OPENSSL_DIR/lib" -L"$GMP_DIR/lib" \
  "$SRC" -lcrypto -lgmp -o /tmp/w_a000011_c_failfast
set +e
/tmp/w_a000011_c_failfast "$VEC" 2>&1
RC=$?
set -e
echo "fail-fast exit code: $RC"
test "$RC" -ne 0

echo ""
echo "=== 3. Temporary /tmp copy with parenthesized (i - 66) and (i - 98) ==="
python3 -c '
p = "'"$SRC"'"
s = open(p).read()
old = "in.message + i - 66 : in.signature + i - 98"
new = "in.message + (i - 66) : in.signature + (i - 98)"
assert s.count(old) == 1
open("/tmp/w_a000011_c_fixed.c", "w").write(s.replace(old, new))
'
clang -O2 -g -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer \
  -I"$OPENSSL_DIR/include" -I"$GMP_DIR/include" \
  -L"$OPENSSL_DIR/lib" -L"$GMP_DIR/lib" \
  /tmp/w_a000011_c_fixed.c -lcrypto -lgmp -o /tmp/w_a000011_c_fixed
/tmp/w_a000011_c_fixed "$VEC" 2>&1
echo "fixed exit code: $?"

echo ""
echo "=== 4. Exact count of UB pointer formations across w in {0,1} ==="
python3 -c '
msg_ub = sum(1 for w in range(2) for i in range(66 + 32 + 132) if 66 <= i < 98 and i > 32)
sig_ub = sum(1 for w in range(2) for i in range(66 + 32 + 132) if i >= 98 and i > 133)
print(f"UB pointer formations: message={msg_ub} (i=66..97, 34..65 bytes past end), signature={sig_ub} (i=134..229, 1..96 bytes past end), total={msg_ub + sig_ub}")
'
