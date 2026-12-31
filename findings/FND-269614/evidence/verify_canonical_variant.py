#!/usr/bin/env python3
"""Standalone stdlib witness for CWalletTx::RecomputeCanonical() post-Tripwire P2MR recovery.

Models exact BIP 141 serialization, GetTransactionWeight, GetVirtualTransactionSize,
MaySpendP2MREccLeaf (src/script/p2mr.cpp:45-58), CWalletTx::Update + RecomputeCanonical
(src/wallet/transaction.cpp:55-108), and feebumper::CheckFeeRate / EstimateFeeRate
(src/wallet/feebumper.cpp:62-145, 180-231, 281-319; WALLET_INCREMENTAL_RELAY_FEE = 5000,
DEFAULT_INCREMENTAL_RELAY_FEE = 100) at shrincsnet/bitcoin-dev commit
d8b78453361927175ce9c3c4465bd9294659f26a.
"""

import hashlib
import math
import struct


def dsha256(data: bytes) -> bytes:
    return hashlib.sha256(hashlib.sha256(data).digest()).digest()


def compact_size(n: int) -> bytes:
    if n < 253:
        return struct.pack("<B", n)
    if n <= 0xFFFF:
        return b"\xfd" + struct.pack("<H", n)
    if n <= 0xFFFFFFFF:
        return b"\xfe" + struct.pack("<I", n)
    return b"\xff" + struct.pack("<Q", n)


def push_script_data(data: bytes) -> bytes:
    n = len(data)
    if n < 0x4C:
        return bytes([n]) + data
    if n <= 0xFF:
        return b"\x4c" + bytes([n]) + data
    return b"\x4d" + struct.pack("<H", n) + data


def serialize_tx(vin_prevouts, vout_spks, witnesses=None) -> bytes:
    out = [struct.pack("<i", 2), compact_size(len(vin_prevouts))]
    has_wit = witnesses is not None and any(len(w) > 0 for w in witnesses)
    if has_wit:
        out = [struct.pack("<i", 2), b"\x00\x01", compact_size(len(vin_prevouts))]
    for txid_le, vout_n, seq in vin_prevouts:
        out.append(txid_le + struct.pack("<I", vout_n) + b"\x00" + struct.pack("<I", seq))
    out.append(compact_size(len(vout_spks)))
    for amount, spk in vout_spks:
        out.append(struct.pack("<q", amount) + compact_size(len(spk)) + spk)
    if has_wit:
        for stack in witnesses:
            out.append(compact_size(len(stack)))
            for item in stack:
                out.append(compact_size(len(item)) + item)
    out.append(struct.pack("<I", 0))
    return b"".join(out)


def tx_hashes_and_weight(vin_prevouts, vout_spks, witnesses):
    no_wit = serialize_tx(vin_prevouts, vout_spks, None)
    with_wit = serialize_tx(vin_prevouts, vout_spks, witnesses)
    txid_hex = dsha256(no_wit)[::-1].hex()
    wtxid_hex = dsha256(with_wit)[::-1].hex()
    weight = len(no_wit) * 3 + len(with_wit)
    vsize = (weight + 3) // 4
    return txid_hex, wtxid_hex, weight, vsize


def may_spend_p2mr_ecc_leaf(witnesses) -> bool:
    """Exact port of MaySpendP2MREccLeaf (src/script/p2mr.cpp:45-58)."""
    for stack in witnesses:
        s = list(stack)
        if len(s) >= 3 and len(s[-1]) > 0 and s[-1][0] == 0x50:
            s = s[:-1]
        if len(s) < 2:
            continue
        control = s[-1]
        if len(control) % 32 != 1:
            continue
        if (control[0] & 0xFE) == 0xC4:
            return True
    return False


