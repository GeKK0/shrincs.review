"""Second grouping of the stateful SHRINCS signatures of pq_script_assets.json: by (leaf height, leaf index,
authentication path without its last byte), so that a signature published with its last byte altered still
groups with its leaf. Reports the byte-level differences between members of a group.
usage: python3 -I census2.py pq_script_assets.json"""
import collections
import json
import sys

N = 16


def sigsize(ind):
    depth = 255 - ind
    return 1 + N + (min(depth, 32) + 7) // 8 + 2 + 32 * N + depth * N


rows = json.load(open(sys.argv[1]))
g = collections.defaultdict(list)
for r, e in enumerate(rows):
    side = "success" if "success" in e else "failure"
    for it in (bytes.fromhex(x) for x in e[side]["witness"]):
        if len(it) < 2 or it[0] == 255:
            continue
        s = sigsize(it[0])
        if len(it) not in (s, s + 1):
            continue
        body = it[:s]
        depth = 255 - body[0]
        isz = (min(depth, 32) + 7) // 8
        idx = int.from_bytes(body[1 + N:1 + N + isz], "big")
        auth = body[1 + N + isz + 2 + 512:]
        g[(body[0], idx, auth[:-1])].append((r, side, e.get("error"), e["comment"], body))
for (ind, idx, _), v in g.items():
    if len(v) < 2:
        continue
    print("leaf height %d (depth %d) index %d: %d signatures" % (ind, 255 - ind, idx, len(v)))
    b0 = v[0][4]
    for r, side, err, comment, body in v:
        diff = [i for i in range(len(body)) if body[i] != b0[i]]
        isz = (min(255 - ind, 32) + 7) // 8
        wots_lo, wots_hi = 1 + N + isz + 2, 1 + N + isz + 2 + 512
        print("  row %d %s err=%r: %d bytes differ from row %d; in R %d, grind %d, WOTS+C %d, auth path %d (last byte %s) | %s" % (
            r, side, err, len(diff), v[0][0],
            sum(1 <= i < 1 + N for i in diff), sum(wots_lo - 2 <= i < wots_lo for i in diff),
            sum(wots_lo <= i < wots_hi for i in diff), sum(i >= wots_hi for i in diff),
            "differs" if len(body) - 1 in diff else "same", comment))
