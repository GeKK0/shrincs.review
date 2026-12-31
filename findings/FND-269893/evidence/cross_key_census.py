#!/usr/bin/env python3
"""Cross-key-type census of 0xc2/0xc0 script-vector entries (stdlib only).

Pairs every OP_CHECKSIG / OP_CHECKSIGVERIFY / OP_CHECKSIGADD in a leaf script
with the key push and the witness signature item it consumes, using a stack
shape evaluator for the opcode subset the files use. No cryptography.

Usage: python3 -I cross_key_census.py pq_script_assets.json test-vectors.json
"""
import json, sys
from collections import Counter


def dec_ops(b):
    out = []
    i = 0
    while i < len(b):
        op = b[i]
        i += 1
        if op <= 75:
            out.append(("push", b[i:i + op])); i += op
        elif op == 0x4c:
            n = b[i]; i += 1; out.append(("push", b[i:i + n])); i += n
        elif op == 0x4d:
            n = int.from_bytes(b[i:i + 2], "little"); i += 2
            out.append(("push", b[i:i + n])); i += n
        elif op == 0x4e:
            n = int.from_bytes(b[i:i + 4], "little"); i += 4
            out.append(("push", b[i:i + n])); i += n
        else:
            out.append(("op", op))
    return out


class Val:
    __slots__ = ("kind", "n")

    def __init__(self, kind, n):
        self.kind = kind
        self.n = n


def simulate(ops, siglens):
    """Return (keylen, siglen, opcode) for each signature check reached."""
    st = [Val("sig", n) for n in siglens]
    alt = []
    pairs = []
    stopped = False
    top = lambda: st.pop() if st else Val("empty", 0)
    for t, v in ops:
        if stopped:
            break
        if t == "push":
            st.append(Val("push", len(v)))
            continue
        if v in (0xac, 0xad, 0xba):  # CHECKSIG / CHECKSIGVERIFY / CHECKSIGADD
            key = top()
            if v == 0xba:
                top()
                sig = top()
            else:
                sig = top()
            pairs.append((key.kind, key.n, sig.kind, sig.n, v))
            if v == 0xba:
                st.append(Val("int", 0))
            elif v == 0xac:
                st.append(Val("bool", 1))
        elif v == 0x6e:
            a, b = top(), top(); st += [b, a, b, a]
        elif v == 0x6d:
            top(); top()
        elif v == 0x75:
            top()
        elif v == 0x76:
            a = top(); st += [a, a]
        elif v == 0x77:
            a = top(); top(); st.append(a)
        elif v == 0x78:
            a, b = top(), top(); st += [b, a, b]
        elif v == 0x79:
            n = top(); idx = n.n if n.kind in ("push", "int") else 0
            if 0 <= idx < len(st):
                st.append(st[-1 - idx])
        elif v == 0x7a:
            n = top(); idx = n.n if n.kind in ("push", "int") else 0
            if 0 <= idx < len(st):
                st.append(st.pop(-1 - idx))
        elif v == 0x7b:
            c, b, a = top(), top(), top(); st += [b, c, a]
        elif v == 0x7c:
            a, b = top(), top(); st += [a, b]
        elif v == 0x7d:
            a, b = top(), top(); st += [a, b, a]
        elif v == 0x73:
            a = top(); st.append(a)
            if a.kind != "push" or a.n != 0:
                st.append(a)
        elif v == 0x6b:
            alt.append(top())
        elif v == 0x6c:
            st.append(alt.pop() if alt else Val("empty", 0))
        elif v == 0x6f:
            c, b, a = top(), top(), top(); st += [a, b, c, a, b, c]
        elif v == 0x70:
            d, c, b, a = top(), top(), top(), top(); st += [a, b, c, d, a, b]
        elif v == 0x71:
            f, e, d, c, b, a = top(), top(), top(), top(), top(), top()
            st += [c, d, e, f, a, b]
        elif v == 0x72:
            d, c, b, a = top(), top(), top(), top(); st += [c, d, a, b]
        elif v == 0x82:
            a = top(); st += [a, Val("int", a.n)]
        elif v == 0xa8:
            pass
        elif v == 0x87:
            top(); top(); st.append(Val("bool", 1))
        elif v == 0x88:
            top(); top()
        elif v == 0x91:
            top(); st.append(Val("bool", 0))
        elif v in (0x9c, 0xbb):
            top(); top(); st.append(Val("bool", 1))
        elif v in (0x51, 0x52, 0x53):
            st.append(Val("push", v - 0x50))
        elif v == 0x69:
            top()
        elif v == 0x63:
            top()
        elif v in (0x68, 0xab):
            pass
        elif v == 0xae:
            stopped = True
        elif 0xbb <= v <= 0xfe:
            stopped = True
    return pairs


