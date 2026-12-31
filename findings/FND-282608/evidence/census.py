"""Census of every stateful SHRINCS signature in hashstone pq_script_assets.json (b469e9c9, blob bbd10b27).
Own code; reads the JSON only. Sizes and field layout follow src/crypto/shrincs.cpp L335-371:
SignatureSize(ind) = 1 + 16 + idx_size + 2 + 512 + depth*16, depth = 255 - ind, idx_size = (min(depth,32)+7)//8;
layout: indicator | R(16) | leaf_index (big-endian, idx_size) | grind(2) | WOTS+C chains(512) | auth path(depth*16).
A trailing extra byte is the hash type. The one-time key is fixed by (public key, leaf height, leaf index).
usage: python3 -I census.py pq_script_assets.json"""
import ast
import collections
import hashlib
import json
import sys

N = 16


def sigsize(ind):
    if ind == 255:
        return 5777
    depth = 255 - ind
    return 1 + N + (min(depth, 32) + 7) // 8 + 2 + 32 * N + depth * N


def pushes(script):
    out, i = [], 0
    try:
        while i < len(script):
            op = script[i]; i += 1
            if 1 <= op <= 75:
                n = op
            elif op == 76:
                n = script[i]; i += 1
            elif op == 77:
                n = int.from_bytes(script[i:i + 2], "little"); i += 2
            elif op == 78:
                n = int.from_bytes(script[i:i + 4], "little"); i += 4
            else:
                continue
            if i + n > len(script):
                return out
            out.append(script[i:i + n]); i += n
    except IndexError:
        pass
    return out


def parse(item):
    if len(item) < 2 or item[0] == 255:
        return None
    ind = item[0]
    s = sigsize(ind)
    if len(item) == s:
        ht = None
    elif len(item) == s + 1:
        ht = item[-1]
        item = item[:-1]
    else:
        return None
    depth = 255 - ind
    isz = (min(depth, 32) + 7) // 8
    idx = int.from_bytes(item[1 + N:1 + N + isz], "big")
    f = item[1 + N + isz:]
    return dict(ind=ind, depth=depth, idx=idx, R=item[1:1 + N].hex(), grind=f[:2].hex(),
                wots=hashlib.sha256(f[2:2 + 512]).hexdigest()[:16], auth=hashlib.sha256(f[514:]).hexdigest()[:16],
                ht=ht, body=hashlib.sha256(item).hexdigest()[:16])


rows = json.load(open(sys.argv[1]))
sigs = []
for r, e in enumerate(rows):
    for side in ("success", "failure"):
        if side not in e:
            continue
        w = e[side]["witness"]
        items = [bytes.fromhex(x) for x in w]
        keys = set()
        for it in items:
            for p in pushes(it):
                if len(p) == 48:
                    keys.add(p.hex()[:16])
        cands = list(items)
        for it in items:  # pushes inside scripts too
            cands += [p for p in pushes(it) if len(p) > 500]
        for pos, it in enumerate(cands):
            d = parse(it)
            if d:
                d.update(row=r, side=side, pos=pos, comment=e["comment"], keys=sorted(keys),
                         tx=hashlib.sha256(bytes.fromhex(e["tx"])).hexdigest()[:12], index=e["index"],
                         prevouts=hashlib.sha256("".join(e["prevouts"]).encode()).hexdigest()[:12])
                sigs.append(d)
print("rows", len(rows), "stateful signature elements", len(sigs),
      "in success", sum(s["side"] == "success" for s in sigs), "in failure", sum(s["side"] == "failure" for s in sigs))
print("distinct signature bodies", len({s["body"] for s in sigs}))
print("(height,index) pairs:", collections.Counter((s["ind"], s["idx"]) for s in sigs).most_common())
print("distinct auth paths", len({s["auth"] for s in sigs}))
# group by one-time key identity: (leaf height, leaf index, auth path); same auth path => same tree
g = collections.defaultdict(list)
for s in sigs:
    g[(s["ind"], s["idx"], s["auth"])].append(s)
print("distinct one-time leaves (height, index, auth path):", len(g))
reuse = 0
for k, v in sorted(g.items(), key=lambda kv: (kv[0][0], kv[0][1])):
    bodies = {s["body"] for s in v}
    wots = {(s["wots"], s["R"]) for s in v}
    line = "leaf height %d (depth %d) index %d auth %s: %d elements, %d distinct bodies, %d distinct (R,WOTS)" % (
        k[0], 255 - k[0], k[1], k[2], len(v), len(bodies), len(wots))
    print(line)
    for s in v:
        print("    row %3d %-7s pos %d ht=%s keys=%s R=%s.. wots=%s tx=%s in=%s | %s" % (
            s["row"], s["side"], s["pos"], s["ht"], ",".join(s["keys"]), s["R"][:8], s["wots"], s["tx"], s["index"], s["comment"]))
    if len(wots) > 1:
        reuse += 1
print("leaves with more than one distinct (R, WOTS+C) part:", reuse)
