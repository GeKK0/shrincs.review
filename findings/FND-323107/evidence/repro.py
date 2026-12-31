#!/usr/bin/env python3
"""Standalone stdlib verification for Note 000011 sharing & channel encoding bugs.

Mirrors the exact helper definitions from anthropics/crypto-notes at commit
a9d52cd52f439085d5bcb306a8c318cd258878e9:
  - notes/000011-bitcoin-upgrade/scripts/sharing/model.py L105-122, L279-281 (blob 29d900b2)
  - notes/000011-bitcoin-upgrade/scripts/sharing/edges.py L29-33, L58 (blob 1e9fa57a)
  - notes/000011-bitcoin-upgrade/scripts/channel/one_time_key.py L29-31 (blob 1bc9ca42)
  - notes/000011-bitcoin-upgrade/scripts/channel/costs.py L44-50, L70 (blob b1257d24)

Pure Python standard library; does not import or execute pinned repository code.
"""


class Invalid(Exception):
    pass


def need(ok: bool) -> None:
    if not ok:
        raise Invalid("invalid")


# Bitcoin consensus / standardness reference functions
def btc_compact_size_len(n: int) -> int:
    if n < 0xFD:
        return 1
    if n <= 0xFFFF:
        return 3
    if n <= 0xFFFFFFFF:
        return 5
    return 9


def btc_minimal_push(data: bytes) -> bytes:
    n = len(data)
    if n == 0:
        return b"\x00"
    if n == 1 and 1 <= data[0] <= 16:
        return bytes([0x50 + data[0]])  # OP_1..OP_16
    if n == 1 and data[0] == 0x81:
        return b"\x4f"  # OP_1NEGATE
    if n <= 75:
        return bytes([n]) + data
    if n <= 255:
        return b"\x4c" + bytes([n]) + data  # OP_PUSHDATA1
    if n <= 65535:
        return b"\x4d" + n.to_bytes(2, "little") + data  # OP_PUSHDATA2
    return b"\x4e" + n.to_bytes(4, "little") + data  # OP_PUSHDATA4


def btc_parse(code: bytes) -> list:
    """Bitcoin Script tokenizer handling 0x00..0x4b, OP_PUSHDATA1/2/4."""
    ops, p = [], 0
    while p < len(code):
        op, p = code[p], p + 1
        if op <= 0x4E:
            if op == 0x4C:
                need(p + 1 <= len(code))
                n, p = code[p], p + 1
            elif op == 0x4D:
                need(p + 2 <= len(code))
                n, p = int.from_bytes(code[p : p + 2], "little"), p + 2
            elif op == 0x4E:
                need(p + 4 <= len(code))
                n, p = int.from_bytes(code[p : p + 4], "little"), p + 4
            else:
                n = op
            need(p + n <= len(code))
            ops.append(code[p : p + n])
            p += n
        else:
            ops.append(op)
    return ops


# Verbatim pinned helper mirrors
le = lambda x, n: x.to_bytes(n, "little")
num = lambda b: int.from_bytes(b, "little")
SUCCESS, TWO, DROP, NUMEQUAL = 0x50, 0x52, 0x75, 0x9C


# 1. scripts/sharing/model.py L105-122
def model_script(*items) -> bytes:
    push = lambda b: (b"" if len(b) < 76 else b"\x4c") + bytes([len(b)]) + b
    return b"".join(bytes([x]) if isinstance(x, int) else push(x) for x in items)


def model_parse(code: bytes, last=None) -> list:
    ops, p = [], 0
    while p < len(code) and ops[-1:] != [last]:
        op, p = code[p], p + 1
        if op <= 0x4C:
            if op == 0x4C:
                op, p = num(code[p : p + 1]), p + 1
            need(p + op <= len(code))
            op, p = code[p : p + op], p + op
        ops.append(op)
    return ops


# 2. scripts/channel/one_time_key.py L30-31
otk_var = lambda b: (bytes([len(b)]) if len(b) < 253 else b"\xfd" + le(len(b), 2)) + b
otk_push = lambda b: bytes([len(b)]) + b


