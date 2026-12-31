"""Run from bip-0360/ref-impl/common/tests/data with Python 3."""
import json
from hashlib import sha256
from pathlib import Path


def tagged(tag, data):
    return sha256(sha256(tag).digest() * 2 + data).digest()


def build(tree, depth=0, path=0):
    if isinstance(tree, dict):
        v = tree["leafVersion"]
        s = bytes.fromhex(tree["script"])
        assert v % 2 == 0 and len(s) < 253
        h = tagged(b"TapLeaf", bytes([v, len(s)]) + s)
        return h, [(tree, path, bytes([v + 1]))]
    left, right = tree
    a, la = build(left, depth + 1, path)
    b, lb = build(right, depth + 1, path + 2**depth)
    root = tagged(b"TapBranch", min(a, b) + max(a, b))
    return root, [(leaf, p, c + sibling) for rows, sibling in ((la, b), (lb, a))
                  for leaf, p, c in rows]


for name in ("p2mr_construction.json", "p2mr_pqc_construction.json"):
    print(name)
    count = triples = 0
    paths = []
    for case in json.loads(Path(name).read_bytes())["test_vectors"]:
        expected = case["expected"]
        if "error" in expected:
            continue
        tree = case["given"]["scriptTree"]
        root, rows = build(tree)
        assert root.hex() == case["intermediary"]["merkleRoot"]
        assert "5220" + root.hex() == expected["scriptPubKey"]
        assert [c.hex() for _, _, c in rows] == expected["scriptPathControlBlocks"]
        count += 1
        paths.extend(p for _, p, _ in rows)
        if len(rows) == 3:
            triples += 1
            a, b, c = [leaf for leaf, _, _ in rows]
            assert [a["id"], b["id"], c["id"]] == [0, 1, 2]
            assert build([a, [b, c]]) == (root, rows)
            print(case["id"], root.hex(), [(p, len(x)) for _, p, x in rows])
            if case["id"] == "p2mr_three_leaf_alternative":
                other, alt = build([[a, b], c])
                assert other != root
                print("regrouped", other.hex(), [(p, len(x)) for _, p, x in alt])
    print(count, triples, len(paths), sorted(set(paths)))

seen = set()
selected = []
for group in json.loads(Path("p2mr_spending.json").read_bytes())["scriptPathSpending"]:
    for row in group["inputSpending"]:
        given = row["given"]
        root, leaves = build(given["scriptTree"])
        spk = group["given"]["utxosSpent"][given["txinIndex"]]["scriptPubKey"]
        assert spk == "5220" + root.hex()
        [(path, block)] = [(p, c) for leaf, p, c in leaves if leaf["id"] == given["leafId"]]
        assert block.hex() == row["intermediary"]["controlBlock"]
        selected.append(path)
        seen.add(root)
print(len(selected), "input matches", len(seen), "distinct roots", selected)
