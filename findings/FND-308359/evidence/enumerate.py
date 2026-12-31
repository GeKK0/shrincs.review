"""Move 9: a bounded, exhaustive check of the leaf-index reduction, and what
halving it does to the space of one-time keys. A bottom-layer one-time key in
this hypertree is picked by a tree index and a leaf index together: the tree
index is SPHX_TREE_INDEX_BITS = SPHX_XMSS_HEIGHT * (SPHX_LAYER_COUNT - 1) bits,
read from src/stateless.rs:19 with SPHX_LAYER_COUNT at :10, and the leaf index
is SPHX_XMSS_HEIGHT bits, so the two together address 2^45 one-time keys, not
512. The figures below are over that space."""
XMSS_HEIGHT = 9
LAYER_COUNT = 5
TREE_INDEX_BITS = XMSS_HEIGHT * (LAYER_COUNT - 1)
LEAVES = 1 << XMSS_HEIGHT

same = diff = 0
for v in range(1 << 16):          # every value the two digest bytes can take
    if v % LEAVES == v % (LEAVES // 2):
        same += 1
    else:
        diff += 1
print("values the two digest bytes can take: %d" % (1 << 16))
print("  the pinned reduction, modulo %d, and the narrowed one, modulo %d, agree on"
      % (LEAVES, LEAVES // 2))
print("  %d of them, %.1f per cent, and differ on %d, %.1f per cent"
      % (same, 100.0 * same / (1 << 16), diff, 100.0 * diff / (1 << 16)))
print("  leaves of a bottom tree the pinned reduction can select: %d of %d"
      % (len({v % LEAVES for v in range(1 << 16)}), LEAVES))
print("  leaves the narrowed reduction can select: %d"
      % len({v % (LEAVES // 2) for v in range(1 << 16)}))
print()
print("one-time keys the two indices address together:")
print("  tree index bits %d, leaf index bits %d, so 2^%d keys as pinned"
      % (TREE_INDEX_BITS, XMSS_HEIGHT, TREE_INDEX_BITS + XMSS_HEIGHT))
print("  with the leaf index narrowed by one bit: 2^%d keys, half as many"
      % (TREE_INDEX_BITS + XMSS_HEIGHT - 1))
print("  so for two signatures under one key the chance that both pick the same")
print("  one-time key is 2^-%d as pinned and 2^-%d narrowed, which is twice as likely,"
      % (TREE_INDEX_BITS + XMSS_HEIGHT, TREE_INDEX_BITS + XMSS_HEIGHT - 1))
print("  and for q signatures the whole birthday curve shifts by the same single bit.")
print("  Both numbers are far below any practical concern: the point of this record is")
print("  that the tests cannot tell the two apart, not that either is unsafe.")
print()
print("This enumerates the reduction itself, not the compiled function: it is the same")
print("arithmetic written in Python, over every input the two bytes admit. The one-time")
print("key counts are read from the constants, not measured.")
