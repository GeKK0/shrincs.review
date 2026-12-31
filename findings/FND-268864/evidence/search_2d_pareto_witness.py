#!/usr/bin/env python3
"""F0 witness for Candidate 1: search.py few_time_options() 2D Pareto pruning ignores verify cost."""
import ast
import subprocess
import sys
import tempfile
from functools import cache
from pathlib import Path
from types import ModuleType

import numpy as np

sys.dont_write_bytecode = True
FRONTIER = Path(
    "<LOCAL_PATH>"
    "/scratch/ref/anthropic-000011/notes/000011-bitcoin-upgrade/scripts/frontier"
)
sys.path.insert(0, str(FRONTIER))
import search

# Load compare.py without invoking top-level report() / draw()
src = (FRONTIER / "compare.py").read_text()
tree = ast.parse(src)
tree.body = [
    n
    for n in tree.body
    if not (isinstance(n, ast.Expr) and isinstance(n.value, ast.Call) and getattr(n.value.func, "id", None) in ("report", "draw"))
]
cmp_mod = ModuleType("compare")
cmp_mod.__file__ = str(FRONTIER / "compare.py")
exec(compile(tree, str(FRONTIER / "compare.py"), "exec"), vars(cmp_mod))


@cache
def few_time_options_3d(load, slh_dsa):
    """Exact 3D Pareto frontier over (size, sign, verify) on the identical candidate set."""
    found = []
    for k in range(5, search.MAX_K + 1):
        sizes = (
            [k << a for a in range(4, 22)]
            if slh_dsa
            else [c << a for a in range(6, 21) for c in range(8, 16)]
        )
        t = next((t for t in sizes if search.security(load, k, t, not slh_dsa) >= 128), None)
        for m in [] if not t else [0] if slh_dsa else range(1, search.MAX_M):
            row = (*search.few_time(k, t, m), k, t, m)
            if row[1] < 1e9:
                found.append(row)
    found.sort(key=lambda r: (r[1], r[0], r[2]))
    best = []
    for row in found:
        if not any(b[0] <= row[0] and b[1] <= row[1] and b[2] <= row[2] for b in best):
            best.append(row)
    return np.array(best)


def smallest_3d(log_signatures, sign, verify=1e9, slh_dsa=False):
    found = []
    for h in range(log_signatures - 7, log_signatures + 13):
        a = search.hypertree_options(h, slh_dsa)
        b = few_time_options_3d(log_signatures - h, slh_dsa)
        a = a[(a[:, 1] < sign) & (a[:, 2] < verify)]
        if len(a) == 0 or len(b) == 0:
            continue
        size, s, v = (a[:, None, i] + b[None, :, i] for i in range(3))
        score = np.where((s <= sign) & (v <= verify), size + v / 1e6, np.inf)
        if np.isfinite(score).any():
            i, j = np.unravel_index(score.argmin(), score.shape)
            found.append((score[i, j], search.Params(*map(int, [*a[i, 3:], *b[j, 3:]]))))
    return min(found)[1] if found else None


_, S, V = search.cost(search.SHRINCS)
search_out = (FRONTIER / "search.out").read_text().splitlines()
compare_out = (FRONTIER / "compare.out").read_text().splitlines()

# Case 1: search.out line 36 (custom, 2^20, sign x2, verify x1)
p_orig_1 = search.smallest(20, 2 * S, 1 * V, False)
p_3d_1 = smallest_3d(20, 2 * S, 1 * V, False)
c_orig_1, c_3d_1 = search.cost(p_orig_1), search.cost(p_3d_1)
assert c_orig_1[0] == 2988 and "2988 B" in search_out[35]
assert c_3d_1[0] == 2972 and c_3d_1[1] <= 2 * S and c_3d_1[2] <= V
assert search.security(20 - p_3d_1.h, p_3d_1.k, p_3d_1.t, True) >= 128
print("[1] search.out:36 (custom, 2^20, sign<=2*S, verify<=1*V):")
print(f"    search.py (2D Pareto): {c_orig_1[0]} B, sign={c_orig_1[1]:.0f}, verify={c_orig_1[2]}, params={tuple(p_orig_1)}")
print(f"    3D Pareto (exact)    : {c_3d_1[0]} B, sign={c_3d_1[1]:.0f} <= {2*S:.0f}, verify={c_3d_1[2]} <= {V}, sec={search.security(20-p_3d_1.h, p_3d_1.k, p_3d_1.t, True):.2f}b, params={tuple(p_3d_1)}")
ft1 = search.few_time(p_3d_1.k, p_3d_1.t, p_3d_1.m)
dom1 = [r for r in search.few_time_options(20 - p_3d_1.h, False) if r[0] <= ft1[0] and r[1] <= ft1[1]][-1]
print(f"    Pruned few_time row  : size={ft1[0]}, sign={ft1[1]:.0f}, verify={ft1[2]} (k={p_3d_1.k}, t={p_3d_1.t}, m={p_3d_1.m})")
print(f"    Culprit 2D-dom row   : size={dom1[0]:.0f}, sign={dom1[1]:.0f}, verify={dom1[2]:.0f} (k={dom1[3]:.0f}, t={dom1[4]:.0f}, m={dom1[5]:.0f}) -> verify exceeds V!")

