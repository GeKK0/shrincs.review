#!/usr/bin/env python3
"""Standalone GF(2^128) QuickSilver constraint-order verification for
anthropics/crypto-notes note 000011-bitcoin-upgrade (Appendix K NAEST variant,
commit a9d52cd52f439085d5bcb306a8c318cd258878e9).

Pure Python 3 stdlib (no external dependencies, no pinned code compiled or executed).

Verifies QuickSilver Horner accumulation (scripts/faest/relations.h:56-62, 286-300)
and VOLE-in-the-Head Lagrange interpolation, masked polynomial publication a[1..6],
verifier reconstruction of a[0], and SHAKE128 H2+3 challenge hash (voleith.h:17,
52-59, 293-303, 358-371, 421-430; primitives.h:19-36, 228-249) in GF(2^128) mod
x^128 + x^7 + x^2 + x + 1:
  1. Isolated 4-constraint check at relations.h:290 (interleaved k0, J0, k1, J1
     vs grouped k0, k1, J0, J1) matching the closed-form GF(2^128) shift Delta_a6.
  2. Clean control: signer and verifier use identical constraint order A across
     full variant-aes (+160 pre-raise, +240 post-raise = 400 suffix constraints)
     -> a_verif[0] == a_sign[0], H2+3 matches -> verify=1 (ACCEPT).
  3. Positive witness 1 (variant-aes, +400 suffix constraints): verifier swaps
     only the two middle bit-clearing constraints at relations.h:290 on an
     IDENTICAL valid witness with IDENTICAL witness bytes -> a_verif[0] ^ a_sign[0]
     == Delta_a6 * delta^6 != 0, H2+3 mismatches -> verify=0 (REJECT).
  4. Positive witness 2 (variant-em, +80 pre-raise, +240 post-raise = 320 suffix
     constraints): same L290 swap on identical witness bytes -> exact
     Delta_a6 * delta^6 mismatch -> verify=0 (REJECT).
  5. Positive witness 3 (variant-aes post-raise block reorder): verifier keeps
     L290 and all witness bytes identical, but checks the two J calls (160
     degree-7 constraints) before the k call (80 degree-7 constraints) ->
     a_verif[0] != a_sign[0], H2+3 mismatches -> verify=0 (REJECT).
"""

import hashlib

# GF(2^128) modulo x^128 + x^7 + x^2 + x + 1 (scripts/faest/primitives.h:19, 31)
POLY = (1 << 128) | 0x87
DEGREE = 7
# Hash domain H2 = 8 -> H2 + 3 = 11 (scripts/faest/voleith.h:17)
DOMAIN_H2_PLUS_3 = 8 + 3


def gf_mul(a: int, b: int) -> int:
    out = 0
    for i in range(128):
        if (b >> i) & 1:
            out ^= a
        a <<= 1
        if a >> 128:
            a ^= POLY
    return out


def gf_pow(a: int, e: int) -> int:
    r = 1
    while e:
        if e & 1:
            r = gf_mul(r, a)
        a = gf_mul(a, a)
        e >>= 1
    return r


def gf_inv(a: int) -> int:
    assert a != 0
    return gf_pow(a, (1 << 128) - 2)


def build_lagrange() -> list[list[int]]:
    """Replicate scripts/faest/voleith.h:52-59 Lagrange basis over delta in {0..6}."""
    lag = [[0] * DEGREE for _ in range(DEGREE)]
    for i in range(DEGREE):
        p = [0] * DEGREE
        p[0] = 1
        for j in range(DEGREE):
            if j != i:
                d = gf_inv(i ^ j)
                for k in range(DEGREE - 1, -1, -1):
                    p[k] = gf_mul(d, gf_mul(p[k], j) ^ (p[k - 1] if k else 0))
        lag[i] = p
    return lag


LAGRANGE = build_lagrange()


