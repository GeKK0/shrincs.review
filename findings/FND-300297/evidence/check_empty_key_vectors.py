#!/usr/bin/env python3
"""Static opcode census verifying empty-key coverage in bip-tapscript-c2 vector suites.

Usage:
    python3 check_empty_key_vectors.py <path/to/test-vectors.json> [<path/to/pq_script_assets.json>]

Reads pinned JSON vector files only; executes no external or contributor code.
"""

import hashlib
import json
import pathlib
import sys


def git_blob_sha1(data: bytes) -> str:
    return hashlib.sha1(f"blob {len(data)}\0".encode() + data).hexdigest()


def parse_ops(hex_str: str) -> list[int]:
    raw = bytes.fromhex(hex_str)
    i = 0
    ops: list[int] = []
    while i < len(raw):
        op = raw[i]
        i += 1
        if 1 <= op <= 75:
            i += op
        elif op == 0x4C:
            i += 1 + raw[i]
        elif op == 0x4D:
            i += 2 + int.from_bytes(raw[i : i + 2], "little")
        elif op == 0x4E:
            i += 4 + int.from_bytes(raw[i : i + 4], "little")
        ops.append(op)
    return ops


def check_file(path: pathlib.Path) -> None:
    raw = path.read_bytes()
    rows = json.loads(raw.decode("utf-8"))
    print(f"File: {path.name} ({len(rows)} rows, git blob {git_blob_sha1(raw)})")
    empty_key_rows = []
    for idx, row in enumerate(rows):
        entry = row.get("failure") or row.get("success") or {}
        wit = list(entry.get("witness", []))
        if len(wit) >= 2 and wit[-1].startswith("50"):
            wit = wit[:-1]
        if len(wit) < 2:
            continue
        script_hex = wit[-2]
        stack_items = wit[:-2]
        ops = parse_ops(script_hex)
        empty_pk = any(
            op in (0xAC, 0xAD, 0xBA)
            and ((j > 0 and ops[j - 1] == 0x00) or (j == 0 and stack_items and stack_items[-1] == ""))
            for j, op in enumerate(ops)
        )
        if empty_pk:
            has_trailing_op = len(ops) > 2
            empty_key_rows.append((idx, script_hex, [len(x) // 2 for x in stack_items], has_trailing_op, row.get("comment", "")))
            print(f"  Row {idx}: script={script_hex} stack_lens={[len(x) // 2 for x in stack_items]} trailing_op={has_trailing_op} comment={row.get('comment', '')!r}")
    assert empty_key_rows, "Expected empty-key rows"
    assert all(script == "00ac" and not trailing for _, script, _, trailing, _ in empty_key_rows), "Found non-bare empty-key vector"
    print(f"  CONFIRMED: all {len(empty_key_rows)} empty-key rows use bare OP_0 OP_CHECKSIG (00ac) with no OP_NOT/OP_CHECKSIGADD.")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("Usage: python3 check_empty_key_vectors.py <test-vectors.json> [...]")
    for arg in sys.argv[1:]:
        check_file(pathlib.Path(arg))
