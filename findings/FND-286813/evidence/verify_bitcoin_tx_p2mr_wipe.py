#!/usr/bin/env python3
"""Standalone pure-stdlib state-machine witness for bitcoin-tx sign= (MutateTxSign) on P2MR inputs.

Models shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node):
  - src/bitcoin-tx.cpp (blob 59863fc8aa7495991e5d8103a5736b1b3b6be6af): MutateTxSign (L578-695),
    OutputTx (L763-771), CommandLineRawTx (L789-855)
  - src/script/sign.cpp (blob defaf4c9c3bc2d2e78ba837cfd02c62e4cea8685): MutableTransactionSignatureCreator
    4-arg constructor (L40-43), ComputeSchnorrSignatureHash (L85-86), SignStep (L644-660),
    ProduceSignature (L747-819), DataFromTransaction (L855-869), UpdateInput (L920-924)
  - src/policy/policy.h (blob a852f6290f7189660cb31a3e8ad2690700d4e897): MANDATORY_SCRIPT_VERIFY_FLAGS
    (L104-110), STANDARD_SCRIPT_VERIFY_FLAGS (L118-131), P2MR_SCRIPT_VERIFY_FLAGS (L143)
  - src/script/interpreter.cpp (blob 2f3989308d270872db9e1c869b9084d232eb8925): VerifyWitnessProgram
    (L2242, L2300-2302), VerifyScript (L2309-2355)
  - src/script/solver.cpp (blob 2fa9f5d7dc0cdf23cebe77a416159173ddc718ef): Solver (L157-182)

Usage: python3 -I verify_bitcoin_tx_p2mr_wipe.py
Requires only the Python 3 standard library; performs zero network or filesystem reads.
"""

SIGHASH_ALL = 0x01
SIGHASH_SINGLE = 0x03
SIGHASH_ANYONECANPAY = 0x80
MAX_MONEY = 21_000_000 * 100_000_000


def solver_classify(spk: bytes) -> str:
    """Models Solver(scriptPubKey, vSolutions) in src/script/solver.cpp:157-182."""
    if 4 <= len(spk) <= 42 and (spk[0] == 0x00 or 0x51 <= spk[0] <= 0x60) and spk[1] + 2 == len(spk):
        witver = 0 if spk[0] == 0x00 else spk[0] - 0x50
        prog = spk[2:]
        if witver == 0 and len(prog) == 20:
            return "WITNESS_V0_KEYHASH"
        if witver == 0 and len(prog) == 32:
            return "WITNESS_V0_SCRIPTHASH"
        if witver == 1 and len(prog) == 32:
            return "WITNESS_V1_TAPROOT"
        if witver == 2 and len(prog) == 32:
            return "WITNESS_V2_P2MR"
        if witver != 0:
            return "WITNESS_UNKNOWN"
    return "NONSTANDARD"


def cast_to_bool(v: bytes) -> bool:
    """Models CastToBool in src/script/interpreter.cpp:48-60."""
    for i, b in enumerate(v):
        if b != 0:
            if i == len(v) - 1 and b == 0x80:
                return False
            return True
    return False


def verify_script_standard_no_txdata(
    script_sig: bytes,
    spk: bytes,
    witness: list[bytes],
    leaf_checks_sig: bool,
) -> tuple[bool, str]:
    """Models VerifyScript(..., STANDARD_SCRIPT_VERIFY_FLAGS, extractor_checker) in DataFromTransaction.

    At d8b78453361927175ce9c3c4465bd9294659f26a, STANDARD_SCRIPT_VERIFY_FLAGS (src/policy/policy.h:118-131)
    includes SCRIPT_VERIFY_WITNESS, SCRIPT_VERIFY_TAPROOT, and
    SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM, and omits SCRIPT_VERIFY_P2MR.
    DataFromTransaction (src/script/sign.cpp:864) constructs the 4-argument
    MutableTransactionSignatureChecker with txdata == nullptr and MissingDataBehavior::FAIL.
    """
    t = solver_classify(spk)
    prog = spk[2:]
    if script_sig:
        return False, "SCRIPT_ERR_WITNESS_MALLEATED"
    if not cast_to_bool(prog):
        return False, "SCRIPT_ERR_EVAL_FALSE"
    if t == "WITNESS_V2_P2MR":
        # VerifyWitnessProgram (src/script/interpreter.cpp:2242) requires (flags & SCRIPT_VERIFY_P2MR);
        # without it, execution falls through to L2300-2302 for every native P2MR witness, even signature-free leaves.
        return False, "SCRIPT_ERR_DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM"
    if t == "WITNESS_V1_TAPROOT":
        if not witness:
            return False, "SCRIPT_ERR_WITNESS_PROGRAM_WITNESS_EMPTY"
        if leaf_checks_sig:
            # CheckSchnorrSignature returns HandleMissingData(FAIL) == false when txdata == nullptr.
            return False, "MISSING_TXDATA_FAIL"
        return True, "SCRIPT_ERR_OK"
    if t == "WITNESS_V0_KEYHASH":
        if len(witness) == 2 and witness[0] == b"valid_ecdsa_sig":
            return True, "SCRIPT_ERR_OK"
        return False, "SCRIPT_ERR_WITNESS_PROGRAM_WITNESS_EMPTY"
    return False, "SCRIPT_ERR_DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM"


