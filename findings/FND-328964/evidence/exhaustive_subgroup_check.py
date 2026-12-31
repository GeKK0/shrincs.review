#!/usr/bin/env python3
"""Own check (A7) for LSE-377744 / TASK-103064.

Reads the pinned p521/src/curves/p521_exhaustive_groups.h (blob 82c891fe) as data,
decodes the order-17 and order-61 constants from both limb layouts, and checks:

  1. Hasse bound: no curve over F_(2^521-1) can have 7, 17 or 61 points.
  2. On the order-17 build curve y^2 = x^3 - 3x + B17, points exist that satisfy the
     curve equation but are not killed by 17 (the header's own order-61 generator,
     and the first liftable small x).
  3. A model of the pinned libsecp521r1 packed66 parse (eckey_impl.h L23-38 ->
     group_impl.h L290-302: reserved bits zero, x < p, rhs square) accepts those
     points, while a model of upstream libsecp256k1 813a75e
     secp256k1_ge_is_in_correct_subgroup (group_impl.h L969-987, called at
     secp256k1.c L280) multiplies by EXHAUSTIVE_TEST_ORDER and rejects them.
  4. For such a point, scalars 1 and 18 (equal mod 17, as scalar_low_impl.h
     L33-36 reduces them) give different points.

No upstream code is executed; the C logic is re-implemented from reading it.
"""
import re
import sys
import hashlib

P = 2**521 - 1
# FIPS 186-5 / SP 800-186 P-521 group order (cofactor 1)
N521 = int(
    "01ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
    "fa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409", 16)


def limbs_to_int(limbs, radix):
    v = 0
    for i, l in enumerate(limbs):
        v |= l << (radix * i)
    return v


def parse_header(text):
    out = {}
    blocks = re.split(r"#(?:el)?if EXHAUSTIVE_TEST_ORDER == ", text)[1:]
    for blk in blocks:
        order = int(blk.split("\n", 1)[0].strip())
        vals = {}
        for name in ("B", "GX", "GY"):
            defs = re.findall(r"#  define P521_EXHAUSTIVE_%s_LIMBS \{([^}]*)\}" % name, blk)
            assert len(defs) == 2, (order, name, len(defs))
            l58 = [int(t.strip().rstrip("ULL").rstrip("U"), 16) for t in defs[0].split(",")]
            l25 = [int(t.strip().rstrip("U"), 16) for t in defs[1].split(",")]
            assert len(l58) == 9 and len(l25) == 21
            v58 = limbs_to_int(l58, 58)
            v25 = limbs_to_int(l25, 25)
            assert v58 == v25, (order, name)
            assert 0 <= v58 < P
            vals[name] = v58
        out[order] = vals
    return out


def on_curve(b, pt):
    x, y = pt
    return (y * y - (x * x * x - 3 * x + b)) % P == 0


