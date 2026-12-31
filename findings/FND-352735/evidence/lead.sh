#!/bin/sh
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), OUT the output directory, TMP scratch.
# Lead from an earlier lease (field target): the port's p521/src/field.h against upstream src/field.h at the base
# 813a75e carried in the same tree; for each function declared in both, is there a comment above the declaration.
SRC=${SRC:-$SRC}; OUT=${OUT:-$OUT}; cd "$SRC"
h=$(git hash-object src/field.h); echo "upstream src/field.h blob $h: in UPSTREAM.md $(grep -c "$h" p521/UPSTREAM.md) time(s)"
python3 "$OUT/docs.py" -v p521/src/field.h:src/field.h
echo "magnitude words in the port's field.h: $(grep -ci magnitude p521/src/field.h); in upstream's: $(grep -ci magnitude src/field.h)"
