#!/usr/bin/env python3
"""
F0 executable witness for PIN-EXT-ext-rfc9496-decaf448
(cfrg/draft-irtf-cfrg-ristretto255 @ fa5a0f4d4233a0135ba8b4cdd54b27d43905a008)

Demonstrates that RFC 9496 ristretto255 Appendix A.2 (#invalid255, L896-940)
fails to detect an RFC 7748 MSB-masking decoder (clearing bit 255) — as well as
a decoder that skips s >= p with a raw-LSB sign check, and their combination
(verbatim RFC 7748 decodeUCoordinate + raw-LSB sign check) — directly
contradicting Section 4.3.1 (#decoding255, L409-411).

All three broken decoders pass 62/62 Appendix A test vectors (16 B[0..15] +
29 #invalid255 + 11 uniform-byte derivation + 6 SQRT_RATIO_M1), yet break
encoding non-malleability on 100% of all l ristretto255 group elements.
"""

import re
import sys

MD_PATH = (
    "<LOCAL_PATH>"
    "12cecac3-7cb2-43da-b20c-e0316124966d/scratch/ref/"
    "ext-rfc9496-decaf448/draft-irtf-cfrg-ristretto255-decaf448.md"
)

# Normative ristretto255 constants (Section 4 & 4.1, L327, L345-351)
p = 2**255 - 19
l = 2**252 + 27742317777372353535851937790883648493
D = 37095705934669439343138083508754565189542113879843219016388785533085940283555
SQRT_M1 = 19681161376707505956807079304988542015446066515923890162744021073123829784752
SQRT_AD_MINUS_ONE = 25063068953384623474111414158702152701244531502492656460079210482610430750235
INVSQRT_A_MINUS_D = 54469307008909316920995813868745141605393597292927456921205312896311721017578
ONE_MINUS_D_SQ = 1159843021668779879193775521855586647937357759715417654439879720876111806838
D_MINUS_ONE_SQ = 40440834346308536858101042469323190826248399146238708352240133220865137265952


def is_negative(e: int) -> bool:
    return (e % p) % 2 == 1


def ct_abs(u: int) -> int:
    u %= p
    return (-u) % p if is_negative(u) else u