def add(b, p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    x1, y1 = p1
    x2, y2 = p2
    if x1 == x2:
        if (y1 + y2) % P == 0:
            return None
        lam = (3 * x1 * x1 - 3) * pow(2 * y1, -1, P) % P
    else:
        lam = (y2 - y1) * pow(x2 - x1, -1, P) % P
    x3 = (lam * lam - x1 - x2) % P
    return (x3, (lam * (x1 - x3) - y1) % P)


def mul(b, k, pt):
    r = None
    a = pt
    while k:
        if k & 1:
            r = add(b, r, a)
        a = add(b, a, a)
        k >>= 1
    return r


def is_square(v):
    return v % P == 0 or pow(v, (P - 1) // 2, P) == 1


def sqrt(v):
    return pow(v, (P + 1) // 4, P)  # p = 3 mod 4


def packed66(pt):
    x, y = pt
    buf = bytearray(x.to_bytes(66, "big"))
    assert buf[0] & 0xfe == 0
    if y & 1:
        buf[0] |= 0x80
    return bytes(buf)


def model_p521_parse_packed(b, pub66):
    """Re-implementation of p521_eckey_pubkey_parse_packed + p521_ge_set_xo_var."""
    if pub66[0] & 0x7e:
        return None
    odd = (pub66[0] >> 7) & 1
    xb = bytes([pub66[0] & 1]) + pub66[1:]
    x = int.from_bytes(xb, "big")
    if x >= P:  # p521_fe_set_bytes_limit
        return None
    rhs = (x * x * x - 3 * x + b) % P
    if not is_square(rhs):
        return None
    y = sqrt(rhs)
    if (y & 1) != odd:
        y = (P - y) % P
    return (x, y)


def model_upstream_in_correct_subgroup(b, pt, order):
    """Upstream 813a75e group_impl.h L969-987 under EXHAUSTIVE_TEST_ORDER."""
    return mul(b, order, pt) is None


def main(path):
    raw = open(path, "rb").read()
    blob = hashlib.sha1(b"blob %d\0" % len(raw) + raw).hexdigest()
    print("header git blob:", blob)
    g = parse_header(raw.decode())
    print("orders in header:", sorted(g))

    # 1. Hasse bound
    s = 2 * __import__("math").isqrt(P) + 2  # > 2*sqrt(p)
    lo = P + 1 - s
    print("Hasse: every #E(F_p) >= p+1-2*sqrt(p) > 2^%d" % (lo.bit_length() - 1))
    for o in (7, 17, 61):
        print("  can a curve over F_(2^521-1) have %d points? %s" % (o, o >= lo))

    b17 = g[17]["B"]
    b61 = g[61]["B"]
    print("B(order 17) == B(order 61):", b17 == b61)
    G17 = (g[17]["GX"], g[17]["GY"])
    G61 = (g[61]["GX"], g[61]["GY"])
    print("G17 on curve:", on_curve(b17, G17), " 17*G17 == O:", mul(b17, 17, G17) is None)

    # 2. points on the order-17 build curve outside <G17>
    cands = [("header order-61 generator", G61)]
    for x in range(0, 100):
        rhs = (x ** 3 - 3 * x + b17) % P
        if rhs and is_square(rhs):
            y = sqrt(rhs)
            if y & 1:
                y = P - y
            cands.append(("first liftable x = %d (even y)" % x, (x, y)))
            break

    for label, pt in cands:
        print("---", label)
        print("  on order-17 curve:", on_curve(b17, pt))
        print("  17*Q == O:", mul(b17, 17, pt) is None, " 61*Q == O:", mul(b17, 61, pt) is None)
        enc = packed66(pt)
        print("  packed66:", enc.hex())
        parsed = model_p521_parse_packed(b17, enc)
        print("  libsecp521r1 packed66 parse model (order-17 build): %s"
              % ("accept" if parsed == pt else "reject"))
        if parsed is not None:
            ok = model_upstream_in_correct_subgroup(b17, parsed, 17)
            print("  upstream 813a75e is_in_correct_subgroup model (ORDER=17): %s"
                  % ("accept" if ok else "reject"))
        q1 = mul(b17, 1, pt)
        q18 = mul(b17, 18, pt)
        print("  scalar 18 reduces to %d mod 17; [1]Q == [18]Q: %s" % (18 % 17, q1 == q18))

    # control: subgroup points are accepted by both models
    for k in (1, 5, 16):
        pt = mul(b17, k, G17)
        enc = packed66(pt)
        parsed = model_p521_parse_packed(b17, enc)
        print("control [%d]G17: p521 parse %s, upstream subgroup %s" % (
            k, "accept" if parsed == pt else "reject",
            "accept" if model_upstream_in_correct_subgroup(b17, parsed, 17) else "reject"))
    # control: production P-521 order n kills G (cofactor 1, upstream check is a no-op)
    B521 = int("0051953eb9618e1c9a1f929a21a0b68540eea2da725b99b315f3b8b489918ef109e156193951ec7e937b1652c0bd3bb1bf073573df883d2c34f1ef451fd46b503f00", 16)
    GX = int("00c6858e06b70404e9cd9e3ecb662395b4429c648139053fb521f828af606b4d3dbaa14b5e77efe75928fe1dc127a2ffa8de3348b3c1856a429bf97e7e31c2e5bd66", 16)
    GY = int("011839296a789a3bc0045c8a5fb42c7d1bd998f54449579b446817afbd17273e662c97ee72995ef42640c550b9013fad0761353c7086a272c24088be94769fd16650", 16)
    print("control production: G on P-521:", on_curve(B521, (GX, GY)),
          " n*G == O:", mul(B521, N521, (GX, GY)) is None)


if __name__ == "__main__":
    main(sys.argv[1])
