#!/usr/bin/env python3
"""Standalone stdlib SHA-256 verification of Family B xmss_sign_with_root
sibling-leaf fault propagation passing VerifyStateless and causing layer-(i+1)
WOTS+C reuse on deterministic retry, contrasted against independent xmss_sign +
xmss_root (shrincs-c, shrincs-cpp, and baseline 10-shrincs.tex).

Includes:
  1. 2-layer hypertree (h'=4, D=2) positive witnesses and negative controls
     comparing single-buffer xmss_sign_with_root vs independent xmss_root.
  2. Exhaustive 16-leaf sweep over h'=4 confirming all 15/15 sibling leaves
     pass VerifyStateless with distinct layer-0 roots while the 1/1 active leaf
     fails VerifyStateless.
  3. Exact sibling-leaf fractions for SHRINCS-B / SHRINCS-L (D=2, h'=12) and
     SHRINCS-B32 (D=4, h'=8).
"""
import hashlib

N = 16


def H(*parts: bytes) -> bytes:
    h = hashlib.sha256()
    for p in parts:
        h.update(p)
    return h.digest()[:N]


def wots_pk_gen(sk_seed: bytes, layer: int, tree: int, leaf: int) -> bytes:
    return H(
        b"wots_pk",
        sk_seed,
        layer.to_bytes(4, "big"),
        tree.to_bytes(4, "big"),
        leaf.to_bytes(4, "big"),
    )


def wots_sign(msg: bytes, sk_seed: bytes, layer: int, tree: int, leaf: int) -> bytes:
    return H(
        b"wots_sig",
        sk_seed,
        layer.to_bytes(4, "big"),
        tree.to_bytes(4, "big"),
        leaf.to_bytes(4, "big"),
        msg,
    )


def wots_pk_from_sig(
    sig: bytes, msg: bytes, sk_seed: bytes, layer: int, tree: int, leaf: int
) -> bytes:
    expected = wots_sign(msg, sk_seed, layer, tree, leaf)
    if sig == expected:
        return wots_pk_gen(sk_seed, layer, tree, leaf)
    return H(b"wrong_pk", sig, msg)