def h2_3_challenge(chall2: bytes, a_coeffs: list[int], ctr: int) -> bytes:
    """Replicate scripts/faest/voleith.h:17, 370, 424 & primitives.h:228-249 SHAKE128 H2+3 hash."""
    h = hashlib.shake_128()
    h.update(chall2)
    for coeff in a_coeffs:
        h.update(coeff.to_bytes(16, "little"))
    h.update(ctr.to_bytes(4, "little"))
    h.update(bytes([DOMAIN_H2_PLUS_3]))  # H2 + 3 = 8 + 3 = 11
    return h.digest(16)


def eval_quicksilver(
    order_vs: list[int],
    delta: int,
    r0: int,
    r1: int,
    c0: int,
    c1: int,
    k_before_raise: int = 0,
    k_after_raise: int = 0,
    swap_post_raise_blocks: bool = False,
) -> int:
    """Evaluate QuickSilver Horner polynomial at delta (relations.h:56-62, 286-300; voleith.h:293-303).

    On a valid witness, k0 = k1 = J0 = J1 = 0, so Q_i(delta) = V_i + 0*delta = V_i.
    Each bit-clearing constraint mul(Q_i(delta), delta) equals V_i * delta (degree 1).
    Subsequent valid degree-2 constraints before raise_degree have delta^2 coeff = 0;
    raise_degree multiplies (h0, h1) by delta^5 (lifting V_i * delta to V_i * delta^6);
    subsequent valid degree-7 constraints after raise_degree (80 for k-call finish_f
    and 160 for the two J calls) have delta^7 coeff = 0 and non-zero lower-degree MAC terms.
    """
    h0 = 0
    h1 = 0
    for v in order_vs:
        x = gf_mul(v, delta)
        h0 = gf_mul(r0, h0) ^ x
        h1 = gf_mul(r1, h1) ^ x

    # Valid degree-2 constraints before raise_degree (check_schedule: 160 aes / 80 em)
    for idx in range(k_before_raise):
        x = gf_mul(0xA5000000000000000000000000000001 ^ idx, delta) ^ (
            0x5A000000000000000000000000000003 ^ idx
        )
        h0 = gf_mul(r0, h0) ^ x
        h1 = gf_mul(r1, h1) ^ x

    # raise_degree (relations.h:59-62): multiplies h0 and h1 by delta^5
    d2 = gf_mul(delta, delta)
    d5 = gf_mul(gf_mul(d2, d2), delta)
    h0 = gf_mul(h0, d5)
    h1 = gf_mul(h1, d5)

    # Valid degree-7 constraints after raise_degree: 80 for finish_f (k call) + 160 for J calls
    if k_after_raise == 240:
        k_call_indices = list(range(0, 80))
        j_calls_indices = list(range(80, 240))
        post_indices = (
            j_calls_indices + k_call_indices
            if swap_post_raise_blocks
            else k_call_indices + j_calls_indices
        )
    else:
        post_indices = list(range(k_after_raise))

    for idx in post_indices:
        x = gf_mul(0xC3000000000000000000000000000007 ^ idx, d5) ^ (
            0x3C000000000000000000000000000009 ^ idx
        )
        h0 = gf_mul(r0, h0) ^ x
        h1 = gf_mul(r1, h1) ^ x

    return gf_mul(h0, c0) ^ gf_mul(h1, c1)


def interpolate_poly(
    order_vs: list[int],
    r0: int,
    r1: int,
    c0: int,
    c1: int,
    k_before: int = 0,
    k_after: int = 0,
    swap_post_raise_blocks: bool = False,
) -> list[int]:
    """Replicate scripts/faest/voleith.h:358-362 Lagrange interpolation."""
    a = [0] * DEGREE
    for i in range(DEGREE):
        f = eval_quicksilver(
            order_vs, i, r0, r1, c0, c1, k_before, k_after, swap_post_raise_blocks
        )
        for j in range(DEGREE):
            a[j] ^= gf_mul(f, LAGRANGE[i][j])
    return a


