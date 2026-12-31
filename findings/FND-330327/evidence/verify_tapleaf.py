#!/usr/bin/env python3
"""Independent verification of ComputeTapleafHash odd leaf_version behavior.

MIT License (c) 2026 shrincs.review contributor (44824527).
Offline stdlib-only check: models BIP 341/360 TapLeaf hashing per
bitcoin-hashstone/bitcoin@b469e9c9409301429f46a1fbeda005df702e7ca0
src/script/interpreter.cpp L2070-2073, cross-checks the pinned
script_tests.cpp L1722-1730 vectors, and enumerates all 256 leaf_version bytes.
Optionally verifies pinned Git blob SHA-1s and static source assertions when
--hashstone-dir / --bips-dir are supplied.
"""

from __future__ import annotations

import argparse
import hashlib
import re
from pathlib import Path

TAPROOT_LEAF_MASK = 0xFE
TAPROOT_LEAF_TAPSCRIPT = 0xC0
TAPROOT_LEAF_TAPSCRIPT_C2 = 0xC2

EXPECTED_BLOBS = {
    "src/script/interpreter.h": "f4d6ea0391e301f09bc3eb04680e8da3b3a525ab",
    "src/script/interpreter.cpp": "49112ff94aa1f95e4c4afdda35a0b3d1d7162330",
    "src/script/sign.cpp": "2eadb594a55c05ed5bae20d6632366d81e0d7e55",
    "src/script/signingprovider.cpp": "e9be5b6850b301350fabd14a0ef285791ca9dc0c",
    "src/psbt.h": "6d72b0b0d7ba8875efec77efe75470689d824c5b",
    "src/test/script_tests.cpp": "c5e716eabb322c20ac170a89c7de72d31771cde7",
    "src/test/large_stack_item_tests.cpp": "4f3797fbca5c7a3d8903924486b6bd93447bdbe3",
    "src/bench/verify_script.cpp": "8afa79841bbbee59b591ac992f548c1df090f091",
}

EXPECTED_BIP360_BLOB = "7f8ab5f1fad8ee4957d25e1133816dd5d113cb7b"


def git_blob_sha1(path: Path) -> str:
    data = path.read_bytes()
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()


def compact_size(n: int) -> bytes:
    if n < 0xFD:
        return bytes([n])
    if n <= 0xFFFF:
        return b"\xfd" + n.to_bytes(2, "little")
    if n <= 0xFFFFFFFF:
        return b"\xfe" + n.to_bytes(4, "little")
    return b"\xff" + n.to_bytes(8, "little")


def tagged_hash(tag: str, msg: bytes) -> bytes:
    th = hashlib.sha256(tag.encode("ascii")).digest()
    return hashlib.sha256(th + th + msg).digest()


def compute_tapleaf_hash_unmasked(leaf_version: int, script: bytes) -> bytes:
    """Model of ComputeTapleafHash(uint8_t leaf_version, span script) at L2070-2073."""
    if not (0 <= leaf_version <= 0xFF):
        raise ValueError("leaf_version must fit uint8_t")
    return tagged_hash("TapLeaf", bytes([leaf_version]) + compact_size(len(script)) + script)


def uint256_hex(digest: bytes) -> str:
    """Bitcoin Core uint256 hex display order (reversed byte order)."""
    return digest[::-1].hex()


def check_math() -> None:
    script = b"foobar"
    tlc0 = uint256_hex(compute_tapleaf_hash_unmasked(TAPROOT_LEAF_TAPSCRIPT, script))
    tlc2 = uint256_hex(compute_tapleaf_hash_unmasked(TAPROOT_LEAF_TAPSCRIPT_C2, script))
    assert tlc0 == "edbc10c272a1215dcdcc11d605b9027b5ad6ed97cd45521203f136767b5b9c06"
    assert tlc2 == "8b5c4f90ae6bf76e259dbef5d8a59df06359c391b59263741b25eca76451b27a"
    print(f"Pinned vector match 0xc0 ('foobar'): {tlc0}")
    print(f"Pinned vector match 0xc2 ('foobar'): {tlc2}")

    # Passing P2MR control[0] = leaf_version | 1 unmasked produces mismatched hashes
    tlc1 = uint256_hex(compute_tapleaf_hash_unmasked(TAPROOT_LEAF_TAPSCRIPT | 1, script))
    tlc3 = uint256_hex(compute_tapleaf_hash_unmasked(TAPROOT_LEAF_TAPSCRIPT_C2 | 1, script))
    assert tlc1 != tlc0
    assert tlc3 != tlc2
    print(f"Unmasked P2MR control[0]=0xc1:       {tlc1} (mismatch vs 0xc0)")
    print(f"Unmasked P2MR control[0]=0xc3:       {tlc3} (mismatch vs 0xc2)")

    # Exhaustive check over all 256 uint8_t leaf_version values
    for label, sc in (("foobar", b"foobar"), ("OP_TRUE", b"\x51")):
        even_set = {compute_tapleaf_hash_unmasked(v, sc) for v in range(0, 256, 2)}
        odd_set = {compute_tapleaf_hash_unmasked(v, sc) for v in range(1, 256, 2)}
        assert len(even_set) == 128 and len(odd_set) == 128
        assert even_set.isdisjoint(odd_set)
        mismatches = sum(
            1
            for c0 in range(1, 256, 2)
            if compute_tapleaf_hash_unmasked(c0, sc)
            != compute_tapleaf_hash_unmasked(c0 & TAPROOT_LEAF_MASK, sc)
        )
        assert mismatches == 128
        print(
            f"Exhaustive uint8_t check ({label}): 128 even hashes, "
            f"128 odd hashes, 0 overlaps, {mismatches}/128 odd control[0] mismatches"
        )


