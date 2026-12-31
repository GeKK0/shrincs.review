#!/usr/bin/env python3
"""Clean-room stdlib model of the three-way RBF interaction in SatoshiPortal/bdk-hashcover@30a15c69:
1. Wallet::build_fee_bump (src/wallet/mod.rs L1605-1620, map_keychain L2568-2574) stripping an
   External self-recipient output on a single-keychain P2MR wallet (Wallet::create_single).
2. Wallet::build_fee_bump (L1585-1589) freezing a foreign stateful P2MR input at its prior
   witness length while TxBuilder::shrincs_signature_size (src/wallet/tx_builder.rs L735-751)
   updates only Utxo::Local inputs.
3. p2mr::sign_shrincs (src/p2mr/mod.rs L264-325, L398-412) -> ShrincsSigner::sign_message
   (src/shrincs/signer.rs L168-199) -> StateStore::reserve (src/shrincs/state.rs L392-412)
   consuming stateful counters before relay rejection or mid-loop SIGHASH_SINGLE Unsignable.

Uses exact rust-bitcoin 0.32.8 SegWit weight arithmetic (inputless skeleton includes 2-WU
marker/flag; FeeRate * Weight rounds up; Amount / Weight floors to sat/kwu) and bdk-hashcover
P2MR/SHRINCS constants (depth-1 two-leaf mr(), 50-byte SHRINCS leaf script, 33-byte control
block, 34-byte P2MR scriptPubKey, 330-sat P2MR dust threshold).
"""

import math

TX_HEADER_SEGWIT_WU = 42   # 4*(4+1+1+4) + 2 marker/flag
P2MR_OUT_WU = 172          # 4*(8 + 1 + 34)
P2MR_DUST = 330            # (67 + 43) * 3 sat/vB
TXIN_SEGWIT_BASE_WU = 165  # 4*41 + 1 empty witness count
TXIN_NONWIT_WU = 164       # 4*41


def ceil_mul_rate(rate_sat_per_kwu: int, wu: int) -> int:
    return (rate_sat_per_kwu * wu + 999) // 1000


def varint_len(n: int) -> int:
    if n < 0xFD:
        return 1
    if n <= 0xFFFF:
        return 3
    if n <= 0xFFFFFFFF:
        return 5
    return 9


def shrincs_witness_len(sig_len: int, script_len: int = 50, depth: int = 1) -> int:
    cb_len = 1 + 32 * depth
    return (
        varint_len(3)
        + varint_len(sig_len)
        + sig_len
        + varint_len(script_len)
        + script_len
        + varint_len(cb_len)
        + cb_len
    )


def mr_local_sat_weight(max_sig_size: int, script_len: int = 50, depth: int = 1) -> int:
    # miniscript src/descriptor/mr.rs L309-318
    cb_len = 1 + 32 * depth
    return (
        (varint_len(3) - varint_len(0))
        + (varint_len(max_sig_size) + max_sig_size)
        + varint_len(script_len)
        + script_len
        + varint_len(cb_len)
        + cb_len
    )


