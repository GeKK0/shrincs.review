"""Own decoder (LSE-357876): list the threshold-script rows of bip-tapscript-c2/test-vectors.json.

For each row whose leaf script holds more than one signature opcode, print its JSON line number,
comment, verdict, key lengths in script order and the witness signature-slot sizes (bottom..top).
Usage: python3 -I decode_design_vectors.py <test-vectors.json>
"""
import json
import sys

OPS = {0xac: "CHECKSIG", 0xad: "CHECKSIGVERIFY", 0xba: "CHECKSIGADD", 0x87: "EQUAL", 0x9c: "NUMEQUAL",
       0x52: "2", 0x51: "1", 0x53: "3", 0xa2: "GREATERTHANOREQUAL", 0x69: "VERIFY"}


def parse(script):
    i, out = 0, []
    while i < len(script):
        op = script[i]
        i += 1
        if 1 <= op <= 75:
            out.append(("push", script[i:i + op])); i += op
        elif op == 0x4c:
            n = script[i]; out.append(("push", script[i + 1:i + 1 + n])); i += 1 + n
        elif op == 0x4d:
            n = int.from_bytes(script[i:i + 2], "little"); out.append(("push", script[i + 2:i + 2 + n])); i += 2 + n
        else:
            out.append(("op", OPS.get(op, hex(op))))
    return out


path = sys.argv[1]
lines = open(path).read().split("\n")
rows = json.load(open(path))
for idx, row in enumerate(rows):
    spend = row.get("success") or row.get("failure")
    wit = [bytes.fromhex(w) for w in spend["witness"]]
    if len(wit) < 2:
        continue
    annex = wit[-1][:1] == b"\x50" and len(wit) >= 3
    if annex:
        wit = wit[:-1]
    script, ctrl = wit[-2], wit[-1]
    ops = parse(script)
    nsig = sum(1 for k, v in ops if k == "op" and v in ("CHECKSIG", "CHECKSIGVERIFY", "CHECKSIGADD"))
    if nsig < 2:
        continue
    keys = [len(v) for k, v in ops if k == "push"]
    asm = " ".join(f"<{len(v)}B>" if k == "push" else v for k, v in ops)
    line_no = next(n for n, text in enumerate(lines, 1) if row["comment"] in text and row["tx"][:40] in text)
    print(f"row {idx} line {line_no} {'valid' if 'success' in row else 'invalid'} ctrl={ctrl[0]:#04x} | {asm} | "
          f"slots(bottom..top)={[len(w) for w in wit[:-2]]} | {row['comment']}")
