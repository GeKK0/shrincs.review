# Probe files for the escape pairs: one file per pair, one row per valid vector with that
# key bit set. The pinned verifier must reject every row (the key no longer matches the
# signature); a key-drop mutant that ignores the bit sees the original key and accepts.
import json
d = json.load(open("/work/hs/src/test/data/shrincs_vectors.json"))
valid = [(i, v) for i, v in enumerate(d) if v["valid"]]
escapes = [(0, 0), (0, 3), (1, 1), (35, 6), (43, 3), (43, 4), (47, 3)]
for (p, b) in escapes:
    with open("/work/t/probe_%d_%d.txt" % (p, b), "w") as f:
        for i, v in valid:
            pk = bytearray(bytes.fromhex(v["pubkey"]))
            pk[p] |= 1 << b
            f.write(" ".join([pk.hex(), v["msg"] or "-", v["ctx"] or "-", v["sig"] or "-",
                              "0", "probe_p%d_b%d_vec%d" % (p, b, i)]) + "\n")
    print("probe_%d_%d.txt: %d rows" % (p, b, len(valid)))
