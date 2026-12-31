#!/bin/sh
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), FRESH a second copy of it made anew for run 2, OUT the output directory, TMP scratch.
# Variants: the same comparison for the other headers of this target (ecmult.h, ecmult_gen.h, ecmult_const.h) and,
# beside it, field.h, which belongs to the field target.
SRC=${SRC:-$SRC}; OUT=${OUT:-$OUT}; cd "$SRC"
python3 "$OUT/docs.py" p521/src/ecmult.h:src/ecmult.h p521/src/ecmult_gen.h:src/ecmult_gen.h p521/src/ecmult_const.h:src/ecmult_const.h
python3 "$OUT/docs.py" -v p521/src/field.h:src/field.h
