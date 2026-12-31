#!/bin/sh
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), OUT the output directory, TMP scratch.
OUT=${OUT:-$OUT}; python3 "$OUT/model.py" 50
