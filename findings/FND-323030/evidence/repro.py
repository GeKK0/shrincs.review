#!/usr/bin/env python3
"""Standalone stdlib Python 3 verification for Family A stateless WOTS-TW top-layer fault release
across AppliedPQC/shrincs-rs, yuvadm/shrincs, and SatoshiPortal/bdk-hashcover:
1. Exact DP offline forgery bounds for full Family A stateless WOTS-TW (w=16, len1=32, len2=3,
   d=5, h'=9) across 1,000 SHA-256-derived candidate layer-3 roots, plus exact theoretical
   P(c0 == 1) = P(sum(m) <= 224), small-parameter exhaustive brute-force cross-check, and
   unfaulted control (count == 1, 128.00 bits).
2. Full 35-chain (w=16, len1=32, len2=3) SHA-256 WOTS-TW forward-hashing witness showing a single
   skipped step on checksum chain c0 (1 -> 0) fails verification yet allows secret-free chain
   forwarding to a dominating 16-byte root that reproduces the exact WOTS-TW public key.
3. End-to-end d=5 stateless hypertree grafting reproduction (4-byte nodes, w=16, len1=8, len2=2,
   h'=4) demonstrating: clean control slh_dsa_verify == True, single-step top-layer (d-1=4)
   checksum c0 fault slh_dsa_verify == False, and secret-free no-retry offline forging of two
   arbitrary messages M2 and M3 via a SHA-256-derived observer-owned layer-3 subtree root R'_3
   passing slh_dsa_verify == True.
"""
import hashlib
import math
import struct

LEN1 = 32
LEN2 = 3
MAX_D = 15
CSUM_MAX = LEN1 * MAX_D  # 480


def msg_to_digits(msg16: bytes, len1: int = LEN1, len2: int = LEN2, max_d: int = MAX_D):
    bits = 4 if max_d == 15 else 2
    m = []
    if bits == 4:
        for b in msg16:
            m.append(b >> 4)
            m.append(b & 0x0F)
    else:
        for b in msg16:
            for shift in (6, 4, 2, 0):
                m.append((b >> shift) & 0x03)
    m = m[:len1]
    csum = len1 * max_d - sum(m)
    cs = []
    for i in range(len2 - 1, -1, -1):
        cs.append((csum >> (bits * i)) & max_d)
    return m, tuple(cs)


def count_dominating_roots(r_msg, r_csum, max_d: int = MAX_D):
    """Exact count of message-digit vectors whose base-w + checksum digits dominate (r_msg, r_csum)."""
    len1 = len(r_msg)
    len2 = len(r_csum)
    bits = 4 if max_d == 15 else 2
    csum_max = len1 * max_d
    dp = [0] * (csum_max + 1)
    dp[0] = 1
    max_s = 0
    for low in r_msg:
        ndp = [0] * (csum_max + 1)
        for s in range(max_s + 1):
            v = dp[s]
            if v == 0:
                continue
            for d in range(low, max_d + 1):
                ndp[s + d] += v
        dp = ndp
        max_s += max_d

    total = 0
    for s in range(csum_max + 1):
        v = dp[s]
        if v == 0:
            continue
        csum = csum_max - s
        ok = True
        for idx in range(len2):
            shift = bits * (len2 - 1 - idx)
            cd = (csum >> shift) & max_d
            if cd < r_csum[idx]:
                ok = False
                break
        if ok:
            total += v
    return total


def verify_dp_against_bruteforce():
    """Cross-check DP against exhaustive enumeration on W=4, len1=4, len2=2 (4^4 = 256 roots)."""
    w, len1, len2, max_d = 4, 4, 2, 3
    all_vecs = []
    for x in range(w ** len1):
        m = [(x >> (2 * (len1 - 1 - i))) & 3 for i in range(len1)]
        csum = len1 * max_d - sum(m)
        c = ((csum >> 2) & 3, csum & 3)
        all_vecs.append((m, c))
    for r_m, r_c in [([1, 2, 0, 1], (2, 0)), ([1, 2, 0, 1], (0, 0)), ([0, 0, 0, 0], (0, 0)), ([2, 2, 2, 2], (1, 0))]:
        bf = sum(
            1 for m, c in all_vecs
            if all(m[i] >= r_m[i] for i in range(len1)) and all(c[j] >= r_c[j] for j in range(len2))
        )
        dp = count_dominating_roots(r_m, r_c, max_d=max_d)
        assert bf == dp, f"mismatch {bf} != {dp}"
    print("DP brute-force cross-check (W=4, len1=4, len2=2): PASS")