def sign_and_verify(
    signer_order: list[int],
    verifier_order: list[int],
    k_before: int,
    k_after: int,
    verifier_swap_post_raise: bool = False,
) -> tuple[bool, list[int], int, int, int]:
    """End-to-end VOLE-in-the-Head mask + publish + verifier reconstruction (voleith.h:358-371, 421-430)."""
    r0 = 0x0123456789ABCDEF0123456789ABCDEF
    r1 = 0xFEDCBA9876543210
    c0 = 0xDEADBEEFCAFEBABE0102030405060708
    c1 = 0x13579BDF2468ACE0FEDCBA9876543210

    # Random VOLE mask shares (voleith.h:363, 422): Q_mask[j] = V_mask[j] + mask[j] * delta
    v_mask = [
        0x10000000000000000000000000000001 + j * 0x1111111111111111
        for j in range(DEGREE - 1)
    ]
    mask = [
        0x20000000000000000000000000000002 + j * 0x2222222222222222
        for j in range(DEGREE - 1)
    ]
    chall2 = bytes(range(56))
    ctr = 42

    # Signer interpolates P_raw(delta) and masks into a_sign[0..6] (voleith.h:358-364)
    p_raw_sign = interpolate_poly(signer_order, r0, r1, c0, c1, k_before, k_after)
    a_sign = list(p_raw_sign)
    for j in range(DEGREE - 1):
        a_sign[j] ^= v_mask[j]
        a_sign[j + 1] ^= mask[j]
    # sig + s->a_at publishes a_sign[1..6]; H2+3 hashes a_sign[0..6]
    sig_chall = h2_3_challenge(chall2, a_sign, ctr)

    # Non-zero 128-bit verifier challenge point delta derived from sig_chall
    delta = int.from_bytes(sig_chall, "little")
    assert delta != 0

    # Verifier reconstructs a_verif[0] from published a_sign[1..6] and Q_mask[j] = V_mask[j] ^ mask[j]*delta
    a_verif = [0] + a_sign[1:]
    rest = 0
    for j in range(DEGREE - 2, -1, -1):
        q_mask_j = v_mask[j] ^ gf_mul(mask[j], delta)
        rest = gf_mul(rest ^ a_verif[j + 1], delta) ^ q_mask_j
    eval_v = eval_quicksilver(
        verifier_order,
        delta,
        r0,
        r1,
        c0,
        c1,
        k_before,
        k_after,
        swap_post_raise_blocks=verifier_swap_post_raise,
    )
    a_verif[0] = eval_v ^ rest

    verif_chall = h2_3_challenge(chall2, a_verif, ctr)
    accepted = verif_chall == sig_chall
    return accepted, p_raw_sign, a_sign[0], a_verif[0], delta


