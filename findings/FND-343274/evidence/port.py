#!/usr/bin/env python3
"""Does FND-323439's index-width split reach this lease's pins?

The port move. FND-323439 (medium, discrepancy, PIN-EXT-ext-hashstone-crypto-r2) is a cross-revision
wire split: SHRINCS/shrincs-bip sets FXMSS_INDEX_BITS to 64 and BXMSS_MAX_DEPTH to 64, giving
indices of five to eight bytes at depths 33 to 255, while BIP-363 and the verifier-only Hashstone R2
C++ cap indices at 32 bits. The same defect is looked for here by running the two formulas against
every stateful SHRINCS signature the pinned corpus contains, rather than by reading the constant.

A stateful signature is 1 + N + ceil(min(D, INDEX_BITS)/8) + 2 + WOTS_C_CHAINS_SIZE + D*N bytes,
where D = 255 - sig[0] is the depth. With N = 16 and WOTS_C_CHAINS_SIZE = 512, a 32-bit cap and a
64-bit cap differ for every depth above 32, by one to four bytes, so each signature in the corpus
tells which rule produced it.

Usage: python3 -I port.py <vectors.json> [more.json ...]
"""
import json
import sys

HEIGHT = 255
N = 16
WOTS_C_CHAINS_SIZE = 512
STATELESS_SIZE = 5777
STATEFUL_MIN = 548
STATEFUL_MAX = 4615


def size_for(indicator, index_bits):
    if indicator == HEIGHT:
        return STATELESS_SIZE
    depth = HEIGHT - indicator
    index_size = (min(depth, index_bits) + 7) // 8
    return 1 + N + index_size + 2 + WOTS_C_CHAINS_SIZE + depth * N


def main():
    print("  the two rules, where they part (depth, 32-bit size, 64-bit size):")
    for depth in (1, 31, 32, 33, 40, 64, 65, 128, 255):
        indicator = HEIGHT - depth
        print("    depth %-4d %-8d %-8d %s"
              % (depth, size_for(indicator, 32), size_for(indicator, 64),
                 "same" if size_for(indicator, 32) == size_for(indicator, 64) else "differ"))
    print()
    print("  the smallest and largest stateful sizes under the 32-bit rule: %d and %d; the node's"
          " own constants are %d and %d"
          % (min(size_for(i, 32) for i in range(0, HEIGHT)),
             max(size_for(i, 32) for i in range(0, HEIGHT)), STATEFUL_MIN, STATEFUL_MAX))
    print()
    totals = {"32-bit": 0, "64-bit": 0, "neither": 0, "stateless": 0}
    deepest = 0
    for path in sys.argv[1:]:
        rows = json.load(open(path, encoding="utf-8"))
        found = 0
        for i, row in enumerate(rows):
            for kind in ("success", "failure"):
                if kind not in row or not isinstance(row[kind], dict):
                    continue
                for item in row[kind].get("witness", []):
                    raw = bytes.fromhex(item)
                    if len(raw) < STATEFUL_MIN or len(raw) > STATELESS_SIZE:
                        continue
                    indicator = raw[0]
                    thirty_two = size_for(indicator, 32)
                    sixty_four = size_for(indicator, 64)
                    # A signature may carry a hash type byte, so both lengths are allowed.
                    if len(raw) in (thirty_two, thirty_two + 1):
                        totals["stateless" if indicator == HEIGHT else "32-bit"] += 1
                        found += 1
                        deepest = max(deepest, HEIGHT - indicator if indicator != HEIGHT else 0)
                    elif len(raw) in (sixty_four, sixty_four + 1):
                        totals["64-bit"] += 1
                        found += 1
                        print("    %s row %d: a signature of %d bytes at depth %d matches the "
                              "64-bit rule" % (path, i, len(raw), HEIGHT - indicator))
                    else:
                        totals["neither"] += 1
        print("  %-62s %d elements examined as signatures" % (path, found))
    print()
    print("  signatures matching the 32-bit rule: %d; the 64-bit rule: %d; stateless: %d;"
          " neither, so not signatures: %d"
          % (totals["32-bit"], totals["64-bit"], totals["stateless"], totals["neither"]))
    print("  the deepest stateful signature in these files: depth %d" % deepest)
    return 0


if __name__ == "__main__":
    sys.exit(main())