# 3. scripts/channel/costs.py L44-50
def costs_witness(*items: int) -> int:
    return 1 + sum(n + (1 if n < 253 else 3) for n in items)


def exact_witness(*items: int) -> int:
    return btc_compact_size_len(len(items)) + sum(btc_compact_size_len(n) + n for n in items)


def costs_vb(witnesses: list[int], outputs: list[int]) -> int:
    return -(-(4 * (10 + 41 * len(witnesses) + sum(outputs)) + 2 + sum(witnesses)) // 4)


def exact_vb(witnesses: list[int], outputs: list[int]) -> int:
    hdr = 4 + btc_compact_size_len(len(witnesses)) + btc_compact_size_len(len(outputs)) + 4
    return -(-(4 * (hdr + 41 * len(witnesses) + sum(outputs)) + 2 + sum(witnesses)) // 4)


def main() -> None:
    print("=== 1. Active scripts/sharing/model.py parse()/script() vs edges.py:29,30,33,58 ===")
    for n, expected_btc_len in ((1, 1), (75, 75), (76, 19532), (255, 65356)):
        raw = model_script(0x4D, bytes(n))
        assert model_parse(raw) == [0x4D, bytes(n)]
        assert int.from_bytes(raw[1:3], "little") == expected_btc_len
        try:
            btc_parse(raw)
            raise AssertionError(f"Expected Bitcoin parse failure for edges.py:29 n={n}")
        except Invalid:
            pass
        print(f"[PASS] edges.py:29 script(0x4D, bytes({n})): model.parse()=[0x4d, bytes({n})], Bitcoin OP_PUSHDATA2 reads len={expected_btc_len} with {len(raw) - 3}B left -> Invalid")

    # Valid Bitcoin OP_PUSHDATA2 push containing 0x50 followed by OP_DROP OP_0 (evaluates FALSE in Bitcoin)
    payload_256 = b"\x00\x50" + b"\x00" * 254
    valid_pd2_false = btc_minimal_push(payload_256) + bytes([DROP, 0x00])
    btc_ops = btc_parse(valid_pd2_false)
    assert btc_ops == [payload_256, DROP, b""] and SUCCESS not in btc_ops
    model_ops = model_parse(valid_pd2_false, last=SUCCESS)
    assert model_ops == [0x4D, b"", b"\x00", SUCCESS] and SUCCESS in model_ops
    print(f"[PASS] model.parse() on valid 256B OP_PUSHDATA2+DROP+0: Bitcoin ops=[256B, DROP, b''] (FALSE), model.parse(last=0x50)={model_ops} -> false OP_SUCCESS accept in run() L280")

    # Active edges.py:33 (TWO, b"\2", NUMEQUAL) and edges.py:58 (b"\x81") non-minimal pushes
    s33 = model_script(TWO, b"\x02", NUMEQUAL)
    assert s33.hex() == "5201029c"
    non_min = []
    for val in list(range(1, 17)) + [0x81]:
        b = bytes([val])
        got, exp = model_script(b), btc_minimal_push(b)
        assert len(got) == 2 and len(exp) == 1
        non_min.append((val, got.hex(), exp.hex()))
    assert len(non_min) == 17
    print(f"[PASS] edges.py:33,58 non-minimal pushes: runs(TWO, b'\\2', NUMEQUAL) emits {s33.hex()} (0102 vs 52); 17/17 single-byte CScriptNums emit 2B (e.g., 0x81->{non_min[-1][1]} vs {non_min[-1][2]})")

    for sz in (256, 548, 5777):
        try:
            model_script(bytes(sz))
            raise AssertionError(f"Expected ValueError for model.script({sz}B)")
        except ValueError as exc:
            print(f"[PASS] model.script(bytes({sz})): raised ValueError ({exc}) instead of {len(btc_minimal_push(bytes(sz)))}B OP_PUSHDATA2")

    print("\n=== 2. scripts/channel/one_time_key.py push() & var() vs 07-rules.md:57 ===")
    p76 = otk_push(b"\xaa" * 76)
    exp76 = btc_minimal_push(b"\xaa" * 76)
    assert len(p76) == 77 and p76[:2] == b"\x4c\xaa" and len(exp76) == 78 and exp76[:3] == b"\x4c\x4c\xaa"
    print(f"[PASS] otk_push(76B): got {len(p76)}B prefix={p76[:2].hex()} (b[0]=0xaa parsed as PUSHDATA1 len), expected {len(exp76)}B prefix={exp76[:3].hex()}")

    hybrid_cases = [
        ("P-521+secp256k1 (1+98B)", 99, 0x63, "OP_IF"),
        ("SHRINCS+P-521 (1+114B)", 115, 0x73, "OP_IFDUP"),
        ("SHRINCS+P-521+secp256k1 (1+146B)", 147, 0x93, "OP_ADD"),
    ]
    for label, sz, op, opname in hybrid_cases:
        out = otk_push(b"\x01" + b"\x11" * (sz - 1))
        exp = btc_minimal_push(b"\x01" + b"\x11" * (sz - 1))
        assert out[0] == op and len(out) == sz + 1 and exp[:2] == bytes([0x4C, sz]) and len(exp) == sz + 2
        print(f"[PASS] otk_push({label}): emits bare 0x{op:02x} ({opname}) + payload ({len(out)}B) instead of 4c{sz:02x} ({len(exp)}B)")

    try:
        otk_push(b"\xaa" * 256)
        raise AssertionError("Expected ValueError for otk_push(256B)")
    except ValueError as exc:
        print(f"[PASS] otk_push(256B): raised ValueError ({exc})")

    try:
        otk_var(b"\x00" * 65536)
        raise AssertionError("Expected OverflowError for otk_var(65536B)")
    except OverflowError as exc:
        print(f"[PASS] otk_var(65536B): raised OverflowError ({exc})")

    print("\n=== 3. scripts/channel/costs.py witness() & vb() ===")
    for count in (253, 500, 1000):
        got, exp = costs_witness(*([1] * count)), exact_witness(*([1] * count))
        assert exp - got == 2
        print(f"[PASS] costs.witness(len={count}): got={got}B, exact={exp}B, diff={got - exp}B")

    got_64k, exp_64k = costs_witness(65536), exact_witness(65536)
    assert exp_64k - got_64k == 2
    print(f"[PASS] costs.witness(item_len=65536): got={got_64k}B, exact={exp_64k}B, diff={got_64k - exp_64k}B")

    for n_in, n_out, exp_diff in ((1, 253, -2), (1, 486, -2), (253, 1, -2), (253, 253, -4)):
        got, exp = costs_vb([100] * n_in, [43] * n_out), exact_vb([100] * n_in, [43] * n_out)
        assert got - exp == exp_diff
        print(f"[PASS] costs.vb(ins={n_in}, outs={n_out}): got={got}vB, exact={exp}vB, diff={got - exp}vB")

    print("\n=== 4. Clean Controls (in-range inputs of the tested helpers) ===")
    assert otk_push(b"\x01" + b"\x11" * 48) == btc_minimal_push(b"\x01" + b"\x11" * 48)
    assert otk_var(b"\x00" * 253)[:3] == b"\xfd\xfd\x00" and len(otk_var(b"\x00" * 253)) == 256
    assert otk_var(b"\x00" * 65535)[:3] == b"\xfd\xff\xff" and len(otk_var(b"\x00" * 65535)) == 65538
    assert costs_witness(*([1] * 252)) == exact_witness(*([1] * 252))
    assert costs_witness(65535) == exact_witness(65535)
    assert costs_vb([100], [43] * 251) == exact_vb([100], [43] * 251)
    assert costs_vb([100], [43] * 252) == exact_vb([100], [43] * 252)
    for n in (0, 2, 75, 76, 255):
        payload = b"\x22" * n
        s = model_script(payload)
        assert s == btc_minimal_push(payload) and model_parse(s) == btc_parse(s) == [payload]
    print("[PASS] Controls: 49B channel keys, <=252 items/outputs, <=65535B items, and 0/2/75/76/255B model.script/parse round-trips match Bitcoin rules")


if __name__ == "__main__":
    main()
