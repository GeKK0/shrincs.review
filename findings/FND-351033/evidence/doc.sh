#!/bin/sh
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), FRESH a second copy of it made anew for run 2, OUT the output directory, TMP scratch.
# Repro: the port's p521/src/group.h and scalar.h against upstream libsecp256k1 at the port's base 813a75e, which
# the same pinned tree carries unmodified under src/ (each blob is checked against p521/UPSTREAM.md's ledger);
# and the comments inside p521_gej_impl_add_zinv_var against upstream's secp256k1_gej_impl_add_zinv_var.
SRC=${SRC:-$SRC}; OUT=${OUT:-$OUT}
cd "$SRC"
for f in group.h group_impl.h scalar.h; do h=$(git hash-object "src/$f" 2>/dev/null || python3 -c "import hashlib,sys;d=open(sys.argv[1],'rb').read();print(hashlib.sha1(b'blob %d\0'%len(d)+d).hexdigest())" "src/$f"); echo "upstream src/$f blob $h: in p521/UPSTREAM.md's ledger $(grep -c "$h" p521/UPSTREAM.md) time(s)"; done
python3 "$OUT/docs.py" -v p521/src/group.h:src/group.h p521/src/scalar.h:src/scalar.h
body() { awk -v f="$2" 'index($0, f) && /^SECP256K1_INLINE static void/ {p=1} p {print} p && /^}/ {exit}' "$1"; }
echo "inside add_zinv_var: upstream $(body src/group_impl.h secp256k1_gej_impl_add_zinv_var | grep -c '/\*') comment block(s), port $(body p521/src/group_impl.h p521_gej_impl_add_zinv_var | grep -c '/\*'); upstream's:"
body src/group_impl.h secp256k1_gej_impl_add_zinv_var | grep -E '/\*|^ +\*' | sed 's/^ */  /' | cut -c1-110
echo "upstream group.h above add_zinv_var and add_ge:"; grep -B1 -E "secp256k1_gej_add_(zinv_var|ge)\(" src/group.h | grep '/\*\*' | sed 's/^/  /'
echo "port group.h at the same declarations:"; grep -n -B1 -E "p521_gej_add_(zinv_var|ge)\(" p521/src/group.h | sed 's/^/  /'