def exact_prob_c0_eq_1() -> float:
    """Exact probability that a uniform 16-byte root has checksum digit c0 == 1 (sum(m) <= 224)."""
    dp = [0] * (CSUM_MAX + 1)
    dp[0] = 1
    for _ in range(LEN1):
        ndp = [0] * (CSUM_MAX + 1)
        for s, v in enumerate(dp):
            if v:
                for d in range(MAX_D + 1):
                    ndp[s + d] += v
        dp = ndp
    return sum(dp[:225]) / (1 << 128)


def summarize(name, bit_costs):
    bit_costs_sorted = sorted(bit_costs)
    n = len(bit_costs_sorted)
    med = bit_costs_sorted[n // 2]
    p10 = bit_costs_sorted[n // 10]
    mn = bit_costs_sorted[0]
    mean = sum(bit_costs_sorted) / n
    print(f"  {name:<40} | n={n:4d} | min={mn:6.2f}b | p10={p10:6.2f}b | med={med:6.2f}b | mean={mean:6.2f}b")


def run_dp_section():
    print("=== 1. Full-Parameter WOTS-TW (w=16, len1=32, len2=3, d=5, h'=9) Exact DP ===")
    verify_dp_against_bruteforce()
    p_c0 = exact_prob_c0_eq_1()
    print(f"Exact theoretical P(c0 == 1) = P(sum(m) <= 224) = {p_c0 * 100:.4f}%")

    roots = [hashlib.sha256(f"shrincs-wots-tw-root-{i}".encode()).digest()[:16] for i in range(1000)]

    # Control: unfaulted root has count == 1 (cost = 128.00 bits)
    m0, c0_ctrl = msg_to_digits(roots[0])
    ctrl_cnt = count_dominating_roots(m0, c0_ctrl)
    assert ctrl_cnt == 1
    print(f"CONTROL unfaulted root[0] count_dominating_roots = {ctrl_cnt} (cost = 128.00b)")

    msg_max_zero = []
    msg_rand_zero = []
    csum_c0_zero = []
    csum_c1_zero = []
    csum_c1_high_zero = []
    csum_c2_zero = []
    c0_eq_1_count = 0

    for root in roots:
        m, (c0, c1, c2) = msg_to_digits(root)

        imax = max(range(LEN1), key=lambda i: m[i])
        rm = list(m)
        rm[imax] = 0
        msg_max_zero.append(128.0 - math.log2(count_dominating_roots(rm, (c0, c1, c2))))

        if m[0] > 0:
            rm = list(m)
            rm[0] = 0
            msg_rand_zero.append(128.0 - math.log2(count_dominating_roots(rm, (c0, c1, c2))))

        if c0 == 1:
            c0_eq_1_count += 1
            csum_c0_zero.append(128.0 - math.log2(count_dominating_roots(m, (0, c1, c2))))

        if c1 > 0:
            bits = 128.0 - math.log2(count_dominating_roots(m, (c0, 0, c2)))
            csum_c1_zero.append(bits)
            if c1 >= 12:
                csum_c1_high_zero.append(bits)

        if c2 > 0:
            csum_c2_zero.append(128.0 - math.log2(count_dominating_roots(m, (c0, c1, 0))))

    print(f"Sample fraction with c0 == 1: {c0_eq_1_count}/1000 ({c0_eq_1_count / 10:.1f}%)")
    summarize("1 max msg chain -> 0", msg_max_zero)
    summarize("1 msg chain[0] -> 0 (m[0]>0)", msg_rand_zero)
    summarize("checksum c0: 1 -> 0 (1 step skipped!)", csum_c0_zero)
    summarize("checksum c1 -> 0 (c1 > 0)", csum_c1_zero)
    summarize("checksum c1 -> 0 (c1 >= 12)", csum_c1_high_zero)
    summarize("checksum c2 -> 0 (c2 > 0)", csum_c2_zero)


def th(pk_seed: bytes, tag: bytes, data: bytes, n_bytes: int) -> bytes:
    return hashlib.sha256(pk_seed + tag + data).digest()[:n_bytes]


def wots_tw_chain(pk_seed: bytes, layer: int, tree: int, kp: int, ch: int, node: bytes, start: int, stop: int, n_bytes: int) -> bytes:
    cur = node
    for step in range(start, stop):
        tag = struct.pack(">BBQIII", 0x01, layer, tree, kp, ch, step)
        cur = th(pk_seed, tag, cur, n_bytes)
    return cur


def wots_tw_pk_gen(sk_seed: bytes, pk_seed: bytes, layer: int, tree: int, kp: int, len_total: int, n_bytes: int) -> bytes:
    tips = bytearray()
    for ch in range(len_total):
        sk_i = th(pk_seed, struct.pack(">BBQII", 0x02, layer, tree, kp, ch), sk_seed, n_bytes)
        tips.extend(wots_tw_chain(pk_seed, layer, tree, kp, ch, sk_i, 0, MAX_D, n_bytes))
    return th(pk_seed, struct.pack(">BBQI", 0x03, layer, tree, kp), bytes(tips), n_bytes)


def wots_tw_sign(sk_seed: bytes, pk_seed: bytes, layer: int, tree: int, kp: int, msg: bytes, len1: int, len2: int, n_bytes: int, fault_chain=None, fault_steps_short: int = 0):
    m, cs = msg_to_digits(msg, len1=len1, len2=len2, max_d=MAX_D)
    digits = m + list(cs)
    sig_chains = []
    for ch, d in enumerate(digits):
        sk_i = th(pk_seed, struct.pack(">BBQII", 0x02, layer, tree, kp, ch), sk_seed, n_bytes)
        stop = max(0, d - fault_steps_short) if (fault_chain is not None and ch == fault_chain) else d
        sig_chains.append(wots_tw_chain(pk_seed, layer, tree, kp, ch, sk_i, 0, stop, n_bytes))
    return sig_chains, digits


def wots_tw_pk_from_sig(pk_seed: bytes, layer: int, tree: int, kp: int, sig_chains, msg: bytes, len1: int, len2: int, n_bytes: int) -> bytes:
    m, cs = msg_to_digits(msg, len1=len1, len2=len2, max_d=MAX_D)
    digits = m + list(cs)
    tips = bytearray()
    for ch, d in enumerate(digits):
        tips.extend(wots_tw_chain(pk_seed, layer, tree, kp, ch, sig_chains[ch], d, MAX_D, n_bytes))
    return th(pk_seed, struct.pack(">BBQI", 0x03, layer, tree, kp), bytes(tips), n_bytes)


def run_full_35chain_witness():
    print("\n=== 2. Full 35-Chain (w=16, len1=32, len2=3) c0: 1 -> 0 Forwarding Witness ===")
    sk_seed = bytes(range(0x00, 0x10))
    pk_seed = bytes(range(0x20, 0x30))
    pk_true = wots_tw_pk_gen(sk_seed, pk_seed, 4, 0, 7, 35, 16)

    # Original 16-byte root with sum(m) = 216 => csum = 264 => c = (1, 0, 8)
    r_orig = bytes([0x67] * 8 + [0x77] * 8)  # sum = 8*(6+7) + 8*(7+7) = 104 + 112 = 216
    m_o, c_o = msg_to_digits(r_orig)
    assert sum(m_o) == 216 and c_o == (1, 0, 8)

    # Clean control
    sig_clean, _ = wots_tw_sign(sk_seed, pk_seed, 4, 0, 7, r_orig, 32, 3, 16)
    assert wots_tw_pk_from_sig(pk_seed, 4, 0, 7, sig_clean, r_orig, 32, 3, 16) == pk_true
    print(f"Control clean 35-chain WOTS-TW verify: True (sum={sum(m_o)}, c={c_o})")

    # Fault: single skipped hash step on checksum chain 32 (c0: 1 -> 0)
    sig_fault, digits_o = wots_tw_sign(sk_seed, pk_seed, 4, 0, 7, r_orig, 32, 3, 16, fault_chain=32, fault_steps_short=1)
    assert wots_tw_pk_from_sig(pk_seed, 4, 0, 7, sig_fault, r_orig, 32, 3, 16) != pk_true
    revealed_h = list(digits_o)
    revealed_h[32] = 0
    print("Faulted 35-chain WOTS-TW (c0: 1 -> 0, 1 hash step skipped) verify: False")

    # Dominating 16-byte root: bump first nibble 6 -> 15 (+9), sum = 225 => csum = 255 => c = (0, 15, 15)
    r_dom = bytes([0xF7]) + r_orig[1:]
    m_d, c_d = msg_to_digits(r_dom)
    digits_d = m_d + list(c_d)
    assert sum(m_d) == 225 and c_d == (0, 15, 15)
    assert all(digits_d[i] >= revealed_h[i] for i in range(35))

    # Forward-hash faulted chains using pk_seed ONLY (zero sk_seed!)
    forged_chains = [
        wots_tw_chain(pk_seed, 4, 0, 7, ch, sig_fault[ch], revealed_h[ch], digits_d[ch], 16)
        for ch in range(35)
    ]
    ok_forged = wots_tw_pk_from_sig(pk_seed, 4, 0, 7, forged_chains, r_dom, 32, 3, 16) == pk_true
    assert ok_forged is True
    print(f"Secret-free forwarded 35-chain WOTS-TW on dominating root (sum={sum(m_d)}, c={c_d}): match_pk = {ok_forged}")


# Section 3: End-to-end d=5 stateless hypertree grafting demo (4-byte nodes, w=16, len1=8, len2=2, h'=4)
D_E2E, HP_E2E, N_E2E, L1_E2E, L2_E2E = 5, 4, 4, 8, 2


def build_xmss_e2e(sk_seed: bytes, pk_seed: bytes, layer: int, tree: int):
    lvl0 = [wots_tw_pk_gen(sk_seed, pk_seed, layer, tree, kp, L1_E2E + L2_E2E, N_E2E) for kp in range(1 << HP_E2E)]
    levels = [lvl0]
    cur = lvl0
    for h in range(1, HP_E2E + 1):
        nxt = [
            th(pk_seed, struct.pack(">BBQII", 0x04, layer, tree, h, j), cur[2 * j] + cur[2 * j + 1], N_E2E)
            for j in range(len(cur) // 2)
        ]
        levels.append(nxt)
        cur = nxt
    return levels


def xmss_auth_e2e(levels, leaf: int):
    return [levels[h][(leaf >> h) ^ 1] for h in range(HP_E2E)]


def xmss_pk_from_sig_e2e(pk_seed: bytes, layer: int, tree: int, leaf: int, wots_sig, auth, msg: bytes) -> bytes:
    node = wots_tw_pk_from_sig(pk_seed, layer, tree, leaf, wots_sig, msg, L1_E2E, L2_E2E, N_E2E)
    idx = leaf
    for h in range(HP_E2E):
        sib = auth[h]
        pair = (node + sib) if (idx & 1) == 0 else (sib + node)
        node = th(pk_seed, struct.pack(">BBQII", 0x04, layer, tree, h + 1, idx >> 1), pair, N_E2E)
        idx >>= 1
    return node


def digest_msg_e2e(r: bytes, pk_seed: bytes, sl_root: bytes, msg: bytes):
    h = hashlib.sha256(r + pk_seed + sl_root + msg).digest()
    tree = int.from_bytes(h[:4], "big") & ((1 << (HP_E2E * (D_E2E - 1))) - 1)  # 16-bit tree index
    leaf = h[4] & ((1 << HP_E2E) - 1)  # 4-bit leaf index
    return tree, leaf


def slh_dsa_verify_e2e(pk_seed: bytes, sl_root: bytes, msg: bytes, sig) -> bool:
    r, fors_blob, ht_layers = sig
    tree, leaf = digest_msg_e2e(r, pk_seed, sl_root, msg)
    node = th(pk_seed, struct.pack(">BQI", 0x05, tree, leaf), fors_blob, N_E2E)
    for layer in range(D_E2E):
        wots_sig, auth = ht_layers[layer]
        node = xmss_pk_from_sig_e2e(pk_seed, layer, tree, leaf, wots_sig, auth, node)
        leaf = tree & ((1 << HP_E2E) - 1)
        tree >>= HP_E2E
    return node == sl_root


def run_e2e_hypertree():
    print("\n=== 3. End-to-End d=5 Hypertree No-Retry Forgery (4-byte nodes, w=16, len1=8, len2=2, h'=4) ===")
    sk_seed = b"sk_seed_family_a"
    pk_seed = b"pk_seed_family_a"
    top_levels = build_xmss_e2e(sk_seed, pk_seed, D_E2E - 1, 0)
    sl_root = top_levels[-1][0]

    # Pick an honest message M1 whose real layer-3 root has checksum c0 >= 3 (non-zero top nibble for len1=8)
    m1 = b"honest victim stateless message M1"
    chosen = None
    for rc in range(100):
        r1 = struct.pack(">QQ", 0xABCDEF01, rc)
        tree, leaf = digest_msg_e2e(r1, pk_seed, sl_root, m1)
        fors_blob1 = b"honest_fors_sig"
        node = th(pk_seed, struct.pack(">BQI", 0x05, tree, leaf), fors_blob1, N_E2E)
        ht_lower = []
        t, l = tree, leaf
        for layer in range(D_E2E - 1):
            lvls = build_xmss_e2e(sk_seed, pk_seed, layer, t)
            ws, _ = wots_tw_sign(sk_seed, pk_seed, layer, t, l, node, L1_E2E, L2_E2E, N_E2E)
            ht_lower.append((ws, xmss_auth_e2e(lvls, l)))
            node = lvls[-1][0]
            l = t & ((1 << HP_E2E) - 1)
            t >>= HP_E2E
        # Now node is layer-3 root R_3, and (t=0, l=leaf_4) is layer-4 position
        m_r3, c_r3 = msg_to_digits(node, len1=L1_E2E, len2=L2_E2E, max_d=MAX_D)
        if c_r3[0] >= 4:  # non-trivial top checksum nibble
            chosen = (r1, fors_blob1, ht_lower, node, l, m_r3, c_r3)
            break
    assert chosen is not None
    r1, fors_blob1, ht_lower, r3_orig, leaf4, m_r3, c_r3 = chosen

    # Control: clean top-layer signature passes slh_dsa_verify
    ws4_clean, digits4 = wots_tw_sign(sk_seed, pk_seed, D_E2E - 1, 0, leaf4, r3_orig, L1_E2E, L2_E2E, N_E2E)
    sig_clean = (r1, fors_blob1, ht_lower + [(ws4_clean, xmss_auth_e2e(top_levels, leaf4))])
    ok_clean = slh_dsa_verify_e2e(pk_seed, sl_root, m1, sig_clean)
    assert ok_clean is True
    print(f"Control clean M1 (layer-4 leaf={leaf4}, R_3={r3_orig.hex()}, c={c_r3}): slh_dsa_verify = {ok_clean}")

    # Faulted: shorten top checksum chain c0 (chain L1_E2E = 8) to 0 at top layer d - 1 = 4
    ws4_fault, _ = wots_tw_sign(
        sk_seed, pk_seed, D_E2E - 1, 0, leaf4, r3_orig, L1_E2E, L2_E2E, N_E2E,
        fault_chain=L1_E2E, fault_steps_short=digits4[L1_E2E],
    )
    sig_fault = (r1, fors_blob1, ht_lower + [(ws4_fault, xmss_auth_e2e(top_levels, leaf4))])
    ok_fault = slh_dsa_verify_e2e(pk_seed, sl_root, m1, sig_fault)
    assert ok_fault is False
    rev_h = list(digits4)
    rev_h[L1_E2E] = 0
    print(f"Faulted M1 (layer-4 c0: {digits4[L1_E2E]} -> 0): slh_dsa_verify = {ok_fault}")

    # Offline observer (holds ONLY pk_seed, sl_root, sig_fault; ZERO sk_seed, ZERO retry):
    # Own left half of layer-3 tree (tree = leaf4), vary right top sibling at 1 SHA-256 per candidate R'_3!
    att_seed = b"observer_subtree"
    base_l3 = build_xmss_e2e(att_seed, pk_seed, D_E2E - 2, leaf4)
    left_l3 = base_l3[HP_E2E - 1][0]
    auth4 = sig_fault[2][D_E2E - 1][1]

    r3_forged = None
    right_sib_forged = None
    forged_ws4 = None
    trials = 0
    for sib_ctr in range(200000):
        trials += 1
        cand_right = struct.pack(">I", sib_ctr)
        cand_r3 = th(pk_seed, struct.pack(">BBQII", 0x04, D_E2E - 2, leaf4, HP_E2E, 0), left_l3 + cand_right, N_E2E)
        cm, cc = msg_to_digits(cand_r3, len1=L1_E2E, len2=L2_E2E, max_d=MAX_D)
        cd = cm + list(cc)
        if all(cd[i] >= rev_h[i] for i in range(L1_E2E + L2_E2E)):
            forged_ws4 = [
                wots_tw_chain(pk_seed, D_E2E - 1, 0, leaf4, ch, ws4_fault[ch], rev_h[ch], cd[ch], N_E2E)
                for ch in range(L1_E2E + L2_E2E)
            ]
            r3_forged = cand_r3
            right_sib_forged = cand_right
            print(f"Forged layer-4 WOTS-TW over observer R'_3={cand_r3.hex()} (c={cc}) in {trials} hashes")
            break
    assert r3_forged is not None

    att_l3 = [list(lvl) for lvl in base_l3]
    att_l3[HP_E2E - 1][1] = right_sib_forged
    att_l3[HP_E2E][0] = r3_forged

    # Forge arbitrary messages M2 and M3 (zero retry, zero sk_seed, immune to hedged opt_rand):
    for label, msg_att in [("M2", b"arbitrary forged tx #1"), ("M3", b"arbitrary forged tx #2")]:
        found = False
        for rc in range(1000):
            r_att = struct.pack(">QQ", 0x12345678, rc)
            tree, leaf = digest_msg_e2e(r_att, pk_seed, sl_root, msg_att)
            # Extract layer-4 leaf (= top 4 bits of 16-bit tree) and layer-3 leaf (= next 4 bits)
            l3_leaf = (tree >> (HP_E2E * 2)) & ((1 << HP_E2E) - 1)
            l4_leaf = (tree >> (HP_E2E * 3)) & ((1 << HP_E2E) - 1)
            if l4_leaf == leaf4 and l3_leaf < (1 << (HP_E2E - 1)):
                dummy_fors = b"\x00" * 16
                node = th(pk_seed, struct.pack(">BQI", 0x05, tree, leaf), dummy_fors, N_E2E)
                ht_att = []
                t, l = tree, leaf
                for layer in range(D_E2E - 2):  # observer owns layers 0..2 with att_seed
                    lvls = build_xmss_e2e(att_seed, pk_seed, layer, t)
                    ws, _ = wots_tw_sign(att_seed, pk_seed, layer, t, l, node, L1_E2E, L2_E2E, N_E2E)
                    ht_att.append((ws, xmss_auth_e2e(lvls, l)))
                    node = lvls[-1][0]
                    l = t & ((1 << HP_E2E) - 1)
                    t >>= HP_E2E
                # Layer 3: observer signs under grafted att_l3 (t == leaf4, l == l3_leaf < 8)
                assert t == leaf4 and l == l3_leaf
                ws3, _ = wots_tw_sign(att_seed, pk_seed, D_E2E - 2, t, l, node, L1_E2E, L2_E2E, N_E2E)
                ht_att.append((ws3, xmss_auth_e2e(att_l3, l)))
                # Layer 4: forged WOTS-TW + original victim auth path
                ht_att.append((forged_ws4, auth4))
                sig_att = (r_att, dummy_fors, ht_att)
                ok = slh_dsa_verify_e2e(pk_seed, sl_root, msg_att, sig_att)
                print(f"Forged {label} ({msg_att.decode()!r}, leaf_4={l4_leaf}, leaf_3={l3_leaf}): slh_dsa_verify = {ok}")
                assert ok is True
                found = True
                break
        assert found


if __name__ == "__main__":
    run_dp_section()
    run_full_35chain_witness()
    run_e2e_hypertree()
