# Paths: SRC is the pinned source tree, BUILD its CMake build directory, OUT the output directory, TMP scratch.
"""Leaf scripts of the bip-tapscript-c2 vector rows whose 0xc2 leaf holds OP_IF or OP_NOTIF, opcode by opcode."""
import json, sys
sys.path.insert(0, "$SRC/test/functional")
from test_framework.script import CScript, OP_IF, OP_NOTIF
for e in json.load(open(sys.argv[1])):
    for kind in ("success", "failure"):
        if kind not in e:
            continue
        st = [bytes.fromhex(x) for x in e[kind]["witness"]]
        if len(st) < 2 or (st[-1][0] & 0xfe) != 0xc2:
            continue
        ops = list(CScript(st[-2]).raw_iter())
        if any(op in (OP_IF, OP_NOTIF) for op, _, _ in ops):
            shown = [f"push{len(d)}" if d is not None and len(d) > 4 else (d.hex() if d is not None else str(CScript([op])[0:1].hex())) for op, d, _ in ops]
            print(kind, e["comment"], "| leaf opcodes:", " ".join(f"{op:02x}" if d is None else f"<{len(d)}B>" for op, d, _ in ops), "| witness args:", [x.hex()[:8] for x in st[:-2]])