def data_from_transaction(txin: dict, coin_out: dict) -> dict:
    """Models DataFromTransaction in src/script/sign.cpp:855-918."""
    sigdata = {
        "complete": False,
        "witness": False,
        "scriptSig": txin["scriptSig"],
        "scriptWitness": list(txin["scriptWitness"]),
    }
    ok, _ = verify_script_standard_no_txdata(
        sigdata["scriptSig"],
        coin_out["scriptPubKey"],
        sigdata["scriptWitness"],
        txin.get("leaf_checks_sig", True),
    )
    if ok:
        sigdata["complete"] = True
    return sigdata


def sign_step(spk: bytes) -> tuple[bool, list[bytes], str]:
    """Models SignStep in src/script/sign.cpp:644-725 when called from MutateTxSign (4-arg creator, m_txdata=nullptr)."""
    which_type = solver_classify(spk)
    if which_type in ("NONSTANDARD", "NULL_DATA", "WITNESS_UNKNOWN", "WITNESS_V2_P2MR"):
        # src/script/sign.cpp:658-660: case TxoutType::WITNESS_V2_P2MR: return false;
        return False, [], which_type
    if which_type == "WITNESS_V0_KEYHASH":
        return True, [spk[2:]], which_type
    if which_type == "WITNESS_V1_TAPROOT":
        # MutateTxSign (src/bitcoin-tx.cpp:685) passes 4-arg MutableTransactionSignatureCreator (m_txdata=nullptr),
        # so ComputeSchnorrSignatureHash (src/script/sign.cpp:85-86) returns std::nullopt and SignTaproot returns false.
        return False, [], which_type
    return False, [], which_type


def produce_signature(has_key: bool, from_pubkey: bytes, sigdata: dict) -> bool:
    """Models ProduceSignature in src/script/sign.cpp:747-819."""
    if sigdata["complete"]:
        return True
    solved, result, which_type = sign_step(from_pubkey)
    p2sh = False
    if solved and which_type == "WITNESS_V0_KEYHASH":
        solved = has_key
        result = [b"valid_ecdsa_sig", b"compressed_pubkey"] if has_key else []
        sigdata["scriptWitness"] = list(result)
        sigdata["witness"] = True
        result = []
    elif which_type == "WITNESS_V1_TAPROOT" and not p2sh:
        # src/script/sign.cpp:800-805: sets sigdata.witness = true unconditionally even when solved == false.
        sigdata["witness"] = True
        if solved:
            sigdata["scriptWitness"] = list(result)
        result = []
    elif solved and which_type == "WITNESS_UNKNOWN":
        sigdata["witness"] = True

    # src/script/sign.cpp:810: clears pre-existing witness whenever sigdata.witness remained false.
    if not sigdata["witness"]:
        sigdata["scriptWitness"] = []
    sigdata["scriptSig"] = b"" if not result else b"pushed"
    sigdata["complete"] = bool(solved)
    return sigdata["complete"]


