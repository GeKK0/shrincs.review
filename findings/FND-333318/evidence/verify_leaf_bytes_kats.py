#!/usr/bin/env python3
"""Offline clean-room verification for FND-333318.

Verifies:
1. Over all leaf_index in 0..=255 (a strict superset of the values 0..=22
   reached by every positive test in shrincsnet/bdk-dev@88a2202a), the
   normative 9-byte big-endian leaf tag is byte-for-byte identical to
   8-bit truncation, 32-bit truncation, and upper-7-byte little-endian
   mutants, whereas full 8-byte little-endian reversal diverges at 1 and 22.
2. Clean-room SHA-256 and HMAC-SHA256 known-answer digests for H_msg_sf and
   PRF_msg_sf (matching bip-XXXX/impl/shrincs.py L535-561 and L583-606) at
   leaf_index values 0, 256, 0x0102030405060708, and 2**64 - 1 (u64::MAX).
3. At leaf_index = 0x0102030405060708, all 8 index bytes are distinct and
   nonzero, so every non-identity byte permutation and every narrowing
   truncation produces a distinct 9-byte leaf tag.
"""

import hashlib
import hmac


def leaf_bytes_be(leaf_height: int, leaf_index: int) -> bytes:
    return bytes([leaf_height]) + leaf_index.to_bytes(8, "big")


def h_msg_sf(
    r: bytes,
    pk_seed: bytes,
    sf_root: bytes,
    leaf_height: int,
    leaf_index: int,
    m: bytes,
) -> bytes:
    leaf = leaf_bytes_be(leaf_height, leaf_index)
    inner = hashlib.sha256(r + pk_seed + sf_root + leaf + m).digest()
    return hashlib.sha256(r + pk_seed + inner + leaf).digest()


def prf_msg_sf(
    sk_prf: bytes,
    pk_seed: bytes,
    leaf_height: int,
    leaf_index: int,
    m: bytes,
) -> bytes:
    leaf = leaf_bytes_be(leaf_height, leaf_index)
    key = sk_prf + b"\xff" * 48
    return hmac.new(key, pk_seed + leaf + m, hashlib.sha256).digest()[:16]


def main() -> None:
    # 1. Mutant indistinguishability for all single-byte indices (0..=255)
    for idx in range(256):
        be = leaf_bytes_be(191, idx)
        trunc8 = bytes([191]) + b"\x00" * 7 + bytes([idx & 0xFF])
        trunc32 = bytes([191]) + b"\x00" * 4 + (idx & 0xFFFFFFFF).to_bytes(4, "big")
        upper_le = bytes([191]) + (idx >> 8).to_bytes(7, "little") + bytes([idx & 0xFF])
        assert be == trunc8 == trunc32 == upper_le, f"unexpected diff at {idx}"

    # Full little-endian reversal IS caught at the known-answer indices 1 and 22
    for idx in (1, 22):
        assert leaf_bytes_be(250, idx) != bytes([250]) + idx.to_bytes(8, "little")

    # 2. Distinct-byte index distinguishes all 8! - 1 permutations & truncations
    idx_distinct = 0x0102030405060708
    tag_distinct = leaf_bytes_be(191, idx_distinct)
    assert len(set(tag_distinct[1:])) == 8
    assert tag_distinct != bytes([191]) + b"\x00" * 7 + bytes([idx_distinct & 0xFF])
    assert tag_distinct != bytes([191]) + b"\x00" * 4 + (idx_distinct & 0xFFFFFFFF).to_bytes(4, "big")
    assert tag_distinct != bytes([191]) + (idx_distinct >> 8).to_bytes(7, "little") + bytes([idx_distinct & 0xFF])
    assert tag_distinct != bytes([191]) + idx_distinct.to_bytes(8, "little")

    # 3. Clean-room KAT vectors for H_msg_sf and PRF_msg_sf
    r = bytes(range(0x00, 0x10))
    sk_prf = bytes(range(0x10, 0x20))
    pk_seed = bytes(range(0x20, 0x30))
    sf_root = bytes(range(0x30, 0x40))
    m = b"\x00\x00" + b"leaf-be-test"

    expected = [
        (
            "zero",
            191,
            0,
            "bf0000000000000000",
            "063578efe1ff1d6783ee7e6647439377a99d71765a6a191076e4dc9f0c88c2f5",
            "9fc4ae0ec961c6c0abd31e7af0fdb441",
        ),
        (
            "u8_carry_256",
            191,
            256,
            "bf0000000000000100",
            "d792bd9cdf2bfad66387ffc235fefb11b9b2a6dff345aad1c494ca1d28784d99",
            "a21982b5c7f5edf9b197552006f4cfa1",
        ),
        (
            "distinct_8B",
            191,
            0x0102030405060708,
            "bf0102030405060708",
            "4e1b7f7967e87415fe91bc3ba8cbd2f4c93ded0fe87ef01c02cab19be41a3746",
            "852167c7eff0508a8b17ed1584e364fe",
        ),
        (
            "u64_max",
            191,
            (1 << 64) - 1,
            "bfffffffffffffffff",
            "b3b666676c229fe476af45e04648d919c5e3ec58663bec6eb71bb6470cd2c7f2",
            "bd5778d5a7dc6f600a42e439fdc11d81",
        ),
    ]

    for name, h, idx, exp_leaf, exp_hmsg, exp_prf in expected:
        got_leaf = leaf_bytes_be(h, idx).hex()
        got_hmsg = h_msg_sf(r, pk_seed, sf_root, h, idx, m).hex()
        got_prf = prf_msg_sf(sk_prf, pk_seed, h, idx, m).hex()
        assert got_leaf == exp_leaf, f"{name} leaf mismatch"
        assert got_hmsg == exp_hmsg, f"{name} h_msg_sf mismatch"
        assert got_prf == exp_prf, f"{name} prf_msg_sf mismatch"
        print(f"OK {name}: leaf={got_leaf} h_msg_sf={got_hmsg[:16]}.. prf_msg_sf={got_prf}")


if __name__ == "__main__":
    main()
