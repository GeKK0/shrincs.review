#!/usr/bin/env python3
"""Standalone stdlib NIST P-521 + libp521/v4 byte-arena verification of
cross-iteration recipient aliasing in secp521r1_silentpayments_sender_create_outputs
(rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258,
p521/src/modules/silentpayments/main_impl.h:157-292).

Demonstrates:
- Witness A (same scan_pubkey): generated_outputs[0] overlaps recipients[1]->scan_pubkey.data[0]
  by 1 byte (valid ABI alignment), mutating recipients[1]->scan_pubkey from P1 to valid curve
  point P2 = (x1 + 2^520, y_even), deriving an alien ECDH shared_secret(P2) and resetting k = 0,
  returning 1 with 0 ARG_CHECK errors under the default aborting illegal_callback.
- Witness B (distinct scan_pubkeys): recipients[0] and recipients[1] have distinct scan keys
  (P0 < P1), proving the defect is independent of same-group k-tracking or L285 re-read.
- Control 1 (L285-fix survival): moving current_scan_pubkey update before L278 still reproduces
  both Witness A and Witness B identically.
- Control 2 (disjoint buffers & pre-loop snapshot fix): both witnesses derive the exact
  expected shared_secret(P1) outputs.
"""

import hashlib
import struct

# NIST P-521 curve parameters (p521/src/curves/secp521r1.h)
P = (1 << 521) - 1
A = P - 3
B = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
N = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
GX = 0x00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66
GY = 0x011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650
G = (GX, GY)


def on_curve(pt):
    if pt is None:
        return False
    x, y = pt
    if not (0 <= x < P and 0 < y < P):
        return False
    return (y * y - (x * x * x + A * x + B)) % P == 0