def mutate_tx_sign(
    vin: list[dict],
    vout_count: int,
    prevtxs: dict[int, dict],
    keys: set[int],
    sighash_type: int = SIGHASH_ALL,
) -> tuple[int, list[dict], str]:
    """Models CommandLineRawTx + MutateTxSign in src/bitcoin-tx.cpp:578-695, 789-855.

    Returns (exit_code, resulting_vin, stderr_error).
    """
    merged_vin = [{**inp, "scriptWitness": list(inp["scriptWitness"])} for inp in vin]
    f_hash_single = (sighash_type & ~SIGHASH_ANYONECANPAY) == SIGHASH_SINGLE

    try:
        for i, txin in enumerate(merged_vin):
            if i not in prevtxs:
                # src/bitcoin-tx.cpp:677-679: coin.IsSpent() -> continue
                continue
            prev_pubkey = prevtxs[i]["scriptPubKey"]
            amount = prevtxs[i].get("amount", MAX_MONEY)  # L646-649

            sigdata = data_from_transaction(txin, {"scriptPubKey": prev_pubkey, "nValue": amount})
            if not f_hash_single or (i < vout_count):
                produce_signature(i in keys, prev_pubkey, sigdata)

            # src/bitcoin-tx.cpp:687-689: Missing amount check runs AFTER ProduceSignature
            if amount == MAX_MONEY and len(sigdata["scriptWitness"]) > 0:
                raise RuntimeError(f"Missing amount for CTxOut with scriptPubKey={prev_pubkey.hex()}")

            # src/bitcoin-tx.cpp:691: UpdateInput(txin, sigdata)
            txin["scriptSig"] = sigdata["scriptSig"]
            txin["scriptWitness"] = list(sigdata["scriptWitness"])
    except RuntimeError as exc:
        return 1, vin, f"error: {exc}"

    return 0, merged_vin, ""


