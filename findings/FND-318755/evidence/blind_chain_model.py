#!/usr/bin/env python3
"""Own model (LSE-366320) of the two blinding updates that secp521r1_context_randomize
performs at bitcoin-hashstone/bitcoin 99618baa (vendored libsecp521r1 0b8f672835):

  gen blind   (ecmult_gen_impl.h L139-164):
      out = SHAKE256("p521/gen_blind/1" || b66(scalar_offset) || seed32)[0:132]
      b = int(out[66:132]) mod n (0 -> 1);  scalar_offset' = diff - b mod n
  const blind (p521_impl.h L784-818):
      buf = SHAKE256 libp521/v4 frame(tag "ctx/ecmult-const-blind", out_len 82) over seed32 only
      scalar_blind = LE u32 words of buf[0:16], bit 127 forced; z_blind from buf[16:82]

Default (fresh context or randomize(NULL)): scalar_offset = diff - 1 (L127-137).
Python hashlib.shake_256 is FIPS 202 SHAKE256. Reads no upstream code; constants are
re-derived from the pinned source text (order n from curves/secp521r1.h L43, 9x58 limbs).
"""
import hashlib
import struct

LIMBS = [0x036fb71e91386409, 0x01726e226711ebae, 0x00148f709a5d03bb, 0x020efcbe59adff30,
         0x03fffffffa518687, 0x03ffffffffffffff, 0x03ffffffffffffff, 0x03ffffffffffffff,
         0x01ffffffffffffff]
N = sum(l << (58 * i) for i, l in enumerate(LIMBS))
COMB_BITS = 11 * 6 * 8
DIFF = ((1 << (COMB_BITS - 1)) - pow(2, -1, N)) % N  # 2^527 + (-1/2) mod n
TAG = b"p521/gen_blind/1"


def gen_blind(scalar_offset, seed32):
    out = hashlib.shake_256(TAG + scalar_offset.to_bytes(66, "big") + seed32).digest(132)
    b = int.from_bytes(out[66:132], "big") % N or 1
    return (DIFF - b) % N, out


def frame(data):
    return struct.pack(">Q", len(data)) + data


def const_blind(seed32):
    tag = b"ctx/ecmult-const-blind"
    msg = frame(b"libp521/v4") + frame(b"SHAKE256") + frame(tag) + struct.pack(">Q", 82) + frame(seed32)
    buf = hashlib.shake_256(msg).digest(82)
    words = list(struct.unpack("<4I", buf[:16]))
    words[3] |= 0x80000000
    sb = sum(w << (32 * i) for i, w in enumerate(words))
    return sb, buf


class Ctx:
    def __init__(self):
        self.scalar_offset = (DIFF - 1) % N  # deterministic default
        self.const = None  # enabled = 0

    def randomize(self, seed32):
        self.scalar_offset, gout = gen_blind(self.scalar_offset, seed32)
        sb, cbuf = const_blind(seed32)
        self.const = (sb, cbuf)
        return gout, cbuf


def h8(b):
    return hashlib.sha256(b).hexdigest()[:16]


def main():
    assert N.bit_length() == 521 and N % 2 == 1
    C = bytes(32)  # constant all-zero seed, e.g. a failed TRNG
    S = hashlib.sha256(b"LSE-366320 example high-entropy seed").digest()
    print("n = 0x%x" % N)
    print("diff - 1 (default scalar_offset) b66 digest:", h8(((DIFF - 1) % N).to_bytes(66, "big")))
    rows = []
    for boot in (1, 2):
        ctx = Ctx()
        for call in (1, 2, 3):
            g, c = ctx.randomize(C)
            rows.append(("boot%d C call%d" % (boot, call), h8(g), h8(c), "%032x" % ctx.const[0]))
    ctx = Ctx()
    ctx.randomize(S)
    g, c = ctx.randomize(C)
    rows.append(("boot3 S then C", h8(g), h8(c), "%032x" % ctx.const[0]))
    print("%-16s %-17s %-17s %s" % ("sequence", "gen squeeze", "const squeeze", "const scalar_blind"))
    for r in rows:
        print("%-16s %-17s %-17s %s" % r)
    gen = [r[1] for r in rows]
    const = [r[2] for r in rows]
    print("gen: boot1 call1 == boot2 call1:", gen[0] == gen[3])
    print("gen: distinct within boot1 calls 1-3:", len(set(gen[0:3])) == 3)
    print("gen: S-then-C differs from fresh C:", gen[6] != gen[0])
    print("const: all seven C-final rows identical:", len(set(const)) == 1)


if __name__ == "__main__":
    main()
