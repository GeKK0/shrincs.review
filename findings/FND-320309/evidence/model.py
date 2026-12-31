#!/usr/bin/env python3
"""Own standard-library model of the pinned two-leaf public construction."""
import hashlib
import hmac

P = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFC2F
N = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
G = (
    0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,
    0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8,
)


def add(a, b):
    if a is None:
        return b
    if b is None:
        return a
    x1, y1 = a
    x2, y2 = b
    if x1 == x2 and (y1 + y2) % P == 0:
        return None
    if a == b:
        slope = (3 * x1 * x1) * pow(2 * y1, -1, P) % P
    else:
        slope = (y2 - y1) * pow(x2 - x1, -1, P) % P
    x3 = (slope * slope - x1 - x2) % P
    return x3, (slope * (x1 - x3) - y1) % P


def mul(k, point=G):
    result = None
    while k:
        if k & 1:
            result = add(result, point)
        point = add(point, point)
        k >>= 1
    return result


def ckd_public(parent, chain, index):
    assert index < 0x80000000
    x, y = parent
    data = bytes([2 + (y & 1)]) + x.to_bytes(32, "big") + index.to_bytes(4, "big")
    tweak = int.from_bytes(hmac.new(chain, data, hashlib.sha512).digest()[:32], "big") % N
    return add(mul(tweak), parent), hmac.new(chain, data, hashlib.sha512).digest()[32:]


def ckd_private(public_parent, secret_parent, chain, index):
    assert public_parent == mul(secret_parent)
    assert index < 0x80000000
    x, y = public_parent
    data = bytes([2 + (y & 1)]) + x.to_bytes(32, "big") + index.to_bytes(4, "big")
    digest = hmac.new(chain, data, hashlib.sha512).digest()
    child_secret = (secret_parent + int.from_bytes(digest[:32], "big")) % N
    return child_secret, mul(child_secret)


def tagged(tag, data):
    digest = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(digest + digest + data).digest()


def leaf_hash(script):
    assert len(script) < 253
    return tagged("TapLeaf", b"\xc0" + bytes([len(script)]) + script)


def root_and_controls(ecc_script, shrincs_script):
    ehash = leaf_hash(ecc_script)
    shash = leaf_hash(shrincs_script)
    left, right = sorted((ehash, shash))
    return tagged("TapBranch", left + right), b"\xc1" + shash, b"\xc1" + ehash


# Synthetic public test material only. These are not wallet secrets.
parent_secret = 0x1234567890ABCDEF1234567890ABCDEF1234567890ABCDEF1234567890ABCDEF
parent = mul(parent_secret)
chain = bytes.fromhex("11" * 32)
shrincs_key = bytes.fromhex("a5" * 48)
shrincs_script = bytes([0x30]) + shrincs_key + b"\xd2"
assert len(shrincs_script) == 50

controls = 0
for branch in (0, 1):
    for index in (0, 1, 7):
        # Match the wallet's non-hardened account/chain/* derivation with both
        # public-only and private-parent arithmetic.
        level_public, level_chain = ckd_public(parent, chain, branch)
        level_secret, level_private_public = ckd_private(parent, parent_secret, chain, branch)
        leaf_public, _ = ckd_public(level_public, level_chain, index)
        leaf_secret, leaf_private_public = ckd_private(level_public, level_secret, level_chain, index)
        assert leaf_public == leaf_private_public
        ecc_script = bytes([0x20]) + leaf_public[0].to_bytes(32, "big") + b"\xac"
        assert len(ecc_script) == 34
        full_root, ecc_control, shrincs_control = root_and_controls(ecc_script, shrincs_script)
        # Control case: only the xpub-derived leaf and H_S revealed by any ECC spend.
        # No raw SHRINCS key or fixed script is supplied to this second calculation.
        sibling_hash = ecc_control[1:]
        assert ecc_control == b"\xc1" + sibling_hash
        left, right = sorted((leaf_hash(ecc_script), sibling_hash))
        recovered_root = tagged("TapBranch", left + right)
        assert recovered_root == full_root
        assert b"\xd2" not in ecc_script and ecc_script.endswith(b"\xac")
        print(f"chain={branch} index={index} root={full_root.hex()} ecc_control={ecc_control.hex()}")
        controls += 1

# A one-item ECC initial stack is sufficient for this single-key leaf; the other
# leaf and its SHRINCS signature are not inputs to OP_CHECKSIG.
print(f"MATCH: {controls}/{controls} full-descriptor roots equal xpub-plus-revealed-H_S roots")
print("ECC leaf: <32-byte x-only key> OP_CHECKSIG; SHRINCS leaf: fixed <48-byte key> OP_CHECKSHRINCS")
print("A bare xpub lacks H_S. Complete descriptors supply the fixed script; one ECC spend supplies H_S in its control block.")
