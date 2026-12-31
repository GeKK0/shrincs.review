# Reproduces lead L-0016 against the pinned test/functional/test_framework/crypto/p521.py
# (blob 059df675256ef1f5632f3dcf8e0f214987d81d37): does any pinned test fix the
# width of the secret that generate_key derives?
import hashlib, importlib.util, json, sys, types, unittest

PIN = "/work/pin/p521.py"
VECTORS = "/work/pin/p521_schnorr_vectors.json"
SRC = open(PIN).read()
ORIG = "d = int.from_bytes(wide, 'big') % (ORDER - 1) + 1"
assert SRC.count(ORIG) == 1, "the line under test moved"

def load(src, name):
    mod = types.ModuleType(name)
    mod.__file__ = PIN
    exec(compile(src, PIN, "exec"), mod.__dict__)
    return mod

def run_cases(mod):
    """Run the module's own two unittest cases, as the pinned suite does."""
    suite = unittest.TestLoader().loadTestsFromTestCase(mod.TestFrameworkP521)
    res = unittest.TextTestRunner(stream=open("/dev/null", "w"), verbosity=0).run(suite)
    return res.testsRun, len(res.failures), len(res.errors)

def vectors_agree(mod):
    """Check the pinned C++ test's 64 vectors with this module's verifier."""
    rows = json.load(open(VECTORS))
    agree = 0
    for r in rows:
        got = mod.verify_schnorr(bytes.fromhex(r["pubkey"]), bytes.fromhex(r["sig"]),
                                 bytes.fromhex(r["msg"]))
        if bool(got) == bool(r["valid"]):
            agree += 1
    return agree, len(rows)

def widths(mod):
    return [mod.generate_key(bytes([i]))[0].lstrip(b"\x00").__len__() * 8 for i in range(4)], \
           [int.from_bytes(mod.generate_key(bytes([i]))[0], "big").bit_length() for i in range(4)]

MUTANTS = [
    ("pin   (% (ORDER - 1) + 1)", ORIG),
    ("M1    (% (1 << 512) + 1)", "d = int.from_bytes(wide, 'big') % (1 << 512) + 1"),
    ("M2    (% (1 << 256) + 1)", "d = int.from_bytes(wide, 'big') % (1 << 256) + 1"),
    ("M3    (% (1 << 64) + 1)",  "d = int.from_bytes(wide, 'big') % (1 << 64) + 1"),
    ("M4    (% (1 << 8) + 1)",   "d = int.from_bytes(wide, 'big') % (1 << 8) + 1"),
]

print("Does any pinned test fix the width of generate_key's secret?")
print("pinned file: test/functional/test_framework/crypto/p521.py, blob 059df675")
print("the two cases are the module's own TestFrameworkP521; the 64 vectors are")
print("src/test/data/p521_schnorr_vectors.json, blob b7e2538f, read by src/test/p521_tests.cpp")
print()
print("  %-26s %-22s %-18s %s" % ("generate_key's line", "TestFrameworkP521", "vectors agree", "bit length of d, seeds 0-3"))
for name, line in MUTANTS:
    src = SRC.replace(ORIG, line)
    try:
        mod = load(src, "p521_" + name[:2])
        run, fails, errs = run_cases(mod)
        agree, total = vectors_agree(mod)
        _, bits = widths(mod)
        verdict = "%d run, %d failed" % (run, fails + errs)
        print("  %-26s %-22s %-18s %s" % (name, verdict, "%d of %d" % (agree, total), bits))
    except Exception as e:
        print("  %-26s RAISED %s" % (name, type(e).__name__ + ": " + str(e)[:60]))
print()
print("The vectors carry only pubkey, msg, sig and valid, with no secret key field,")
print("so no vector row calls generate_key: their agreement count cannot move.")
