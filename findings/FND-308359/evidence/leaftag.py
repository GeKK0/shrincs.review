"""Beyond: the question this lease was given, which is about the stateful leaf
tag in hash.rs, not the stateless index. leaf_bytes writes one height byte and
eight big-endian index bytes; the model below is that encoding, checked for
injectivity over the edges of both ranges, and leaf_position is enumerated to
see whether a leaf height of 0 is reachable at all."""
FXMSS_HEIGHT = 255
FXMSS_INDEX_BITS = 64
BXMSS_MAX_DEPTH = 64

def leaf_bytes(leaf_height, leaf_index):
    assert 0 <= leaf_height < 256 and 0 <= leaf_index < (1 << 64)
    return bytes([leaf_height]) + leaf_index.to_bytes(8, "big")

edges = [0, 1, 255, 256, (1 << 32) - 1, 1 << 32, (1 << 32) + 1, (1 << 64) - 1]
tags = {}
for h in (0, 1, 254, 255):
    for i in edges:
        t = leaf_bytes(h, i)
        assert len(t) == 9, t
        assert t not in tags, "two positions share a tag: %r and %r" % (tags.get(t), (h, i))
        tags[t] = (h, i)
print("leaf tags built: %d, all nine bytes, all distinct" % len(tags))
print("  at leaf_index 2^32 the tag is %s, so the index is not truncated"
      % leaf_bytes(0, 1 << 32).hex())
print("  at leaf_index 2^64 - 1 the tag is %s" % leaf_bytes(0, (1 << 64) - 1).hex())
print("  the encoding is injective by construction: one byte of height followed by the")
print("  whole 64-bit index, so no two positions can collide and nothing is truncated.")
print()

def leaf_position(shape, depth, state_ctr):
    if depth == 0:
        return None
    if shape == "unbalanced":
        if state_ctr == depth:
            return (0, FXMSS_HEIGHT - depth)
        if state_ctr < depth:
            return (1, FXMSS_HEIGHT - 1 - state_ctr)
        return None
    if depth >= FXMSS_INDEX_BITS or state_ctr < (1 << depth):
        return (state_ctr, FXMSS_HEIGHT - depth)
    return None

zero = []
for depth in range(256):
    for ctr in (0, 1, 2, 253, 254, 255, 256):
        for shape in ("unbalanced", "balanced"):
            if shape == "balanced" and depth > BXMSS_MAX_DEPTH:
                continue          # Structure::balanced refuses it
            p = leaf_position(shape, depth, ctr)
            if p and p[1] == 0:
                zero.append((shape, depth, ctr, p))
print("positions with a leaf height of 0, over every depth and these counters:")
for z in zero[:6]:
    print("  %s tree of depth %d at counter %d gives (leaf_index, leaf_height) = %s" % z)
print("  %d such positions in this enumeration" % len(zero))
print()
print("So a leaf height of 0 is reachable, through an unbalanced tree of depth 255,")
print("whose constructor accepts every depth, and not through a balanced one, whose")
print("constructor refuses a depth above 64. This restates the pinned conditions in")
print("Python; it is not the compiled function, and the records this lease cites")
print("already answer the question itself.")
