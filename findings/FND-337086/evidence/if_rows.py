# Paths: SRC is the pinned source tree, BUILD its CMake build directory, OUT the output directory, TMP scratch.
"""The 0xc2 rows of pq_script_assets.json whose leaf script holds OP_IF or OP_NOTIF: for each, the argument the
success and the failure witness give it. A row keeps its witnesses under 'success' and 'failure'."""
import json, sys
sys.path.insert(0, "$SRC/test/functional")
from test_framework.script import CScript, OP_IF, OP_NOTIF

d = json.load(open(sys.argv[1] if len(sys.argv) > 1 else "$SRC/src/test/data/pq_script_assets.json"))
c2 = hits = 0
valid_arg_success = 0
for e in d:
    for kind in ("success", "failure"):
        if kind not in e:
            continue
        st = [bytes.fromhex(x) for x in e[kind]["witness"]]
        if len(st) >= 2 and st[-1][:1] == b"\x50":
            st = st[:-1]  # annex
        if len(st) < 2 or not st[-1] or (st[-1][0] & 0xfe) != 0xc2:
            continue
        c2 += 1
        try:
            ops = [op for op, _, _ in CScript(st[-2]).raw_iter()]
        except Exception:
            ops = []
        if OP_IF in ops or OP_NOTIF in ops:
            hits += 1
            arg = st[-3].hex() if len(st) >= 3 else "(none)"
            print(f"{kind} witness with OP_IF/OP_NOTIF: {e['comment']} | top argument {arg or '(empty)'}")
            if kind == "success" and arg in ("", "01"):
                valid_arg_success += 1
print(f"{len(d)} rows; {c2} success or failure witnesses spend a 0xc2 leaf; {hits} of them have OP_IF or OP_NOTIF in the leaf script; {valid_arg_success} succeed with an empty or 0x01 argument")