def check_sources(hashstone_dirs: list[Path], bips_dir: Path | None) -> None:
    def locate(rel: str) -> Path:
        for d in hashstone_dirs:
            candidate = d / rel
            if candidate.is_file():
                return candidate
        raise FileNotFoundError(f"Could not locate {rel} in {hashstone_dirs}")

    for rel, expected in EXPECTED_BLOBS.items():
        p = locate(rel)
        got = git_blob_sha1(p)
        assert got == expected, f"Blob mismatch for {rel}: {got} != {expected}"
        print(f"Blob OK: {rel} ({got[:12]})")

    interp_h = locate("src/script/interpreter.h").read_text().splitlines()
    interp_cpp = locate("src/script/interpreter.cpp").read_text().splitlines()
    sp_cpp = locate("src/script/signingprovider.cpp").read_text().splitlines()
    sign_cpp = locate("src/script/sign.cpp").read_text().splitlines()
    psbt_h = locate("src/psbt.h").read_text().splitlines()

    # Verify ComputeTapleafHash header has no even/mask precondition comment
    hdr_block = "\n".join(interp_h[415:417])
    assert "ComputeTapleafHash" in hdr_block
    assert "even" not in hdr_block.lower() and "mask" not in hdr_block.lower()

    # Verify ComputeTapleafHash body has no assert, Assert, or TAPROOT_LEAF_MASK
    body_block = "\n".join(interp_cpp[2069:2073])
    assert "ComputeTapleafHash" in body_block
    assert not re.search(r"\bassert\b|\bAssert\b|TAPROOT_LEAF_MASK|0xfe|&\s*1", body_block)

    # Verify consensus callers mask control[0] & TAPROOT_LEAF_MASK
    assert "ComputeTapleafHash(control[0] & TAPROOT_LEAF_MASK, script)" in interp_cpp[2214]
    assert "ComputeTapleafHash(control[0] & TAPROOT_LEAF_MASK, script)" in interp_cpp[2244]

    # Verify TaprootBuilder::Add asserts evenness and TaprootBuilder::Build skips odd versions
    assert "assert((leaf_version & ~TAPROOT_LEAF_MASK) == 0);" in sp_cpp[430]
    assert "leaf_ver & 1" in sp_cpp[524]
    assert "(control[0] & TAPROOT_LEAF_MASK) != leaf_ver" in sp_cpp[529]

    # Verify SignTaprootScript and PSBT_OUT_TAP_TREE enforce evenness
    assert "leaf_version != TAPROOT_LEAF_TAPSCRIPT" in sign_cpp[552]
    assert "(leaf_ver & ~TAPROOT_LEAF_MASK) != 0" in psbt_h[1164]
    print("Static source checks: OK")

    if bips_dir is not None:
        bip360 = bips_dir / "bip-0360.mediawiki"
        got = git_blob_sha1(bip360)
        assert got == EXPECTED_BIP360_BLOB, f"bip-0360 blob mismatch: {got}"
        print(f"Blob OK: bip-0360.mediawiki ({got[:12]})")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--hashstone-dir", action="append", type=Path, default=[])
    parser.add_argument("--bips-dir", type=Path, default=None)
    args = parser.parse_args()

    check_math()
    if args.hashstone_dir:
        check_sources(args.hashstone_dir, args.bips_dir)


if __name__ == "__main__":
    main()
