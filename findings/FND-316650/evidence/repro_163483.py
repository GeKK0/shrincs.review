#!/usr/bin/env python3
"""
FND-316650 clean-state reproduction of the worst-case arithmetic.

Model of the pinned source at shrincsnet/bitcoin-dev@d8b78453 (PIN-R4-net-node):
 - interpreter.cpp L2242-2291: witness-v2 P2MR spend pops the annex (any size,
   its bytes already counted), then the control block (>=33 bytes at depth 1,
   'no internal key'), then the leaf script (size NOT limited for tapscript-like
   SigVersions per L541-543), and initialises the per-input validation-weight
   budget to GetSerializeSize(witness.stack)+50 where witness.stack is the FULL
   original witness vector including annex bytes (L2289 for leaf 0xc4).
 - interpreter.cpp L414-455: every executed OP_CHECKSIG/OP_CHECKSIGVERIFY/
   OP_CHECKSIGADD with a non-empty signature subtracts
   VALIDATION_WEIGHT_PER_SIGOP_PASSED = 50 (script.h L62) BEFORE key-type
   dispatch and verification (EvalChecksigP2MR).
 - interpreter.cpp L536-569: the 10,000-byte script size and 201-opcode limits
   are enforced only for SigVersion::BASE and WITNESS_V0; leaf 0xc4 executions
   are subject to neither.
 - interpreter.cpp ExecuteWitnessScript: stack+altstack <= MAX_STACK_SIZE(1000)
   after each opcode; initial stack elements <= MAX_SCRIPT_ELEMENT_SIZE(520)
   for the 0xc4 leaf; CLEANSTACK: exactly one stack element at the end.

Attacker shape for a per-check charge C (consensus only; mined block contents
bypass relay standardness, and the annex is explicitly non-standard, see
interpreter.cpp L2250 and policy.cpp IsWitnessStandard):
    witness = [ 66-byte key, 132-byte sig, leaf script, 33-byte control,
                annex (0x50 ...), ]
    leaf script = (OP_2DUP OP_CHECKSIGVERIFY)^N, OP_2DROP, OP_1   (2N+2 bytes)
    initial stack = [key, sig]; every OP_2DUP re-materialises the same pair and
    every OP_CHECKSIGVERIFY executes one P-521 verification of the SAME valid
    (sig, key) over the same per-input signature message; annex is sized so the
    budget binds exactly: C*N <= serialized(witness)+50.
The block is one transaction with that single input plus one output; block
weight = 3*base + total = 4*base + serialized(witness).
"""
from math import floor

BLOCK_WU = 4_000_000          # consensus maximum block weight
COINBASE_WU = 600             # generous allowance for a minimal coinbase (sensitivity below)
TX_BASE_BYTES = 82           # 4(ver)+1(vin count)+41(input)+1(vout count)+31(P2WPKH out)+4(locktime)
BASE_WU = 4 * TX_BASE_BYTES   # 328

def cs(n):
    """CompactSize prefix length for an integer."""
    if n < 253: return 1
    if n <= 0xffff: return 3
    if n <= 0xffffffff: return 5
    return 9

def witness_ser(n_items, sizes):
    """Serialized size of a CScriptWitness stack (CompactSize count + items)."""
    w = cs(n_items)
    for s in sizes:
        w += cs(s) + s
    return w

def model(C, N, ann=None):
    """Return (feasible, witness_bytes, weight, annex_bytes) for N checks at charge C."""
    script = 2 * N + 2                      # (OP_2DUP OP_CHECKSIGVERIFY)^N + OP_2DROP + OP_1
    if ann is None:                          # annex that makes the budget bind exactly
        fixed = cs(5) + (cs(66) + 66) + (cs(132) + 132) + (cs(script) + script) + (cs(33) + 33)
        need = C * N - 50 - fixed            # budget bytes that the annex must supply
        ann = max(0, need)
    sizes = [66, 132, script, 33, ann]
    wbytes = witness_ser(5, sizes)
    budget = wbytes + 50                    # interpreter.cpp L2289 semantics
    weight = BASE_WU + 2 + wbytes           # +2 witness marker/flag bytes
    return (budget >= C * N and weight <= BLOCK_WU - COINBASE_WU), wbytes, weight, ann

def nmax(C):
    lo, hi = 0, BLOCK_WU // max(C, 1) + 10
    while lo < hi:                          # binary search the largest feasible N
        mid = (lo + hi + 1) // 2
        if model(C, mid)[0]: lo = mid
        else: hi = mid - 1
    return lo

print("Constants from the pinned source (interpreted): charge C applies per executed")
print("non-empty-signature check; budget GetSerializeSize(witness)+50 counts the annex;")
print("script-size and op-count limits do not apply to the 0xc4 leaf execution.\n")
print(f"{'charge':>8} {'max checks':>12} {'WU/check':>10} {'annex B':>12} {'script B':>12} {'witness B':>12}")
rows = {}
for C in (50, 103, 201, 370):
    N = nmax(C)
    ok, wb, wt, ann = model(C, N)
    rows[C] = N
    print(f"{C:>8} {N:>12} {wt/N:>10.2f} {ann:>12} {2*N+2:>12} {wb:>12}")

# Checks against prior records
print("\nCross-checks:")
print(f"  C=201 -> {rows[201]} checks; GRV-192850's charge-201 cap was 'at most 19,900':",
      "MATCH within 0.1%" if abs(rows[201] - 19900) <= 25 else "MISMATCH")
print(f"  ideal (BLOCK_WU-COINBASE_WU)/C for C=103 -> {(BLOCK_WU-COINBASE_WU)/103:.0f}",
      f"vs computed {rows[103]}")

# Sensitivity: coinbase allowance +/- 400 WU
print("\nSensitivity (coinbase 200 vs 1000 WU):")
for cb in (200, 1000):
    globals()['COINBASE_WU'] = cb
    print(f"  coinbase={cb:>4} WU: C=103 -> {nmax(103):>6}   C=370 -> {nmax(370):>6}")
globals()['COINBASE_WU'] = 600

# Wall-clock: single-input block == one CScriptCheck == one script-check worker
# (validation.cpp L2109-2120 builds one check per input; ConnectBlock's queue
#  barrier waits on it; cacheStore=false during real connects so every replay
#  re-verify s). Serial wall-clock = N * measured per-check time.
print("\nWorst-case single-thread ConnectBlock script time = N x t_per_check:")
t_ms = [(0.148, "GRV-192850 measure, Ryzen 9 5900X, -O2"),
        (0.31,  "FND-001143 measure, M2 Max, release build"),
        (0.33,  "GRV-144865 sandbox measure, clang++ -O2"),
        (0.9,   "doc/p2mr-pqc.md L309-311 figure")]
print(f"{'charge':>8} {'checks':>8} " + " ".join(f"{str(t)+' ms':>16}" for t, _ in t_ms))
for C in (50, 103, 201, 370):
    N = rows[C]
    print(f"{C:>8} {N:>8} " + " ".join(f"{N*t/1000:>13.2f} s  " for t, _ in t_ms))

# Ratio to a same-shape secp256k1 block at the same 50-unit charge and the
# question's premise ratios r = t_p521 / t_secp256k1 (7.4x nominal, ~14x fallback)
print("\nCPU ratio vs a same-shape secp256k1 block at charge 50 (premise r):")
for r in (7.4, 14):
    for C in (103, 370):
        print(f"  r={r:>4}: charge {C:>3} -> {50/C*r:6.2f}x today's worst-case block CPU")
