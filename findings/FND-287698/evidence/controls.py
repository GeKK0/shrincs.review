# Are the two oracles blind? Three mutations against the same two pinned cases
# and the same 64 pinned vectors.
import json, types, unittest

PIN = "/work/pin/p521.py"
SRC = open(PIN).read()
V_CHAL = "tagged_hash(\"P521Schnorr/challenge\", sig[:ELEMENT_SIZE] + pubkey + msg), 'big')"
S_CHAL = "tagged_hash(\"P521Schnorr/challenge\", r + pubkey + msg), 'big')"
WIDTH  = "d = int.from_bytes(wide, 'big') % (ORDER - 1) + 1"
MUL    = "    for i in reversed(range(k.bit_length())):"
for frag in (V_CHAL, S_CHAL, WIDTH, MUL):
    assert SRC.count(frag) == 1, "fragment moved: " + frag[:40]

def load(src):
    mod = types.ModuleType("p521_c"); mod.__file__ = PIN
    exec(compile(src, PIN, "exec"), mod.__dict__)
    return mod

def run_cases(mod):
    suite = unittest.TestLoader().loadTestsFromTestCase(mod.TestFrameworkP521)
    res = unittest.TextTestRunner(stream=open("/dev/null", "w"), verbosity=0).run(suite)
    names = sorted(t[0].id().rsplit(".", 1)[-1] for t in res.failures + res.errors)
    return "%d run, %d failed%s" % (res.testsRun, len(res.failures) + len(res.errors),
                                    (" (" + ",".join(names) + ")") if names else "")

def vectors(mod):
    rows = json.load(open("/work/pin/p521_schnorr_vectors.json")); a = 0
    for r in rows:
        try:
            got = mod.verify_schnorr(bytes.fromhex(r["pubkey"]), bytes.fromhex(r["sig"]), bytes.fromhex(r["msg"]))
        except Exception:
            got = None
        if bool(got) == bool(r["valid"]): a += 1
    return "%d of %d" % (a, len(rows))

CASES = [
    ("pin, unchanged", SRC),
    ("A  challenge >> 8 in verify AND sign (self-consistent)",
     SRC.replace(V_CHAL, V_CHAL + " >> 8").replace(S_CHAL, S_CHAL + " >> 8")),
    ("B  point_mul drops the scalar's top bit",
     SRC.replace(MUL, "    for i in reversed(range(max(0, k.bit_length() - 1))):")),
    ("C  generate_key's secret narrowed to 8 bits",
     SRC.replace(WIDTH, "d = int.from_bytes(wide, 'big') % (1 << 8) + 1")),
]
print("  %-54s %-34s %s" % ("mutation", "TestFrameworkP521", "64 pinned vectors"))
for name, src in CASES:
    assert src != SRC or name == "pin, unchanged"
    try:
        mod = load(src)
        print("  %-54s %-34s %s" % (name, run_cases(mod), vectors(mod)))
    except Exception as e:
        print("  %-54s RAISED %s" % (name, type(e).__name__))