def main() -> None:
    p2mr_spk = b"\x52\x20" + (b"\x11" * 32)    # OP_2 <32-byte Merkle root>
    p2tr_spk = b"\x51\x20" + (b"\x22" * 32)    # OP_1 <32-byte Taproot output key>
    p2wpkh_spk = b"\x00\x14" + (b"\x33" * 20)  # OP_0 <20-byte keyhash>

    p2mr_0xc2_wit = [b"\xaa" * 549, b"\x31" + (b"\xbb" * 49) + b"\xac", b"\xc3" + (b"\xcc" * 32)]
    p2mr_hashlock_wit = [b"preimage", b"\xa8\x20" + (b"\xee" * 32) + b"\x87", b"\xc3" + (b"\xcc" * 32)]
    p2tr_keypath_wit = [b"\xdd" * 64]
    p2tr_hashlock_wit = [b"preimage", b"\xa8\x20" + (b"\xee" * 32) + b"\x87", b"\xc1" + (b"\xff" * 32)]

    # 1. Pre-signed P2MR (signature-checking 0xc2 leaf) + unsigned P2WPKH, amount present:
    rc, out_vin, err = mutate_tx_sign(
        vin=[
            {"scriptSig": b"", "scriptWitness": p2mr_0xc2_wit, "leaf_checks_sig": True},
            {"scriptSig": b"", "scriptWitness": [], "leaf_checks_sig": True},
        ],
        vout_count=1,
        prevtxs={
            0: {"scriptPubKey": p2mr_spk, "amount": 100_000},
            1: {"scriptPubKey": p2wpkh_spk, "amount": 50_000},
        },
        keys={1},
    )
    assert rc == 0 and err == ""
    assert out_vin[0]["scriptWitness"] == []
    assert out_vin[1]["scriptWitness"] == [b"valid_ecdsa_sig", b"compressed_pubkey"]
    print("PASS 1: pre-signed 0xc2 P2MR input (amount given) -> witness wiped to [], exit_code=0, stderr=''")

    # 2. Pre-signed P2MR (signature-free hashlock leaf) + unsigned P2WPKH, amount present:
    rc, out_vin, err = mutate_tx_sign(
        vin=[
            {"scriptSig": b"", "scriptWitness": p2mr_hashlock_wit, "leaf_checks_sig": False},
            {"scriptSig": b"", "scriptWitness": [], "leaf_checks_sig": True},
        ],
        vout_count=1,
        prevtxs={
            0: {"scriptPubKey": p2mr_spk, "amount": 100_000},
            1: {"scriptPubKey": p2wpkh_spk, "amount": 50_000},
        },
        keys={1},
    )
    assert rc == 0 and err == "" and out_vin[0]["scriptWitness"] == []
    print("PASS 2: pre-signed signature-free P2MR input (amount given) -> ALSO wiped to [], exit_code=0")

    # 3. Pre-signed P2MR input with amount OMITTED in prevtxs -> Missing amount check bypassed!
    rc, out_vin, err = mutate_tx_sign(
        vin=[
            {"scriptSig": b"", "scriptWitness": p2mr_0xc2_wit, "leaf_checks_sig": True},
            {"scriptSig": b"", "scriptWitness": [], "leaf_checks_sig": True},
        ],
        vout_count=1,
        prevtxs={
            0: {"scriptPubKey": p2mr_spk},
            1: {"scriptPubKey": p2wpkh_spk, "amount": 50_000},
        },
        keys={1},
    )
    assert rc == 0 and err == "" and out_vin[0]["scriptWitness"] == []
    print("PASS 3: pre-signed P2MR input (amount omitted) -> Missing amount guard bypassed, witness=[], exit_code=0")

    # 4. Matched Controls: pre-signed Taproot (both key-path and signature-free script-path):
    for label, wit, checks_sig in [
        ("Taproot key-path", p2tr_keypath_wit, True),
        ("Taproot signature-free script-path", p2tr_hashlock_wit, False),
    ]:
        rc_ok, out_ok, err_ok = mutate_tx_sign(
            vin=[
                {"scriptSig": b"", "scriptWitness": wit, "leaf_checks_sig": checks_sig},
                {"scriptSig": b"", "scriptWitness": [], "leaf_checks_sig": True},
            ],
            vout_count=1,
            prevtxs={
                0: {"scriptPubKey": p2tr_spk, "amount": 100_000},
                1: {"scriptPubKey": p2wpkh_spk, "amount": 50_000},
            },
            keys={1},
        )
        assert rc_ok == 0 and err_ok == "" and out_ok[0]["scriptWitness"] == wit
        rc_no_amt, _, err_no_amt = mutate_tx_sign(
            vin=[
                {"scriptSig": b"", "scriptWitness": wit, "leaf_checks_sig": checks_sig},
                {"scriptSig": b"", "scriptWitness": [], "leaf_checks_sig": True},
            ],
            vout_count=1,
            prevtxs={
                0: {"scriptPubKey": p2tr_spk},
                1: {"scriptPubKey": p2wpkh_spk, "amount": 50_000},
            },
            keys={1},
        )
        assert rc_no_amt == 1 and "Missing amount for CTxOut" in err_no_amt
        print(f"PASS 4 ({label} control): witness preserved with amount; Missing amount raised (exit_code=1) without amount")

    # 5. Exact boundary exceptions where P2MR witness is NOT cleared:
    # 5a: P2MR prevout omitted from prevtxs -> coin.IsSpent() -> continue (L677-679)
    rc_5a, out_5a, _ = mutate_tx_sign(
        vin=[
            {"scriptSig": b"", "scriptWitness": p2mr_0xc2_wit, "leaf_checks_sig": True},
            {"scriptSig": b"", "scriptWitness": [], "leaf_checks_sig": True},
        ],
        vout_count=1,
        prevtxs={1: {"scriptPubKey": p2wpkh_spk, "amount": 50_000}},
        keys={1},
    )
    assert rc_5a == 0 and out_5a[0]["scriptWitness"] == p2mr_0xc2_wit
    # 5b: SIGHASH_SINGLE with i >= vout_count -> ProduceSignature skipped (L684) -> witness kept
    rc_5b, out_5b, _ = mutate_tx_sign(
        vin=[
            {"scriptSig": b"", "scriptWitness": [], "leaf_checks_sig": True},
            {"scriptSig": b"", "scriptWitness": p2mr_0xc2_wit, "leaf_checks_sig": True},
        ],
        vout_count=1,
        prevtxs={
            0: {"scriptPubKey": p2wpkh_spk, "amount": 50_000},
            1: {"scriptPubKey": p2mr_spk, "amount": 100_000},
        },
        keys={0},
        sighash_type=SIGHASH_SINGLE,
    )
    assert rc_5b == 0 and out_5b[1]["scriptWitness"] == p2mr_0xc2_wit
    print("PASS 5: boundary exceptions (omitted prevtxs entry; SIGHASH_SINGLE with i >= vout.size()) verified")


if __name__ == "__main__":
    main()
