#!/usr/bin/env python3
"""Construct the missing depth-0 (single-leaf) P2MR test vectors and scan the
pinned p2mr_script_vectors.json for control-block coverage.

Modelled on the vector style of shrincsnet/bitcoin-dev @ d8b78453
(PIN-R4-net-node, first party, MIT). No node code is executed; the tapleaf
hash and the transaction serialisation are computed here from BIP 341 rules.
"""
import json
import hashlib

VECTORS = "p2mr_script_vectors.json"
ERR_CONTROL_BIT = "The lowest bit of the first byte of a P2MR control block must be set"
NONSTD_DEPTH_ZERO = "P2MR script trees of a single leaf are reserved for soft-fork upgrades"


def sha(b):
    return hashlib.sha256(b).digest()


def compact_size(n):
    if n < 253:
        return bytes([n])
    if n <= 0xffff:
        return b"\xfd" + n.to_bytes(2, "little")
    if n <= 0xffffffff:
        return b"\xfe" + n.to_bytes(4, "little")
    return b"\xff" + n.to_bytes(8, "little")


def read_cs(b, i):
    n = b[i]
    i += 1
    if n < 253:
        return n, i
    if n == 253:
        return int.from_bytes(b[i:i + 2], "little"), i + 2
    if n == 254:
        return int.from_bytes(b[i:i + 4], "little"), i + 4
    return int.from_bytes(b[i:i + 8], "little"), i + 8


def tapleaf_hash(leaf_version, script):
    """BIP 341: SHA256(SHA256(tag) || SHA256(tag) || leaf_version || cs(len) || script)."""
    tag = sha(b"TapLeaf")
    return sha(tag + tag + bytes([leaf_version]) + compact_size(len(script)) + script)


def p2mr_program(leaf_version, script):
    """A single-leaf tree has no branch: the program is the tapleaf hash itself."""
    return tapleaf_hash(leaf_version, script)


def parse_tx(txhex):
    b = bytes.fromhex(txhex)
    i = 0
    ver = b[i:i + 4]; i += 4
    segwit = b[i] == 0 and b[i + 1] != 0
    if segwit:
        i += 2
    nin, i = read_cs(b, i)
    inputs = []
    for _ in range(nin):
        i += 32 + 4
        sl, i = read_cs(b, i)
        i += sl + 4
        inputs.append(sl)
    nout, i = read_cs(b, i)
    for _ in range(nout):
        i += 8
        sl, i = read_cs(b, i)
        i += sl
    wit = None
    if segwit:
        wit = []
        for _ in range(nin):
            k, i = read_cs(b, i)
            stack = []
            for _ in range(k):
                l, i = read_cs(b, i)
                stack.append(b[i:i + l]); i += l
            wit.append(stack)
    locktime = b[i:i + 4]; i += 4
    assert i == len(b), (i, len(b))
    return segwit, nin, nout, wit, inputs


def build_tx(prevout_txid, prevout_vout, prevout_value, out_value, out_spk, witness):
    """Minimal segwit spend: one input, one output, empty scriptSig."""
    def cs(n):
        return compact_size(n)
    t = b""
    t += (2).to_bytes(4, "little")          # nVersion
    t += b"\x00\x01"                         # marker, flag
    t += cs(1)                               # input count
    t += bytes.fromhex(prevout_txid)         # prevout txid (little-endian display)
    t += prevout_vout.to_bytes(4, "little")  # prevout vout
    t += cs(0)                               # empty scriptSig
    t += b"\xfd\xff\xff\xff"                 # nSequence
    t += cs(1)                               # output count
    t += out_value.to_bytes(8, "little")
    t += cs(len(out_spk)) + out_spk
    t += cs(len(witness))
    for item in witness:
        t += cs(len(item)) + item
    t += b"\x00\x00\x00\x00"                 # nLockTime
    return t.hex()


def main():
    # ---- Part 1: the two missing vectors -------------------------------------
    script = b"\x51"                        # OP_TRUE; at depth 0 it never runs
    leaf_version = 0xc2                     # PQC leaf version
    program = p2mr_program(leaf_version, script)
    spk = b"\x52\x20" + program             # OP_2 PUSH32 <program>

    # Style follows the existing vectors: same prevout txid/value, same output.
    prevout_txid = "9346a52e13b5af9283c0adff77f259eaf4aa3ba8b1cbb5f4d27d1646723fecdb"
    out_spk = bytes.fromhex(
        "51202913b252fe537830f843bfdc5fa7d20ba48639a87c86ff837b92d083c55ad7c1")
    prevout = (100000).to_bytes(8, "little").hex() + (len(spk)).to_bytes(1, "little").hex() + spk.hex()

    cases = [
        # comment, control byte, error, standard_error
        ("single-leaf spend with the lowest control bit clear",
         bytes([0xc2]), ERR_CONTROL_BIT, ERR_CONTROL_BIT),
        ("single-leaf spend, anyone can spend it",           # the valid twin
         bytes([0xc3]), None, NONSTD_DEPTH_ZERO),
    ]
    print("== Constructed vectors (not present in the pinned file) ==")
    built = []
    for comment, control, err, std in cases:
        tx = build_tx(prevout_txid, 1, 100000, 80000, out_spk, [script, control])
        # round-trip checks
        segwit, nin, nout, wit, _ = parse_tx(tx)
        assert segwit and nin == 1 and nout == 1
        assert wit[0] == [script, control]
        assert control[0] & 0xfe == leaf_version
        built.append({
            "comment": comment,
            "tx": tx,
            "prevout": prevout,
            "error": err,
            "standard_error": std,
            "ecc": False,
        })
        print(f"  control byte {control.hex()}: {comment}")
        print(f"    tx: {tx}")
        print(f"    prevout: {prevout}")
        print(f"    error: {err} | standard_error: {std}")
    # For the clear-bit twin the merkle check would pass had the bit been set:
    print(f"  program == tapleaf hash: {program.hex()}")

    # ---- Part 2: the scan of the pinned vectors -------------------------------
    V = json.load(open(VECTORS))
    print(f"\n== Scan of the pinned {VECTORS}: {len(V)} vectors ==")
    lengths = {}
    one_input = True
    ctrl_bit_rows = []
    for idx, v in enumerate(V):
        segwit, nin, nout, wit, _ = parse_tx(v["tx"])
        if nin != 1:
            one_input = False
        stack = wit[0]
        if stack and (not stack[-1] or stack[-1][0] != 0x50):
            ctrl = stack[-1]
        else:
            ctrl = None
        key = len(ctrl) if ctrl is not None else "annex-last"
        lengths.setdefault(key, []).append(idx)
        if v.get("error") == ERR_CONTROL_BIT:
            ctrl_bit_rows.append((idx, len(ctrl), hex(ctrl[0]), v["comment"]))
    print(f"  every vector has exactly one input: {one_input}")
    for k in sorted(lengths, key=lambda x: (isinstance(x, str), x)):
        idxs = lengths[k]
        m = " (m=%d)" % ((k - 1) // 32) if isinstance(k, int) and k >= 1 else ""
        print(f"  control block length {k}{m}: {len(idxs)} vectors"
              + (f" (first: {idxs[0]})" if len(idxs) <= 6 else f" (e.g. {idxs[:6]})"))
    print(f"  vectors expecting the control-bit error: {ctrl_bit_rows}")
    print(f"  vectors with a 1-byte control block: "
          f"{[i for i in lengths.get(1, [])] if 1 in lengths else 'none'}")

    with open("constructed_vectors.json", "w") as f:
        json.dump(built, f, indent=1)
    print("\nwrote constructed_vectors.json")


if __name__ == "__main__":
    main()