def leaf_and_stack(entry):
    sp = entry["success"] if "success" in entry else entry["failure"]
    w = [bytes.fromhex(x) for x in sp["witness"]]
    if not w:
        return None, None, []
    if len(w) >= 3 and w[-1] and w[-1][0] == 0x50:   # BIP341 annex is last
        ctl, scr, sigs = w[-2], w[-3], w[:-3]
    else:
        ctl, scr, sigs = w[-1], (w[-2] if len(w) >= 2 else b""), w[:-2]
    if not ctl:
        return None, None, sigs
    return ctl[0] & 0xfe, scr, sigs


def main(paths):
    for path in paths:
        d = json.load(open(path))
        lv = Counter()
        checked = Counter()
        pairs_by_key = {}
        examples = {}
        for i, e in enumerate(d):
            leaf, scr, sigs = leaf_and_stack(e)
            lv[leaf] += 1
            if leaf not in (0xc0, 0xc2):
                continue
            ops = dec_ops(scr) if scr else []
            for kk, kn, sk, sn, op in simulate(ops, [len(x) for x in sigs]):
                if kk != "push" or kn not in (32, 48, 66):
                    continue
                checked[kn] += 1
                pairs_by_key.setdefault(kn, Counter())[sn] += 1
                examples.setdefault((kn, sn), []).append(i)
        print("###", path)
        print("entries:", len(d), "| leaf versions (<4 hex):", {hex(k) if k is not None else None: v for k, v in lv.items()})
        for kn in (32, 48, 66):
            if kn not in pairs_by_key:
                continue
            c = pairs_by_key[kn]
            print(f"key={kn} bytes: {checked[kn]} checks; signature lengths consumed: "
                  + ", ".join(f"{s}({c[s]})" for s in sorted(c)))
        print("CROSS: 48-byte key with 132/133-byte signature:",
              sum(pairs_by_key.get(48, Counter())[s] for s in (132, 133)))
        print("CROSS: 66-byte key with SHRINCS-size signature (>= 548):",
              sum(v for s, v in pairs_by_key.get(66, Counter()).items() if s >= 548))
        for (kn, sn) in sorted(examples):
            if (kn == 48 and sn in (132, 133)) or (kn == 66 and sn >= 548):
                print("  cross example entries:", examples[(kn, sn)])
        # The three existing cross-type failure rows, by error text.
        print("existing cross-type failure rows:")
        for i, e in enumerate(d):
            err = e.get("error", "")
            if err in ("Invalid Schnorr signature size", "Invalid SHRINCS signature size", "Invalid P-521 signature size"):
                leaf, scr, sigs = leaf_and_stack(e)
                ops = dec_ops(scr) if scr else []
                ks = [kn for kk, kn, sk, sn, op in simulate(ops, [len(x) for x in sigs]) if kk == "push"]
                print(f"  entry {i}: keys={ks} siglens={[len(x) for x in sigs]} error={err!r} comment={e['comment']!r}")
        print()


if __name__ == "__main__":
    main(sys.argv[1:])
