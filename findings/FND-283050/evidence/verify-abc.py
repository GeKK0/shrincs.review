"""Independent verification of FND-007406's three-decision-input claim.

Model (FND-007406): a fixed permutation routes the 128 grind-output bits to the
32x4 digit slots, each bit used exactly once. A decision test observes only
whether the digit sum equals 240. The three decision inputs A, B, C from
FND-007406 should detect every permutation that can change the sum.
"""
from itertools import combinations
import random

INPUTS = {
    "A": "00888888888888888888888888888888",
    "B": "cc444444444444444444cccccccccccc",
    "C": "aaaaaaaaaaaaaaaaaaaa2222222222aa",
}


def digits_of(hexstr):
    """32 nibbles, most significant first (base_2b order)."""
    x = bytes.fromhex(hexstr)
    return [(x[i >> 1] >> 4) if (i % 2 == 0) else (x[i >> 1]) % 16 for i in range(32)]


def bitvec(hexstr):
    """Slot s = 4*d + b holds digit d's bit b (weight 2**b)."""
    return [digs[d] % 2 ** (b + 1) // 2 ** b for d in range(32) for b in range(4)]


def bitvec2(hexstr):
    digs = digits_of(hexstr)
    return [(digs[d] >> b) % 2 for d in range(32) for b in range(4)]


W = [1, 2, 4, 8] * 32  # weight of slot 4d+b is 2**b

bv = {name: bitvec2(hx) for name, hx in INPUTS.items()}
for name, v in bv.items():
    total = sum(W[s] * v[s] for s in range(128))
    assert total == 240, (name, total)

# 1. Every single transposition of destination slots.
cross_detected = within_undetected = cross_undetected = 0
for i, j in combinations(range(128), 2):
    detected = False
    for v in bv.values():
        mutated = 240 + (W[i] - W[j]) * (v[j] - v[i])
        if mutated != 240:
            detected = True
            break
    if W[i] == W[j]:
        assert not detected, "within-weight transposition changed a sum?!"
        within_undetected += 1
    else:
        if detected:
            cross_detected += 1
        else:
            cross_undetected += 1
print("single transpositions: cross-weight detected", cross_detected,
      "| within-weight (sum-preserving) undetected", within_undetected,
      "| cross-weight MISSED", cross_undetected)
assert cross_undetected == 0
assert cross_detected == 6144 and within_undetected == 1984

# 2. Random products of up to 12 transpositions (arbitrary permutations).
random.seed(283050)
tested = missed = 0
for _ in range(5000):
    perm = list(range(128))
    for _ in range(random.randint(1, 12)):
        i, j = random.sample(range(128), 2)
        perm[i], perm[j] = perm[j], perm[i]
    weight_change = any(W[perm[s]] != W[s] for s in range(128))
    if not weight_change:
        continue  # sum-preserving: no decision test can or should detect it
    tested += 1
    detected = any(
        sum(W[s] * v[perm[s]] for s in range(128)) != 240 for v in bv.values()
    )
    if not detected:
        missed += 1
print("random weight-reassigning permutations tested", tested, "| missed by A/B/C", missed)
assert missed == 0
print("VERIFIED: A/B/C detect every sum-changing permutation tested; "
      "sum-preserving ones are exactly the within-weight moves.")