def run_models() -> None:
    # Depth-1 two-leaf P2MR: mr({pk_mr(<ecc>),pk_mr(shrincs(<shrincs>))})
    # Counter 0 unbalanced SHRINCS sig = 548 B; Counter 1 = 564 B (+16 B); Stateless = 5777 B.
    w_sig0 = shrincs_witness_len(548)     # 637 B
    w_sig1 = shrincs_witness_len(564)     # 653 B
    w_stateless = shrincs_witness_len(5777)  # 5866 B

    # Local signer next sig size (ctr 1 = 564 + 1 sighash byte = 565)
    local_est_sat = mr_local_sat_weight(565)  # 653 WU
    # Foreign input weight in build_fee_bump L1586-1589: serialize(empty script_sig)*4 + serialize(witness)
    foreign_est_sat = 4 + w_sig0  # 641 WU

    assert (w_sig0, w_sig1, w_stateless) == (637, 653, 5866)
    assert (local_est_sat, foreign_est_sat) == (653, 641)

    tx1_in_total = 100_000
    tx1_w_local = TXIN_NONWIT_WU + w_sig0    # 801 WU
    tx1_w_foreign = TXIN_NONWIT_WU + w_sig0  # 801 WU
    tx1_wu = TX_HEADER_SEGWIT_WU + tx1_w_local + tx1_w_foreign + 2 * P2MR_OUT_WU  # 1988 WU
    tx1_vsize = math.ceil(tx1_wu / 4)  # 497 vB
    tx1_fee = 2_500
    tx1_rate_kwu = (tx1_fee * 1000) // tx1_wu  # 1257 sat/kwu
    tx1_rate_vb = tx1_fee / tx1_vsize  # 5.030 sat/vB

    print(f"Baseline tx1 (2 P2MR inputs ctr 0, 2 P2MR outputs): {tx1_wu} WU ({tx1_vsize} vB), "
          f"fee={tx1_fee} sat, prev_rate={tx1_rate_kwu} sat/kwu ({tx1_rate_vb:.3f} sat/vB)")
    print(f"Local input priced WU={TXIN_SEGWIT_BASE_WU + local_est_sat} (actual ctr 1={TXIN_NONWIT_WU + w_sig1}), "
          f"Foreign input priced WU={TXIN_SEGWIT_BASE_WU + foreign_est_sat} "
          f"(actual ctr 1={TXIN_NONWIT_WU + w_sig1}, actual stateless={TXIN_NONWIT_WU + w_stateless})\n")

    # Scenario 1: drain_to(spk_ext) sweeps stripped External self-recipient to spk_ext
    bump1_kwu = 7 * 250  # 1750 sat/kwu >= 1257 + 250
    assert bump1_kwu >= tx1_rate_kwu + 250
    skel1 = ceil_mul_rate(bump1_kwu, TX_HEADER_SEGWIT_WU + P2MR_OUT_WU)
    in_loc1 = ceil_mul_rate(bump1_kwu, TXIN_SEGWIT_BASE_WU + local_est_sat)
    in_for1 = ceil_mul_rate(bump1_kwu, TXIN_SEGWIT_BASE_WU + foreign_est_sat)
    chg1 = ceil_mul_rate(bump1_kwu, P2MR_OUT_WU)
    rem1 = tx1_in_total - in_loc1 - in_for1 - (87_500 + skel1)
    drain1 = rem1 - chg1
    fee1 = tx1_in_total - 87_500 - drain1
    print("Scenario 1: drain_to(spk_ext) at 7 sat/vB")
    print(f"  Stripped (spk_self, 10000) -> outputs=[(spk_ext, 87500), (spk_ext, {drain1})], "
          f"spk_self=0 sat, spk_ext={87500 + drain1} sat, fee={fee1} sat")
    for name, fsig in [("foreign ctr 1 (+16B)", 564), ("foreign stateless (+5229B)", 5777)]:
        wu = TX_HEADER_SEGWIT_WU + (TXIN_NONWIT_WU + w_sig1) + (TXIN_NONWIT_WU + shrincs_witness_len(fsig)) + 2 * P2MR_OUT_WU
        vb = math.ceil(wu / 4)
        rate = fee1 / vb
        r4_1000 = tx1_fee + vb
        print(f"  {name}: actual={wu} WU ({vb} vB), rate={rate:.3f} sat/vB "
              f"(vs tx1 {tx1_rate_vb:.3f}: {'PASS' if rate > tx1_rate_vb else 'FAIL'}), "
              f"Rule4@1000 needs {r4_1000} ({'PASS' if fee1 >= r4_1000 else 'FAIL'})")

    # Scenario 2: Excess::NoChange destroys 1,800-sat External self-recipient & shrinks outputs 2 -> 1
    bump2_kwu = 8 * 250  # 2000 sat/kwu
    skel2 = ceil_mul_rate(bump2_kwu, TX_HEADER_SEGWIT_WU + P2MR_OUT_WU)
    in_loc2 = ceil_mul_rate(bump2_kwu, TXIN_SEGWIT_BASE_WU + local_est_sat)
    in_for2 = ceil_mul_rate(bump2_kwu, TXIN_SEGWIT_BASE_WU + foreign_est_sat)
    chg2 = ceil_mul_rate(bump2_kwu, P2MR_OUT_WU)
    rem2 = tx1_in_total - in_loc2 - in_for2 - (95_700 + skel2)
    drain2 = rem2 - chg2
    assert drain2 < P2MR_DUST
    fee2 = tx1_in_total - 95_700  # 4300 sat
    print("\nScenario 2: Excess::NoChange (1800-sat External self-output) at 8 sat/vB")
    print(f"  Stripped (spk_self, 1800) -> drain_val={drain2} < {P2MR_DUST} dust -> "
          f"outputs=[(spk_ext, 95700)] (vout len 2 -> 1), fee={fee2} sat")
    for name, fsig in [("foreign ctr 1 (+16B)", 564), ("foreign stateless (+5229B)", 5777)]:
        wu = TX_HEADER_SEGWIT_WU + (TXIN_NONWIT_WU + w_sig1) + (TXIN_NONWIT_WU + shrincs_witness_len(fsig)) + 1 * P2MR_OUT_WU
        vb = math.ceil(wu / 4)
        rate = fee2 / vb
        print(f"  {name}: actual={wu} WU ({vb} vB), rate={rate:.3f} sat/vB "
              f"(vs tx1 {tx1_rate_vb:.3f}: {'PASS' if rate > tx1_rate_vb else 'FAIL'})")

    # Scenario 3: 3-output shuffled tx (15k auto-change before 50k explicit self-recipient, prob 1/2)
    tx1_s3_wu = TX_HEADER_SEGWIT_WU + tx1_w_local + tx1_w_foreign + 3 * P2MR_OUT_WU  # 2160 WU
    tx1_s3_vb = math.ceil(tx1_s3_wu / 4)  # 540 vB
    tx1_s3_fee = 3_000
    tx1_s3_rate_kwu = (tx1_s3_fee * 1000) // tx1_s3_wu  # 1388 sat/kwu
    tx1_s3_rate_vb = tx1_s3_fee / tx1_s3_vb  # 5.556 sat/vB
    bump3_kwu = 7 * 250  # 1750 sat/kwu >= 1388 + 250
    assert bump3_kwu >= tx1_s3_rate_kwu + 250
    skel3 = ceil_mul_rate(bump3_kwu, TX_HEADER_SEGWIT_WU + 2 * P2MR_OUT_WU)
    in_loc3 = ceil_mul_rate(bump3_kwu, TXIN_SEGWIT_BASE_WU + local_est_sat)
    in_for3 = ceil_mul_rate(bump3_kwu, TXIN_SEGWIT_BASE_WU + foreign_est_sat)
    chg3 = ceil_mul_rate(bump3_kwu, P2MR_OUT_WU)
    rem3 = tx1_in_total - in_loc3 - in_for3 - (15_000 + 32_000 + skel3)
    new_chg3 = rem3 - chg3
    fee3 = tx1_in_total - 15_000 - 32_000 - new_chg3
    print("\nScenario 3: 3-output shuffled tx (15000 change, 32000 ext, 50000 self) at 7 sat/vB")
    print(f"  tx1={tx1_s3_wu} WU ({tx1_s3_vb} vB), fee={tx1_s3_fee} sat ({tx1_s3_rate_vb:.3f} sat/vB)")
    print(f"  Stripped explicit 50000 -> kept 15000 fixed, new change={new_chg3} sat, fee={fee3} sat")
    for name, fsig in [("foreign ctr 1 (+16B)", 564), ("foreign stateless (+5229B)", 5777)]:
        wu = TX_HEADER_SEGWIT_WU + (TXIN_NONWIT_WU + w_sig1) + (TXIN_NONWIT_WU + shrincs_witness_len(fsig)) + 3 * P2MR_OUT_WU
        vb = math.ceil(wu / 4)
        rate = fee3 / vb
        print(f"  {name}: actual={wu} WU ({vb} vB), rate={rate:.3f} sat/vB "
              f"(vs tx1 {tx1_s3_rate_vb:.3f}: {'PASS' if rate > tx1_s3_rate_vb else 'FAIL'})")

    # Scenario 4: High-feerate unbalanced +16B leaf growth at minimum +1 sat/vB bump
    base_vb = 210
    t1_fee = base_vb * tx1_vsize
    t1_rate_kwu = (t1_fee * 1000) // tx1_wu
    req_kwu = t1_rate_kwu + 250
    t2_fee = (
        ceil_mul_rate(req_kwu, TX_HEADER_SEGWIT_WU + P2MR_OUT_WU)
        + ceil_mul_rate(req_kwu, TXIN_SEGWIT_BASE_WU + local_est_sat)
        + ceil_mul_rate(req_kwu, TXIN_SEGWIT_BASE_WU + foreign_est_sat)
        + ceil_mul_rate(req_kwu, P2MR_OUT_WU)
    )
    act_wu_u1 = TX_HEADER_SEGWIT_WU + 2 * (TXIN_NONWIT_WU + w_sig1) + 2 * P2MR_OUT_WU  # 2020 WU
    print(f"\nScenario 4: High-feerate ({base_vb} sat/vB) minimum +1 sat/vB bump with foreign ctr 1 (+16B)")
    print(f"  tx1 rate={t1_fee * 1000 / tx1_wu:.2f} sat/kwu, bumped fee={t2_fee} sat, "
          f"actual ({act_wu_u1} WU) rate={t2_fee * 1000 / act_wu_u1:.2f} sat/kwu -> "
          f"{'FAIL (feerate <= original)' if t2_fee / act_wu_u1 <= t1_fee / tx1_wu else 'PASS'}")


if __name__ == "__main__":
    run_models()
