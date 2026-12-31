#!/usr/bin/env python3
"""Checks fecheck's output exactly. For each case, with v the input's value and p = 2^521 - 1:
normalize and normalize_var must give the same limbs, each limb within P521_FE_M (the top within
P521_FE_TOPM), of value v mod p (so below p: p itself must come out as 0); normalize_weak must keep
v mod p with limbs within its magnitude-1 bound (low limbs <= 2*M, top <= 2*TOPM, as
p521_fe_verify allows for magnitude 1); both zero tests must equal (v mod p == 0).
Written for this lease. Usage: fecheck.py <file> [<file> ...]"""
import sys

P = 2**521 - 1
for path in sys.argv[1:]:
    lines = open(path).read().split("\n")
    nl = int(lines[0].split()[1])
    bits = 58 if nl == 9 else 25
    M, TOPM = (1 << bits) - 1, (1 << (521 - bits * (nl - 1))) - 1
    val = lambda ls: sum(x << (bits * i) for i, x in enumerate(ls))
    bad, cases, zeros, p_or_above = [], 0, 0, 0
    for ln in lines[1:]:
        if not ln:
            continue
        parts = ln.split(";")
        inp, nrm, nvar, weak = ([int(x, 16) for x in parts[j].split(",")] for j in range(4))
        z0, z1 = int(parts[4]), int(parts[5])
        cases += 1
        v = val(inp) % P
        zeros += v == 0
        p_or_above += val(inp) >= P
        why = []
        if nrm != nvar: why.append("normalize != normalize_var")
        if val(nrm) != v or any(x > M for x in nrm[:-1]) or nrm[-1] > TOPM: why.append("normalize value or bound")
        if val(weak) % P != v or any(x > 2 * M for x in weak[:-1]) or weak[-1] > 2 * TOPM: why.append("normalize_weak")
        if z0 != (v == 0) or z1 != (v == 0): why.append(f"zero tests {z0},{z1} for value {'0' if v == 0 else 'non-zero'}")
        if why:
            bad.append((cases, why))
    print(f"{path.split('/')[-1]}: {nl} limbs of {bits} bits: {cases} cases ({zeros} of value 0 mod p, {p_or_above} with limbs worth p or more); "
          f"wrong: {len(bad)} {bad[:5]}")