def sqrt_ratio_m1(u: int, v: int):
    u %= p
    v %= p
    r = (u * pow(v, 3, p)) * pow(u * pow(v, 7, p), (p - 5) // 8, p) % p
    check = (v * r * r) % p
    correct_sign_sqrt = check == u
    flipped_sign_sqrt = check == (-u) % p
    flipped_sign_sqrt_i = check == (-u * SQRT_M1) % p
    if flipped_sign_sqrt or flipped_sign_sqrt_i:
        r = (SQRT_M1 * r) % p
    r = ct_abs(r)
    was_square = correct_sign_sqrt or flipped_sign_sqrt
    return was_square, r


def ed_add(P, Q):
    x1, y1, z1, t1 = P
    x2, y2, z2, t2 = Q
    A = ((y1 - x1) * (y2 - x2)) % p
    B = ((y1 + x1) * (y2 + x2)) % p
    C = (2 * D * t1 * t2) % p
    Dm = (2 * z1 * z2) % p
    E = (B - A) % p
    F = (Dm - C) % p
    G = (Dm + C) % p
    H = (B + A) % p
    return ((E * F) % p, (G * H) % p, (F * G) % p, (E * H) % p)


def equals(P, Q) -> bool:
    x1, y1, _, _ = P
    x2, y2, _, _ = Q
    return ((x1 * y2) % p == (y1 * x2) % p) or ((y1 * y2) % p == (x1 * x2) % p)


def encode(P) -> bytes:
    x0, y0, z0, t0 = [c % p for c in P]
    u1 = ((z0 + y0) * (z0 - y0)) % p
    u2 = (x0 * y0) % p
    _, invsqrt = sqrt_ratio_m1(1, (u1 * u2 * u2) % p)
    den1 = (invsqrt * u1) % p
    den2 = (invsqrt * u2) % p
    z_inv = (den1 * den2 * t0) % p
    ix0 = (x0 * SQRT_M1) % p
    iy0 = (y0 * SQRT_M1) % p
    enchanted = (den1 * INVSQRT_A_MINUS_D) % p
    rotate = is_negative((t0 * z_inv) % p)
    x = iy0 if rotate else x0
    y = ix0 if rotate else y0
    den_inv = enchanted if rotate else den2
    if is_negative((x * z_inv) % p):
        y = (-y) % p
    s = ct_abs((den_inv * (z0 - y)) % p)
    return s.to_bytes(32, "little")


def decode_steps_3_4(s: int):
    s %= p
    ss = (s * s) % p
    u1 = (1 - ss) % p
    u2 = (1 + ss) % p
    u2_sqr = (u2 * u2) % p
    v = (-(D * u1 * u1) - u2_sqr) % p
    was_square, invsqrt = sqrt_ratio_m1(1, (v * u2_sqr) % p)
    den_x = (invsqrt * u2) % p
    den_y = (invsqrt * den_x * v) % p
    x = ct_abs(2 * s * den_x)
    y = (u1 * den_y) % p
    t = (x * y) % p
    if (not was_square) or is_negative(t) or y == 0:
        return None
    return (x, y, 1, t)


def decode_spec(b: bytes):
    if len(b) != 32:
        return None
    s = int.from_bytes(b, "little")
    if s >= p or is_negative(s):
        return None
    return decode_steps_3_4(s)


def decode_mutant_mask_msb(b: bytes):
    """Mutant M1: RFC 7748 MSB-masking (clears bit 255), then exact RFC 9496 checks."""
    if len(b) != 32:
        return None
    s = int.from_bytes(b, "little") & ((1 << 255) - 1)
    if s >= p or is_negative(s):
        return None
    return decode_steps_3_4(s)


def decode_mutant_raw_lsb_skip_ge_p(b: bytes):
    """Mutant M2: Skips s >= p; tests raw LSB (b[0] & 1) before reducing s mod p."""
    if len(b) != 32:
        return None
    s_raw = int.from_bytes(b, "little")
    if (s_raw & 1) == 1:
        return None
    return decode_steps_3_4(s_raw % p)


def decode_mutant_rfc7748_load_raw_lsb(b: bytes):
    """Mutant M3: Verbatim RFC 7748 field decode (mask bit 255 + mod p, no s>=p) + raw LSB."""
    if len(b) != 32:
        return None
    s_raw = int.from_bytes(b, "little") & ((1 << 255) - 1)
    if (s_raw & 1) == 1:
        return None
    return decode_steps_3_4(s_raw % p)


def map_element(b32: bytes):
    assert len(b32) == 32
    t = (int.from_bytes(b32, "little") & ((1 << 255) - 1)) % p
    r = (SQRT_M1 * t * t) % p
    u = ((r + 1) * ONE_MINUS_D_SQ) % p
    v = ((-1 - r * D) * (r + D)) % p
    was_square, s = sqrt_ratio_m1(u, v)
    s_prime = (-ct_abs((s * t) % p)) % p
    s = s if was_square else s_prime
    c = (-1) % p if was_square else r
    N = (c * (r - 1) * D_MINUS_ONE_SQ - v) % p
    w0 = (2 * s * v) % p
    w1 = (N * SQRT_AD_MINUS_ONE) % p
    w2 = (1 - s * s) % p
    w3 = (1 + s * s) % p
    return ((w0 * w3) % p, (w2 * w1) % p, (w1 * w3) % p, (w0 * w2) % p)


def parse_appendix_a(md_text: str):
    blocks = re.findall(r"```\n(.*?)\n```", md_text, re.S)

    # A.1 Multiples of generator B[0..15]
    b_blk = [b for b in blocks if "e2f2ae0a" in b and "B[ 0]" in b][0]
    B = []
    for line in b_blk.splitlines():
        m = re.match(r"B\[\s*(\d+)\]:\s*(.*)", line)
        if m:
            B.append(bytes.fromhex(m.group(2).replace(" ", "")))
    assert len(B) == 16

    # A.2 Invalid encodings (29 vectors)
    inv_blk = [b for b in blocks if "# s = -1, which causes y = 0." in b][0]
    invalids = [
        bytes.fromhex(line.replace(" ", ""))
        for line in inv_blk.splitlines()
        if line.strip() and not line.strip().startswith("#")
    ]
    assert len(invalids) == 29

    # A.3 Uniform byte strings (7 + 4 = 11 vectors)
    u_blk = [b for b in blocks if "5d1be09e3d0c" in b][0]
    uniforms = []
    lines = u_blk.splitlines()
    i = 0
    while i < len(lines):
        if lines[i].startswith("I:"):
            inp = bytes.fromhex(lines[i][2:].strip() + lines[i + 1].strip())
            out = bytes.fromhex(lines[i + 2][2:].strip().replace(" ", ""))
            uniforms.append((inp, out))
            i += 3
        else:
            i += 1
    eq_blk = [b for b in blocks if "30428279" in b][0]
    eq_lines = [l for l in eq_blk.splitlines() if l.strip()]
    eq_out = bytes.fromhex([l for l in eq_lines if l.startswith("O:")][0][2:].replace(" ", ""))
    for j, l in enumerate(eq_lines):
        if l.startswith("I:"):
            uniforms.append((bytes.fromhex(l[2:].strip() + eq_lines[j + 1].strip()), eq_out))
    assert len(uniforms) == 11

    # A.4 SQRT_RATIO_M1 (6 vectors)
    sr_blk = [b for b in blocks if "3c5ff1b5d8e4113b" in b][0]
    sr_lines = [l.strip() for l in sr_blk.splitlines() if l.strip()]
    sr_vecs = []
    for j in range(0, len(sr_lines), 4):
        u = int.from_bytes(bytes.fromhex(sr_lines[j].split(":")[1].strip()), "little")
        v = int.from_bytes(bytes.fromhex(sr_lines[j + 1].split(":")[1].strip()), "little")
        ws = sr_lines[j + 2].split(":")[1].strip() == "TRUE"
        r = int.from_bytes(bytes.fromhex(sr_lines[j + 3].split(":")[1].strip()), "little")
        sr_vecs.append((u, v, ws, r))
    assert len(sr_vecs) == 6

    return B, invalids, uniforms, sr_vecs


def main():
    md = open(MD_PATH, "r", encoding="utf-8").read()
    B, invalids, uniforms, sr_vecs = parse_appendix_a(md)
    total_vecs = len(B) + len(invalids) + len(uniforms) + len(sr_vecs)
    print(f"Loaded Appendix A vectors: {len(B)} B[i] + {len(invalids)} invalid + {len(uniforms)} uniform + {len(sr_vecs)} SQRT_RATIO_M1 = {total_vecs}")

    # 1. Inspect the 4 # Non-canonical field encodings (L903-906) and bit 255 across all 29 invalids
    msb_set = [idx for idx, b in enumerate(invalids) if (b[31] & 0x80) != 0]
    print(f"Appendix A.2 invalid vectors with bit 255 set: {len(msb_set)}/{len(invalids)} (indices: {msb_set})")
    assert msb_set == [0], "Expected only vector 0 (L903) to have bit 255 set"

    v0 = invalids[0]
    v0_int = int.from_bytes(v0, "little")
    v0_masked = v0_int & ((1 << 255) - 1)
    ss = (v0_masked * v0_masked) % p
    u1, u2 = (1 - ss) % p, (1 + ss) % p
    u2_sqr = (u2 * u2) % p
    v_term = (-(D * u1 * u1) - u2_sqr) % p
    ws_v0_masked, _ = sqrt_ratio_m1(1, (v_term * u2_sqr) % p)
    print(
        f"Vector 0 (L903) = {v0.hex()}:\n"
        f"  raw int     = 2^256 - {2**256 - v0_int} (bit255=1, b[0]&1={v0[0]&1})\n"
        f"  masked int  = 2^255 - {2**255 - v0_masked} = p - {p - v0_masked} (< p, even)\n"
        f"  was_square after masking bit 255 = {ws_v0_masked}  <-- rejected by Step 4 anyway!"
    )
    assert v0_masked < p and (v0_masked % 2 == 0) and (ws_v0_masked is False)

    for idx in (1, 2, 3):
        vi = invalids[idx]
        vi_int = int.from_bytes(vi, "little")
        print(
            f"Vector {idx} (L{903+idx}) = {vi.hex()}: "
            f"val = p + {vi_int - p}, bit255={(vi[31]>>7)&1}, raw_LSB={vi[0]&1}"
        )
        assert (vi[31] >> 7) == 0 and (vi[0] & 1) == 1

    # 2. Verify spec + all 3 broken decoder mutants against ALL 62 Appendix A vectors
    decoders = [
        ("spec (reference)", decode_spec),
        ("M1: mask bit 255 (RFC 7748 MSB mask)", decode_mutant_mask_msb),
        ("M2: skip s>=p + raw LSB sign check", decode_mutant_raw_lsb_skip_ge_p),
        ("M3: RFC 7748 decodeUCoordinate + raw LSB", decode_mutant_rfc7748_load_raw_lsb),
    ]
    print("\n=== Full Appendix A Conformance Matrix (62 vectors) ===")
    for name, dec in decoders:
        # A.1: decode B[1], generate B[0..15] by addition, verify encode & decode round-trip
        G = dec(B[1])
        assert G is not None
        cur = (0, 1, 1, 0)
        a1_ok = 0
        for b_exp in B:
            enc = encode(cur)
            d_pt = dec(b_exp)
            if enc == b_exp and d_pt is not None and equals(d_pt, cur):
                a1_ok += 1
            cur = ed_add(cur, G)
        # A.2: all 29 invalid encodings rejected
        a2_ok = sum(1 for inv in invalids if dec(inv) is None)
        # A.3: all 11 uniform-byte derivation vectors match + decode cleanly
        a3_ok = 0
        for inp, out in uniforms:
            P = ed_add(map_element(inp[:32]), map_element(inp[32:]))
            if encode(P) == out and dec(out) is not None and equals(dec(out), P):
                a3_ok += 1
        # A.4: all 6 SQRT_RATIO_M1 vectors match
        a4_ok = sum(1 for u, v, ws, r in sr_vecs if sqrt_ratio_m1(u, v) == (ws, r))
        passed = a1_ok + a2_ok + a3_ok + a4_ok
        print(f"  {name:42s}: A.1={a1_ok}/16  A.2={a2_ok}/29  A.3={a3_ok}/11  A.4={a4_ok}/6  TOTAL={passed}/{total_vecs}")
        assert passed == total_vecs

    # 3. Demonstrate universal non-malleability collapse across all B[0..15] (and algebraically all l elements)
    print("\n=== Non-Malleability Collapse Witnesses (rejected by spec, accepted as equal by mutants) ===")
    for idx in (0, 1, 2):
        b = B[idx]
        P_ref = decode_spec(b)

        # MSB-flipped witness for M1 & M3
        b_msb = bytearray(b)
        b_msb[31] |= 0x80
        b_msb = bytes(b_msb)
        assert decode_spec(b_msb) is None
        P_m1 = decode_mutant_mask_msb(b_msb)
        P_m3 = decode_mutant_rfc7748_load_raw_lsb(b_msb)
        assert P_m1 is not None and equals(P_m1, P_ref)
        assert P_m3 is not None and equals(P_m3, P_ref)

        # 2*p - s (and 2*p for s=0) witness for M2
        s_val = int.from_bytes(b, "little")
        s_alt = (2 * p) if s_val == 0 else (2 * p - s_val)
        b_alt = s_alt.to_bytes(32, "little")
        assert decode_spec(b_alt) is None
        P_m2 = decode_mutant_raw_lsb_skip_ge_p(b_alt)
        assert P_m2 is not None and equals(P_m2, P_ref)

        print(f"  B[{idx}] canonical : {b.hex()}")
        print(f"  B[{idx}] | 2^255   : {b_msb.hex()}  -> spec=REJECT, M1=ACCEPT(==B[{idx}]), M3=ACCEPT(==B[{idx}])")
        print(f"  B[{idx}] 2p-s      : {b_alt.hex()}  -> spec=REJECT, M2=ACCEPT(==B[{idx}])")

    # Verify all 16 B[0..15] have colliding non-canonical encodings under M1, M2, M3
    for b in B:
        P_ref = decode_spec(b)
        b_msb = bytes([*b[:31], b[31] | 0x80])
        assert decode_spec(b_msb) is None
        assert equals(decode_mutant_mask_msb(b_msb), P_ref)
        assert equals(decode_mutant_rfc7748_load_raw_lsb(b_msb), P_ref)
        s_val = int.from_bytes(b, "little")
        b_alt = ((2 * p) if s_val == 0 else (2 * p - s_val)).to_bytes(32, "little")
        assert decode_spec(b_alt) is None
        assert equals(decode_mutant_raw_lsb_skip_ge_p(b_alt), P_ref)

    # Also show 2 non-canonical < 2^255 encodings accepted by M3 (RFC 7748 decodeUCoordinate + raw LSB)
    for r in (3, 9):
        b_pr = (p + r).to_bytes(32, "little")
        b_canon = (p - r).to_bytes(32, "little")
        assert decode_spec(b_pr) is None
        P_canon = decode_spec(b_canon)
        P_pr = decode_mutant_rfc7748_load_raw_lsb(b_pr)
        assert P_canon is not None and P_pr is not None and equals(P_pr, P_canon)
    print("  M3 also accepts p+3 and p+9 (< 2^255) as aliases for canonical p-3 and p-9.")
    print("\nF0 WITNESS VERIFIED SUCCESSFULLY.")


if __name__ == "__main__":
    main()