def pt_add(p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    x1, y1 = p1
    x2, y2 = p2
    if x1 == x2:
        if (y1 + y2) % P == 0:
            return None
        lam = ((3 * x1 * x1 + A) * pow(2 * y1, -1, P)) % P
    else:
        lam = ((y2 - y1) * pow(x2 - x1, -1, P)) % P
    x3 = (lam * lam - x1 - x2) % P
    y3 = (lam * (x1 - x3) - y1) % P
    return (x3, y3)


def pt_mul(k, pt):
    k %= N
    res = None
    addend = pt
    while k:
        if k & 1:
            res = pt_add(res, addend)
        addend = pt_add(addend, addend)
        k >>= 1
    return res


def pubkey_save(pt):
    """p521_ge_to_bytes (group_impl.h:865-873): BE66(x) || BE66(y)."""
    x, y = pt
    return x.to_bytes(66, "big") + y.to_bytes(66, "big")


def pubkey_load(buf132):
    """secp521r1_pubkey_load (p521_impl.h:262-272)."""
    x = int.from_bytes(buf132[0:66], "big")
    y = int.from_bytes(buf132[66:132], "big")
    if x >= P or y >= P or y == 0:
        return None
    pt = (x, y)
    return pt if on_curve(pt) else None


def pack66(pt):
    x, y = pt
    b = bytearray(x.to_bytes(66, "big"))
    if y & 1:
        b[0] |= 0x80
    return bytes(b)


def shake256_v4(tag: bytes, frames: list[bytes], out_len: int = 66) -> bytes:
    """Framed SHAKE256 matching p521/src/shake256_impl.h:122-147."""
    h = hashlib.shake_256()
    for part in (b"libp521/v4", b"SHAKE256", tag):
        h.update(struct.pack(">Q", len(part)))
        h.update(part)
    h.update(struct.pack(">Q", out_len))
    for f in frames:
        h.update(struct.pack(">Q", len(f)))
        h.update(f)
    return h.digest(out_len)


def sp_input_hash(outpoint36: bytes, pubkey_sum) -> int:
    h = bytearray(shake256_v4(b"sp/inputs", [outpoint36, pack66(pubkey_sum)], 66))
    h[0] &= 0x01
    v = int.from_bytes(h, "big")
    assert 0 < v < N
    return v


def sp_tweak(shared_secret66: bytes, k: int) -> int:
    h = bytearray(shake256_v4(b"sp/sharedsecret", [shared_secret66, struct.pack(">I", k)], 66))
    h[0] &= 0x01
    v = int.from_bytes(h, "big")
    assert 0 < v < N
    return v


def run_sender_create_outputs(
    arena: bytearray,
    out_offs: list[int],
    rec_offs: list[int],
    outpoint36: bytes,
    sender_sk: int,
    fix_l285_only: bool = False,
    snapshot_recipients: bool = False,
):
    """Exact byte-level model of secp521r1_silentpayments_sender_create_outputs
    (main_impl.h:157-292) on an LP64 byte arena:
      secp521r1_silentpayments_recipient:
        scan_pubkey  [0..131]   (1-byte aligned)
        spend_pubkey [132..263] (1-byte aligned)
        index        [264..271] (8-byte aligned size_t)
    """
    n_rec = len(rec_offs)
    arg_checks = 0

    # L181-184: zero generated_outputs[i]
    for off in out_offs:
        arena[off:off + 132] = b"\x00" * 132

    # L199-208: validate recipients[i]
    for i, roff in enumerate(rec_offs):
        idx = struct.unpack_from("<Q", arena, roff + 264)[0]
        if idx != i:
            arg_checks += 1
            return (0, arg_checks, "ARG_CHECK(recipients[i]->index == i)", None)
        if pubkey_load(arena[roff:roff + 132]) is None:
            arg_checks += 1
            return (0, arg_checks, "scan_pubkey load failed at L202", None)
        if pubkey_load(arena[roff + 132:roff + 264]) is None:
            arg_checks += 1
            return (0, arg_checks, "spend_pubkey load failed at L205", None)

    # L210-253: seckey sum and input_hash
    prevouts_sum = pt_mul(sender_sk, G)
    ih = sp_input_hash(outpoint36, prevouts_sum)
    seckey_sum = (sender_sk * ih) % N

    # L255: sort recipients pointer array by (pack66(scan_pubkey), index)
    sorted_roffs = list(rec_offs)

    def sort_key(roff):
        pt = pubkey_load(arena[roff:roff + 132])
        idx = struct.unpack_from("<Q", arena, roff + 264)[0]
        return (pack66(pt), idx)

    sorted_roffs.sort(key=sort_key)

    # Optional pre-loop snapshot control
    snapshots = None
    if snapshot_recipients:
        snapshots = [
            (
                bytes(arena[roff:roff + 132]),
                bytes(arena[roff + 132:roff + 264]),
                struct.unpack_from("<Q", arena, roff + 264)[0],
            )
            for roff in sorted_roffs
        ]

    # L256-287: output generation loop
    current_scan_bytes = (
        snapshots[0][0]
        if snapshot_recipients
        else bytes(arena[sorted_roffs[0]:sorted_roffs[0] + 132])
    )
    k = 0
    shared_secret = None
    for i, roff in enumerate(sorted_roffs):
        if snapshot_recipients:
            scan_bytes, spend_bytes, rec_idx = snapshots[i]
        else:
            scan_bytes = bytes(arena[roff:roff + 132])
            spend_bytes = None
            rec_idx = None

        # L259: secp521r1_ec_pubkey_cmp (p521_impl.h:329-345) calls pubkey_load via serialize;
        # on invalid pubkey it triggers ARG_CHECK and zero-fills the 66-byte comparison buffer.
        if i == 0:
            need_new_secret = True
        else:
            cur_pt = pubkey_load(current_scan_bytes)
            if cur_pt is None:
                arg_checks += 1
                ser_cur = b"\x00" * 66
            else:
                ser_cur = pack66(cur_pt)
            cur_scan_pt = pubkey_load(scan_bytes)
            if cur_scan_pt is None:
                arg_checks += 1
                ser_scan = b"\x00" * 66
            else:
                ser_scan = pack66(cur_scan_pt)
            need_new_secret = (ser_cur != ser_scan)

        if need_new_secret:
            pk = pubkey_load(scan_bytes)
            if pk is None:
                arg_checks += 1
                return (0, arg_checks, "secp521r1_pubkey_load failed at L259/L261", None)
            shared_secret = pack66(pt_mul(seckey_sum, pk))
            k = 0
            if fix_l285_only or snapshot_recipients:
                current_scan_bytes = scan_bytes

        # L278: p521_sp_create_output_pubkey
        if not snapshot_recipients:
            rec_idx = struct.unpack_from("<Q", arena, roff + 264)[0]
            spend_bytes = bytes(arena[roff + 132:roff + 264])
        spend_pt = pubkey_load(spend_bytes)
        if spend_pt is None:
            arg_checks += 1
            return (0, arg_checks, "spend_pubkey reload failed at L278/L120", None)
        t_k = sp_tweak(shared_secret, k)
        out_pt = pt_add(spend_pt, pt_mul(t_k, G))
        arena[out_offs[rec_idx]:out_offs[rec_idx] + 132] = pubkey_save(out_pt)
        if not (fix_l285_only or snapshot_recipients):
            # L285: current_scan_pubkey = recipients[i]->scan_pubkey;
            current_scan_bytes = bytes(arena[roff:roff + 132])
        k += 1

    # L288: p521_sp_recipient_restore_order (indices untouched in this layout)
    for i in range(n_rec):
        while True:
            target = struct.unpack_from("<Q", arena, sorted_roffs[i] + 264)[0]
            if target == i:
                break
            assert target < n_rec
            sorted_roffs[target], sorted_roffs[i] = sorted_roffs[i], sorted_roffs[target]

    outs = [bytes(arena[o:o + 132]) for o in out_offs]
    return (1, arg_checks, "ok", outs)


def build_arena(scan0, spend0, scan1, spend1, overlap: bool):
    """Build byte arena with valid ABI alignment:
      recipients[0]        at arena + 512 (8-byte aligned, disjoint)
      generated_outputs[1] at arena + 800 (1-byte aligned, disjoint)
      Overlap:
        generated_outputs[0] at arena + 5   (bytes 5..136, 1-byte aligned)
        recipients[1]        at arena + 136 (bytes 136..407, 8-byte aligned)
        Single overlap byte: arena[136] == generated_outputs[0]->data[131]
                                        == recipients[1]->scan_pubkey.data[0].
      Disjoint control:
        generated_outputs[0] at arena + 0   (bytes 0..131)
        recipients[1]        at arena + 144 (bytes 144..415)
    """
    arena = bytearray(1200)
    rec0_off = 512
    out1_off = 800
    if overlap:
        out0_off = 5
        rec1_off = 136
        assert out0_off + 131 == rec1_off
        assert rec1_off % 8 == 0
    else:
        out0_off = 0
        rec1_off = 144
    arena[rec0_off:rec0_off + 132] = pubkey_save(scan0)
    arena[rec0_off + 132:rec0_off + 264] = pubkey_save(spend0)
    struct.pack_into("<Q", arena, rec0_off + 264, 0)
    arena[rec1_off:rec1_off + 132] = pubkey_save(scan1)
    arena[rec1_off + 132:rec1_off + 264] = pubkey_save(spend1)
    struct.pack_into("<Q", arena, rec1_off + 264, 1)
    return arena, [out0_off, out1_off], [rec0_off, rec1_off]


def find_spend_with_y65_01(seckey_sum: int, scan_pt) -> tuple[int, tuple[int, int]]:
    ss = pack66(pt_mul(seckey_sum, scan_pt))
    t0 = sp_tweak(ss, 0)
    t0_g = pt_mul(t0, G)
    for m in range(1, 5000):
        out0 = pt_add(pt_mul(m, G), t0_g)
        if pubkey_save(out0)[131] == 0x01:
            return m, pt_mul(m, G)
    raise RuntimeError("no spend scalar found")


def find_spend_with_y65_ge02(seckey_sum: int, scan_pt) -> tuple[int, tuple[int, int], int]:
    ss = pack66(pt_mul(seckey_sum, scan_pt))
    t0 = sp_tweak(ss, 0)
    t0_g = pt_mul(t0, G)
    for m in range(1, 5000):
        out0 = pt_add(pt_mul(m, G), t0_g)
        b131 = pubkey_save(out0)[131]
        if b131 >= 0x02:
            return m, pt_mul(m, G), b131
    raise RuntimeError("no spend scalar with y65 >= 0x02 found")


def main() -> None:
    # Exact NIST P-521 same-y point pair:
    #   P1 = (x1, y_even)          -> byte 0 == 0x00
    #   P2 = (x1 + 2^520, y_even)  -> byte 0 == 0x01, bytes 1..131 identical
    x1 = 0x00016C4AE80D94AB62D27C7BF5A23509C965B4F35AD2B65B05A34DE71E512019D3F82823DA1F5155DBC1720560E17D004127AA8FBA61D6C7D1BEE7BA5674B317829F
    x2 = x1 + (1 << 520)
    y_even = 0x0199F6E0A8EC30B2EC208B5CE6974E284865C708B59221711FF48F3167441F1F0B96422D4920822FE25F9F20F55BC8574E08EA2CE5A8BCE4015036B285FE16031B4C
    P1 = (x1, y_even)
    P2 = (x2, y_even)
    assert on_curve(P1) and on_curve(P2)
    assert pubkey_save(P1)[0] == 0x00 and pubkey_save(P2)[0] == 0x01
    assert pubkey_save(P1)[1:] == pubkey_save(P2)[1:]

    outpoint36 = b"\x11" * 36
    sender_sk = 1
    prevouts_sum = pt_mul(sender_sk, G)
    ih = sp_input_hash(outpoint36, prevouts_sum)
    seckey_sum = (sender_sk * ih) % N

    spend1 = pt_mul(2, G)
    ss_p1 = pack66(pt_mul(seckey_sum, P1))
    ss_p2 = pack66(pt_mul(seckey_sum, P2))
    assert ss_p1 != ss_p2
    expected_alien_out1 = pubkey_save(pt_add(spend1, pt_mul(sp_tweak(ss_p2, 0), G)))
    expected_p1_k1_out1 = pubkey_save(pt_add(spend1, pt_mul(sp_tweak(ss_p1, 1), G)))
    expected_p1_k0_out1 = pubkey_save(pt_add(spend1, pt_mul(sp_tweak(ss_p1, 0), G)))

    # ---- Witness A: Same scan_pubkey (r0.scan = P1, r1.scan = P1) ----
    # Precondition: generated_outputs[0]->data[131] == y_out0[65] == 0x01
    m_a, spend0_a = find_spend_with_y65_01(seckey_sum, P1)
    a_disj, oo_d, ro_d = build_arena(P1, spend0_a, P1, spend1, overlap=False)
    r_d, ac_d, _, outs_d = run_sender_create_outputs(a_disj, oo_d, ro_d, outpoint36, sender_sk)

    a_ov, oo_o, ro_o = build_arena(P1, spend0_a, P1, spend1, overlap=True)
    r_o, ac_o, _, outs_o = run_sender_create_outputs(a_ov, oo_o, ro_o, outpoint36, sender_sk)

    a_l285, oo_l, ro_l = build_arena(P1, spend0_a, P1, spend1, overlap=True)
    r_l, ac_l, _, outs_l = run_sender_create_outputs(
        a_l285, oo_l, ro_l, outpoint36, sender_sk, fix_l285_only=True
    )

    a_snap, oo_s, ro_s = build_arena(P1, spend0_a, P1, spend1, overlap=True)
    r_s, ac_s, _, outs_s = run_sender_create_outputs(
        a_snap, oo_s, ro_s, outpoint36, sender_sk, snapshot_recipients=True
    )

    assert outs_d[0][131] == 0x01 and outs_o[0][131] == 0x01
    assert r_d == 1 and ac_d == 0 and outs_d[1] == expected_p1_k1_out1
    assert r_o == 1 and ac_o == 0 and outs_o[0] == outs_d[0] and outs_o[1] == expected_alien_out1
    assert r_l == 1 and ac_l == 0 and outs_l[1] == expected_alien_out1
    assert r_s == 1 and ac_s == 0 and outs_s[1] == expected_p1_k1_out1

    print("=== Witness A: Same scan_pubkey (r0.scan = P1, r1.scan = P1) ===")
    print(f"  Precondition     : spend0 = {m_a}*G -> generated_outputs[0]->data[131] == y_out0[65] == 0x{outs_o[0][131]:02x}; spend1 = 2*G")
    print(f"  Disjoint control : ret={r_d}, arg_checks={ac_d}, out1_x_prefix={outs_d[1][:12].hex()} (P1, k=1)")
    print(f"  Overlap (unmod)  : ret={r_o}, arg_checks={ac_o}, out1_x_prefix={outs_o[1][:12].hex()} (alien P2, k=0)")
    print(f"  Overlap (L285fix): ret={r_l}, arg_checks={ac_l}, out1_x_prefix={outs_l[1][:12].hex()} (STILL alien P2, k=0)")
    print(f"  Overlap (snapfix): ret={r_s}, arg_checks={ac_s}, out1_x_prefix={outs_s[1][:12].hex()} (restored P1, k=1)")

    # ---- Witness B: Distinct scan_pubkeys (packed66(P0) < packed66(P1), main_impl.h:28-36) ----
    # Precondition 1: packed66(P0) < packed66(P1) so p521_sp_recipient_sort_cmp orders r0 before r1.
    # Precondition 2: generated_outputs[0]->data[131] == y_out0[65] == 0x01.
    p0_c = None
    P0 = None
    p1_pack = pack66(P1)
    for c in range(1, 5000):
        cand = pt_mul(c, G)
        if pack66(cand) < p1_pack:
            p0_c = c
            P0 = cand
            break
    assert P0 is not None and pack66(P0) < p1_pack
    m_b, spend0_b = find_spend_with_y65_01(seckey_sum, P0)

    b_disj, boo_d, bro_d = build_arena(P0, spend0_b, P1, spend1, overlap=False)
    rb_d, acb_d, _, outsb_d = run_sender_create_outputs(b_disj, boo_d, bro_d, outpoint36, sender_sk)

    b_ov, boo_o, bro_o = build_arena(P0, spend0_b, P1, spend1, overlap=True)
    rb_o, acb_o, _, outsb_o = run_sender_create_outputs(b_ov, boo_o, bro_o, outpoint36, sender_sk)

    b_l285, boo_l, bro_l = build_arena(P0, spend0_b, P1, spend1, overlap=True)
    rb_l, acb_l, _, outsb_l = run_sender_create_outputs(
        b_l285, boo_l, bro_l, outpoint36, sender_sk, fix_l285_only=True
    )

    b_snap, boo_s, bro_s = build_arena(P0, spend0_b, P1, spend1, overlap=True)
    rb_s, acb_s, _, outsb_s = run_sender_create_outputs(
        b_snap, boo_s, bro_s, outpoint36, sender_sk, snapshot_recipients=True
    )

    assert outsb_d[0][131] == 0x01 and outsb_o[0][131] == 0x01
    assert rb_d == 1 and acb_d == 0 and outsb_d[1] == expected_p1_k0_out1
    assert rb_o == 1 and acb_o == 0 and outsb_o[0] == outsb_d[0] and outsb_o[1] == expected_alien_out1
    assert rb_l == 1 and acb_l == 0 and outsb_l[1] == expected_alien_out1
    assert rb_s == 1 and acb_s == 0 and outsb_s[1] == expected_p1_k0_out1

    print("\n=== Witness B: Distinct scan_pubkeys (packed66(P0) < packed66(P1), main_impl.h:28-36) ===")
    print(f"  Ordering         : P0 = {p0_c}*G, packed66(P0) prefix {pack66(P0)[:8].hex()} < packed66(P1) {p1_pack[:8].hex()}")
    print(f"  Precondition     : spend0 = {m_b}*G -> generated_outputs[0]->data[131] == y_out0[65] == 0x{outsb_o[0][131]:02x}; spend1 = 2*G")
    print(f"  Disjoint control : ret={rb_d}, arg_checks={acb_d}, out1_x_prefix={outsb_d[1][:12].hex()} (P1, k=0)")
    print(f"  Overlap (unmod)  : ret={rb_o}, arg_checks={acb_o}, out1_x_prefix={outsb_o[1][:12].hex()} (alien P2, k=0)")
    print(f"  Overlap (L285fix): ret={rb_l}, arg_checks={acb_l}, out1_x_prefix={outsb_l[1][:12].hex()} (STILL alien P2, k=0)")
    print(f"  Overlap (snapfix): ret={rb_s}, arg_checks={acb_s}, out1_x_prefix={outsb_s[1][:12].hex()} (restored P1, k=0)")

    # ---- Precondition necessity control: y_out0[65] >= 0x02 fails closed at L259/L261 ----
    m_fail, spend0_fail, b131_fail = find_spend_with_y65_ge02(seckey_sum, P1)
    c_ov, coo_o, cro_o = build_arena(P1, spend0_fail, P1, spend1, overlap=True)
    rc_o, acc_o, msgc_o, _ = run_sender_create_outputs(c_ov, coo_o, cro_o, outpoint36, sender_sk)
    assert rc_o == 0 and acc_o >= 1 and "L259/L261" in msgc_o
    print("\n=== Precondition Control: y_out0[65] != 0x01 (non-triggering) ===")
    print(f"  spend0 = {m_fail}*G -> y_out0[65] == 0x{b131_fail:02x} (>= 0x02): ret={rc_o}, arg_checks={acc_o}, msg='{msgc_o}'")
    print("\nALL ASSERTIONS PASSED.")


if __name__ == "__main__":
    main()