def cfee_rate_from_fee_size(n_satoshis: int, n_bytes: int) -> int:
    """Exact port of CFeeRate(CAmount, uint32_t) (src/policy/feerate.cpp:13-22)."""
    return int(n_satoshis * 1000 // n_bytes)


def cfee_rate_get_fee(sat_per_kvb: int, n_bytes: int) -> int:
    """Exact port of CFeeRate::GetFee(uint32_t) ceil-div (src/policy/feerate.cpp:24-41)."""
    if sat_per_kvb >= 0:
        return (sat_per_kvb * n_bytes + 999) // 1000
    return -((-sat_per_kvb * n_bytes + 999) // 1000)


class CWalletTxModel:
    """Exact port of CWalletTx::Update + RecomputeCanonical (src/wallet/transaction.cpp:55-108)."""

    def __init__(self, wtxid: str, weight: int, witnesses, state: tuple):
        self.m_txs = {wtxid: (weight, witnesses)}
        self.m_canonical_wtxid = wtxid
        self.m_state = state  # (variant_index, payload)

    def recompute_canonical(self):
        # std::ranges::min_element over std::map<Wtxid, CTransactionRef> ordered by Wtxid key
        best_wtxid = None
        best_key = None
        for wtxid in sorted(self.m_txs.keys()):
            weight, witnesses = self.m_txs[wtxid]
            has_witness = any(len(s) > 0 for s in witnesses)
            cand_key = (not has_witness, weight)
            if best_key is None or cand_key < best_key:
                best_key = cand_key
                best_wtxid = wtxid
        self.m_canonical_wtxid = best_wtxid

    def update(self, wtxid: str, weight: int, witnesses, new_state: tuple):
        self.m_txs.setdefault(wtxid, (weight, witnesses))
        if new_state[0] != self.m_state[0]:
            self.m_state = new_state
            if self.m_state[0] == 0:  # TxStateConfirmed
                self.m_canonical_wtxid = wtxid
        else:
            assert self.m_state == new_state, "FND-032380 same-variant-index assert"
        if self.m_state[0] != 0:  # !isConfirmed()
            self.recompute_canonical()


def main():
    OP_CHECKSIG = b"\xac"
    vin = [
        (b"\xaa" * 32, 0, 0xFFFFFFFD),  # CWallet P2WPKH input
        (b"\xbb" * 32, 1, 0xFFFFFFFD),  # Dual-leaf P2MR input (0xc4 ECC + 0xc2 PQC backup)
    ]
    vout = [
        (90_000, b"\x00\x14" + b"\x22" * 20),
        (58_000, b"\x00\x14" + b"\x33" * 20),
    ]
    old_fee = 2_000  # 150,000 - 148,000 = 2,000 sat
    wpkh_wit = [b"\x30" + b"\x44" * 70, b"\x02" + b"\x55" * 32]
    ctrl_ecc = bytes([0xC4 | 1]) + b"\x77" * 32  # 33-byte depth-1 0xc4 control block
    ctrl_pqc = bytes([0xC2 | 1]) + b"\x88" * 32  # 33-byte depth-1 0xc2 control block

    pairs = [
        # (name, ecc_key_len, ecc_sig_len, pqc_key_len, pqc_sig_len)
        ("0xc4_66B -> 0xc2_0x01_stateful_d1", 66, 132, 49, 549),
        ("0xc4_66B -> 0xc2_0x01_stateless", 66, 132, 49, 5778),
        ("0xc4_66B -> 0xc2_0x03_stateful_d1", 66, 132, 115, 681),
        ("0xc4_66B -> 0xc2_0x03_stateless", 66, 132, 115, 5910),
        ("0xc4_98B -> 0xc2_0x07_stateful_d1", 98, 196, 147, 745),
        ("0xc4_98B -> 0xc2_0x07_stateless", 98, 196, 147, 5974),
    ]

    WALLET_INC_FEE = 5000   # src/wallet/wallet.h:124 (5.0 sat/vB)
    NODE_INC_FEE = 100      # src/policy/policy.h:48  (0.1 sat/vB)

    for label, ecc_klen, ecc_slen, pqc_klen, pqc_slen in pairs:
        ecc_script = push_script_data(b"\x01" * ecc_klen) + OP_CHECKSIG
        pqc_script = push_script_data(b"\x03" * pqc_klen) + OP_CHECKSIG
        wit_ecc = [wpkh_wit, [b"\x99" * ecc_slen, ecc_script, ctrl_ecc]]
        wit_pqc = [wpkh_wit, [b"\xaa" * pqc_slen, pqc_script, ctrl_pqc]]

        txid_e, wtxid_e, w_ecc, vs_ecc = tx_hashes_and_weight(vin, vout, wit_ecc)
        txid_p, wtxid_p, w_pqc, vs_pqc = tx_hashes_and_weight(vin, vout, wit_pqc)
        assert txid_e == txid_p and wtxid_e != wtxid_p
        assert may_spend_p2mr_ecc_leaf(wit_ecc) is True
        assert may_spend_p2mr_ecc_leaf(wit_pqc) is False

        for manual_abandon in (False, True):
            # TxState variant indices: 0=Confirmed, 1=InMempool, 2=BlockConflicted, 3=Inactive
            wtx = CWalletTxModel(wtxid_e, w_ecc, wit_ecc, (1, None))
            # Tripwire ConnectTip CONFLICT eviction -> TxStateInactive{abandoned=false}
            wtx.update(wtxid_e, w_ecc, wit_ecc, (3, False))
            if manual_abandon:
                wtx.m_state = (3, True)  # CWallet::AbandonTransaction
            # Same-txid 0xc2 PQC backup spend enters mempool -> TxStateInMempool
            wtx.update(wtxid_p, w_pqc, wit_pqc, (1, None))

            # 1) Canonical variant stays pinned to dead 0xc4 witness:
            assert wtx.m_canonical_wtxid == wtxid_e
            _, canon_wit = wtx.m_txs[wtx.m_canonical_wtxid]
            assert may_spend_p2mr_ecc_leaf(canon_wit) is True

        # 2) psbtbumpfee failure bands at default settings (NODE_INC_FEE = 100 sat/kvB):
        min_check_fee = old_fee + cfee_rate_get_fee(NODE_INC_FEE, vs_ecc)
        min_rbf_rule4_fee = old_fee + cfee_rate_get_fee(NODE_INC_FEE, vs_pqc)
        assert min_check_fee < min_rbf_rule4_fee

        # Band 1 witness: a valid explicit bump feerate above T_pqc's feerate + 0.1 sat/vB rejected by CheckFeeRate
        valid_bump_kvb = cfee_rate_from_fee_size(old_fee, vs_pqc) + NODE_INC_FEE + 500  # +0.6 sat/vB above T_pqc
        band1_fee = cfee_rate_get_fee(valid_bump_kvb, vs_ecc)
        assert band1_fee < min_check_fee, "Valid bump above T_pqc feerate rejected by CheckFeeRate"

        # Band 2 witness: explicit feerate passing CheckFeeRate yet rejected by mempool BIP 125 Rule 4 after 0xc2 signing
        band2_kvb = math.ceil(min_check_fee * 1000 / vs_ecc)
        band2_fee = cfee_rate_get_fee(band2_kvb, vs_ecc)
        assert min_check_fee <= band2_fee < min_rbf_rule4_fee, "Passes CheckFeeRate but fails BIP 125 Rule 4"

        # Band 3 witness: automatic EstimateFeeRate (feebumper.cpp:125-138) under-bumps actual 0xc2 feerate
        est_kvb = cfee_rate_from_fee_size(old_fee, vs_ecc) + 1 + WALLET_INC_FEE
        auto_fee = cfee_rate_get_fee(est_kvb, vs_ecc)
        actual_bump_svb = (auto_fee - old_fee) / vs_pqc

        print(
            f"{label}: ecc=({w_ecc} WU, {vs_ecc} vB) pqc=({w_pqc} WU, {vs_pqc} vB, +{w_pqc - w_ecc} WU) | "
            f"canonical=0xc4 | CheckFeeRate_min={min_check_fee} < Rule4_min={min_rbf_rule4_fee} "
            f"(Band2_trap={band2_kvb} sat/kvB -> {band2_fee} sat) | "
            f"auto_bump=+{actual_bump_svb:.3f} sat/vB (vs +5.001 sat/vB target)"
        )

    print("PASS: All 6 P2MR (0xc4 -> 0xc2) witness-recovery invariants and psbtbumpfee failure bands verified.")


if __name__ == "__main__":
    main()