def xmss_sign_with_root_single_buffer(
    msg, sk_seed, layer, tree, h_prime, idx, fault_mode=None, fault_leaf=None
):
    """Mirrors XuJiandong/shrincs-rs src/xmss.rs L155-207 (xmss_sign_with_root)."""
    wots_sig = wots_sign(msg, sk_seed, layer, tree, idx)
    if fault_mode == "wots_sig":
        wots_sig = bytes([wots_sig[0] ^ 1]) + wots_sig[1:]

    current = [wots_pk_gen(sk_seed, layer, tree, leaf) for leaf in range(1 << h_prime)]
    if fault_leaf is not None:
        current[fault_leaf] = bytes([current[fault_leaf][0] ^ 1]) + current[fault_leaf][1:]
    elif fault_mode == "active_leaf":
        current[idx] = bytes([current[idx][0] ^ 1]) + current[idx][1:]
    elif fault_mode == "sibling_leaf":
        sib0 = idx ^ 1
        current[sib0] = bytes([current[sib0][0] ^ 1]) + current[sib0][1:]
    elif fault_mode == "distant_sibling_leaf":
        distant = idx ^ (1 << (h_prime - 1))
        current[distant] = bytes([current[distant][0] ^ 1]) + current[distant][1:]

    auth = []
    for level in range(h_prime):
        sibling = (idx >> level) ^ 1
        auth.append(current[sibling])
        nxt = []
        for j in range(len(current) // 2):
            nxt.append(
                H(
                    b"node",
                    layer.to_bytes(4, "big"),
                    tree.to_bytes(4, "big"),
                    (level + 1).to_bytes(4, "big"),
                    j.to_bytes(4, "big"),
                    current[2 * j],
                    current[2 * j + 1],
                )
            )
        current = nxt
    return (wots_sig, auth), current[0]


def xmss_sign_and_root_independent(msg, sk_seed, layer, tree, h_prime, idx, fault_mode=None):
    """Mirrors shrincs-c / shrincs-cpp / baseline spec: xmss_sign and xmss_root separate."""
    (wots_sig, auth), _ = xmss_sign_with_root_single_buffer(
        msg, sk_seed, layer, tree, h_prime, idx, fault_mode=fault_mode
    )
    _, clean_root = xmss_sign_with_root_single_buffer(
        msg, sk_seed, layer, tree, h_prime, idx, fault_mode=None
    )
    return (wots_sig, auth), clean_root


def xmss_pk_from_sig(sig, msg, sk_seed, layer, tree, h_prime, idx):
    wots_sig, auth = sig
    node = wots_pk_from_sig(wots_sig, msg, sk_seed, layer, tree, idx)
    cur = idx
    for level in range(h_prime):
        sib = auth[level]
        if (cur & 1) == 0:
            left, right = node, sib
        else:
            left, right = sib, node
        node = H(
            b"node",
            layer.to_bytes(4, "big"),
            tree.to_bytes(4, "big"),
            (level + 1).to_bytes(4, "big"),
            (cur >> 1).to_bytes(4, "big"),
            left,
            right,
        )
        cur >>= 1
    return node


def run_2layer_test(mode_name, layer0_fn, fault_mode):
    sk_seed = b"0123456789abcdef"
    h_prime = 4
    pors_pk = H(b"pors_pk", b"fixed_msg")
    idx0, idx1 = 5, 3
    _, pk_sl = xmss_sign_with_root_single_buffer(
        b"\x00" * N, sk_seed, 1, 0, h_prime, idx1, fault_mode=None
    )

    sig0_clean, root0_clean = layer0_fn(pors_pk, sk_seed, 0, idx1, h_prime, idx0, fault_mode=None)
    sig1_clean, _ = xmss_sign_with_root_single_buffer(
        root0_clean, sk_seed, 1, 0, h_prime, idx1, fault_mode=None
    )

    sig0_f, root0_f = layer0_fn(pors_pk, sk_seed, 0, idx1, h_prime, idx0, fault_mode=fault_mode)
    sig1_f, _ = xmss_sign_with_root_single_buffer(
        root0_f, sk_seed, 1, 0, h_prime, idx1, fault_mode=None
    )

    rec0 = xmss_pk_from_sig(sig0_f, pors_pk, sk_seed, 0, idx1, h_prime, idx0)
    rec1 = xmss_pk_from_sig(sig1_f, rec0, sk_seed, 1, 0, h_prime, idx1)
    passes_verify = rec1 == pk_sl
    reuses_layer1_on_distinct_root = (root0_f != root0_clean) and (sig1_f[0] != sig1_clean[0])
    print(
        f"{mode_name:<12} | fault={str(fault_mode):<20} | passes_VerifyStateless={str(passes_verify):<5} | "
        f"layer1_signed_distinct_root={str(reuses_layer1_on_distinct_root):<5}"
    )


def run_exhaustive_leaf_sweep():
    sk_seed = b"0123456789abcdef"
    h_prime = 4
    pors_pk = H(b"pors_pk", b"fixed_msg")
    idx0, idx1 = 5, 3
    _, pk_sl = xmss_sign_with_root_single_buffer(
        b"\x00" * N, sk_seed, 1, 0, h_prime, idx1, fault_mode=None
    )
    _, root0_clean = xmss_sign_with_root_single_buffer(
        pors_pk, sk_seed, 0, idx1, h_prime, idx0, fault_mode=None
    )

    sib_pass_and_distinct = 0
    active_pass = 0
    for leaf in range(1 << h_prime):
        sig0_f, root0_f = xmss_sign_with_root_single_buffer(
            pors_pk, sk_seed, 0, idx1, h_prime, idx0, fault_leaf=leaf
        )
        sig1_f, _ = xmss_sign_with_root_single_buffer(
            root0_f, sk_seed, 1, 0, h_prime, idx1, fault_mode=None
        )
        rec0 = xmss_pk_from_sig(sig0_f, pors_pk, sk_seed, 0, idx1, h_prime, idx0)
        rec1 = xmss_pk_from_sig(sig1_f, rec0, sk_seed, 1, 0, h_prime, idx1)
        ok = rec1 == pk_sl
        if leaf == idx0:
            if ok:
                active_pass += 1
        else:
            if ok and root0_f != root0_clean:
                sib_pass_and_distinct += 1
    print(
        f"Exhaustive h'=4 leaf sweep (idx={idx0}): "
        f"sibling_leaves_passing_verify_with_distinct_root={sib_pass_and_distinct}/{(1 << h_prime) - 1}, "
        f"active_leaf_passing_verify={active_pass}/1"
    )


def main():
    print("2-layer Family B hypertree fault model (h'=4, D=2):")
    for fault in [None, "wots_sig", "active_leaf", "sibling_leaf", "distant_sibling_leaf"]:
        run_2layer_test("famB-rs", xmss_sign_with_root_single_buffer, fault)
    print("-" * 92)
    for fault in [None, "wots_sig", "active_leaf", "sibling_leaf", "distant_sibling_leaf"]:
        run_2layer_test("c/cpp/spec", xmss_sign_and_root_independent, fault)

    print()
    run_exhaustive_leaf_sweep()

    print()
    for name, d, hp in [("SHRINCS-B / SHRINCS-L", 2, 12), ("SHRINCS-B32", 4, 8)]:
        leaves = 1 << hp
        sib_leaves = leaves - 1
        print(
            f"{name} (D={d}, h'={hp}): {sib_leaves}/{leaves} "
            f"({100.0 * sib_leaves / leaves:.4f}%) of leaves per intermediate layer are sibling leaves"
        )


if __name__ == "__main__":
    main()