# Case 2: compare.out line 98 (BY_VERIFY[40] first point, sign<=81ms, verify<=STEPS[idx])
v_step = next(v for v in cmp_mod.STEPS if 178 <= V * v / cmp_mod.VERIFY < 180)
v_lim = V * v_step / cmp_mod.VERIFY
p_orig_2 = search.smallest(40, S, v_lim, False)
p_3d_2 = smallest_3d(40, S, v_lim, False)
c_orig_2, c_3d_2 = search.cost(p_orig_2), search.cost(p_3d_2)
assert c_orig_2[0] == 5440 and "5440 (" in compare_out[97]
assert c_3d_2[0] == 5424 and c_3d_2[1] <= S and c_3d_2[2] <= v_lim
assert search.security(40 - p_3d_2.h, p_3d_2.k, p_3d_2.t, True) >= 128
print(f"\n[2] compare.out:98 (verification, 40, verify<={v_step:.4f} ms => {v_lim:.2f} 8-lane calls):")
print(f"    search.py (2D Pareto): {c_orig_2[0]} B, sign={c_orig_2[1]:.0f}, verify={c_orig_2[2]}, params={tuple(p_orig_2)}")
print(f"    3D Pareto (exact)    : {c_3d_2[0]} B, sign={c_3d_2[1]:.0f} <= {S:.0f}, verify={c_3d_2[2]} <= {v_lim:.2f}, sec={search.security(40-p_3d_2.h, p_3d_2.k, p_3d_2.t, True):.2f}b, params={tuple(p_3d_2)}")
ft2 = search.few_time(p_3d_2.k, p_3d_2.t, p_3d_2.m)
dom2 = [r for r in search.few_time_options(40 - p_3d_2.h, False) if r[0] <= ft2[0] and r[1] <= ft2[1]][-1]
print(f"    Pruned few_time row  : size={ft2[0]}, sign={ft2[1]:.0f}, verify={ft2[2]} (k={p_3d_2.k}, t={p_3d_2.t}, m={p_3d_2.m})")
print(f"    Culprit 2D-dom row   : size={dom2[0]:.0f}, sign={dom2[1]:.0f}, verify={dom2[2]:.0f} (k={dom2[3]:.0f}, t={dom2[4]:.0f}, m={dom2[5]:.0f}) -> combined verify 180 > {v_lim:.2f}!")

# Case 3: tie-breaker violations in search.out:48, search.out:53, compare.out:91-92
print("\n[3] Tie-breaker violations (smallest() docstring: 'ties going to the faster verifier'):")
for label, q, s_l, v_l in [
    ("search.out:48 (q=40, 10xS, 100xV)", 40, 10 * S, 100 * V),
    ("search.out:53 (q=64, 10xS, 100xV)", 64, 10 * S, 100 * V),
    ("compare.out:92 (q=64, 810ms, 0.547ms)", 64, 10 * S, V * cmp_mod.LOOSE / cmp_mod.VERIFY),
]:
    po, pe = search.smallest(q, s_l, v_l, False), smallest_3d(q, s_l, v_l, False)
    co, ce = search.cost(po), search.cost(pe)
    assert co[0] == ce[0] and ce[2] < co[2]
    print(f"    {label}: same {co[0]} B, orig verify={co[2]} > exact verify={ce[2]} ({tuple(pe)})")

# Case 4: Verify both strictly smaller parameter sets sign & verify in hashsig.cpp
print("\n[4] End-to-end verification in hashsig.cpp:")
with tempfile.TemporaryDirectory() as tmp:
    exe = f"{tmp}/hashsig"
    subprocess.check_call(["g++", "-O2", "-w", str(FRONTIER / "hashsig.cpp"), "-o", exe])
    for label, p, expected_bytes in [("2972 B set", p_3d_1, 2972), ("5424 B set", p_3d_2, 5424)]:
        args = [str(x) for x in p]
        vec = bytes.fromhex(subprocess.check_output([exe, "vector", *args], text=True).strip())
        cnt = subprocess.check_output([exe, "count", *args], text=True).strip()
        assert len(vec) - 32 == expected_bytes
        print(f"    {label} ({' '.join(args)}): sig_len={len(vec)-32} B (valid), count=[{cnt}]")

print("\nWITNESS PASS: few_time_options() 2D Pareto pruning drops strictly smaller and faster-verifying valid sets.")