def main() -> None:
    # Distinct VOLE MACs V_i for the four bit-clearing constraints at relations.h:290
    V_k0 = 0x112233445566778899AABBCCDDEEFF01
    V_k1 = 0x2233445566778899AABBCCDDEEFF0102
    V_J0 = 0x33445566778899AABBCCDDEEFF010203
    V_J1 = 0x445566778899AABBCCDDEEFF01020304

    order_pinned = [V_k0, V_J0, V_k1, V_J1]   # relations.h:290 interleaved
    order_grouped = [V_k0, V_k1, V_J0, V_J1]  # grouped by key (identical valid witness)

    r0 = 0x0123456789ABCDEF0123456789ABCDEF
    r1 = 0xFEDCBA9876543210
    c0 = 0xDEADBEEFCAFEBABE0102030405060708
    c1 = 0x13579BDF2468ACE0FEDCBA9876543210

    print("=== Appendix K QuickSilver Constraint-Order Verification (Identical Valid Witness Bytes) ===")

    # 1. Isolated 4-constraint check (matching closed-form GF(2^128) formula)
    p_pin = interpolate_poly(order_pinned, r0, r1, c0, c1)
    p_grp = interpolate_poly(order_grouped, r0, r1, c0, c1)
    closed_form_diff = gf_mul(
        gf_mul(c0, gf_mul(r0, r0) ^ r0) ^ gf_mul(c1, gf_mul(r1, r1) ^ r1),
        V_J0 ^ V_k1,
    )
    assert (p_pin[6] ^ p_grp[6]) == closed_form_diff
    assert closed_form_diff != 0
    print(f"  Isolated 4-constraint a_pinned[6]  = {p_pin[6]:032x}")
    print(f"  Isolated 4-constraint a_grouped[6] = {p_grp[6]:032x}")
    print(f"  Difference (matches closed form)   = {closed_form_diff:032x}")

    # 2. Clean control: same order (pinned == pinned) across full variant-aes (160 pre-raise, 240 post-raise)
    ok_ctrl, _, a0_s_ctrl, a0_v_ctrl, _ = sign_and_verify(order_pinned, order_pinned, 160, 240)
    assert ok_ctrl and a0_s_ctrl == a0_v_ctrl
    print(
        f"  [CONTROL] variant-aes same order (A vs A): a_sign[0] == a_verif[0] ({a0_s_ctrl:032x}) -> verify={int(ok_ctrl)} (ACCEPT)"
    )

    # 3. Positive witness 1: variant-aes L290 swap (160 before raise_degree, 240 after = 400 suffix constraints)
    ok_aes, _, a0_s_aes, a0_v_aes, delta_aes = sign_and_verify(order_pinned, order_grouped, 160, 240)
    expected_delta_a6_aes = gf_mul(
        gf_mul(c0, gf_mul(gf_pow(r0, 400), gf_mul(r0, r0) ^ r0))
        ^ gf_mul(c1, gf_mul(gf_pow(r1, 400), gf_mul(r1, r1) ^ r1)),
        V_J0 ^ V_k1,
    )
    assert not ok_aes
    assert (a0_s_aes ^ a0_v_aes) == gf_mul(expected_delta_a6_aes, gf_pow(delta_aes, 6))
    print("  [POSITIVE 1] variant-aes swapped L290 (A vs B, +400 suffix constraints):")
    print(f"    a_sign[0]  = {a0_s_aes:032x}")
    print(f"    a_verif[0] = {a0_v_aes:032x}")
    print(f"    diff == Delta_a6 * delta^6 (exact match) -> verify={int(ok_aes)} (REJECT)")

    # 4. Positive witness 2: variant-em L290 swap (80 before raise_degree, 240 after = 320 suffix constraints)
    ok_em, _, a0_s_em, a0_v_em, delta_em = sign_and_verify(order_pinned, order_grouped, 80, 240)
    expected_delta_a6_em = gf_mul(
        gf_mul(c0, gf_mul(gf_pow(r0, 320), gf_mul(r0, r0) ^ r0))
        ^ gf_mul(c1, gf_mul(gf_pow(r1, 320), gf_mul(r1, r1) ^ r1)),
        V_J0 ^ V_k1,
    )
    assert not ok_em
    assert (a0_s_em ^ a0_v_em) == gf_mul(expected_delta_a6_em, gf_pow(delta_em, 6))
    print("  [POSITIVE 2] variant-em  swapped L290 (A vs B, +320 suffix constraints):")
    print(f"    a_sign[0]  = {a0_s_em:032x}")
    print(f"    a_verif[0] = {a0_v_em:032x}")
    print(f"    diff == Delta_a6 * delta^6 (exact match) -> verify={int(ok_em)} (REJECT)")

    # 5. Positive witness 3: variant-aes post-raise block reorder (two J calls before k call, identical witness bytes)
    ok_blk, _, a0_s_blk, a0_v_blk, _ = sign_and_verify(
        order_pinned, order_pinned, 160, 240, verifier_swap_post_raise=True
    )
    assert not ok_blk and a0_s_blk != a0_v_blk
    print("  [POSITIVE 3] variant-aes post-raise J-calls before k-call (identical L290 & witness bytes):")
    print(f"    a_sign[0]  = {a0_s_blk:032x}")
    print(f"    a_verif[0] = {a0_v_blk:032x}")
    print(f"    diff       = {(a0_s_blk ^ a0_v_blk):032x} (!= 0) -> verify={int(ok_blk)} (REJECT)")

    print("\nALL CHECKS PASSED.")


if __name__ == "__main__":
    main()
