# Beyond the lead's own lines: does the pinned node verifier notice a secret
# that generate_key derived with a narrowed modulus?
import hashlib, types

PIN = "/work/pin/p521.py"
SRC = open(PIN).read()
WIDTH = "d = int.from_bytes(wide, 'big') % (ORDER - 1) + 1"

def load(src):
    m = types.ModuleType("p"); m.__file__ = PIN
    exec(compile(src, PIN, "exec"), m.__dict__)
    return m

variants = [
    ("pin-520bit", SRC),
    ("narrowed-8bit", SRC.replace(WIDTH, "d = int.from_bytes(wide, 'big') % (1 << 8) + 1")),
    ("narrowed-64bit", SRC.replace(WIDTH, "d = int.from_bytes(wide, 'big') % (1 << 64) + 1")),
]
lines = []
for name, src in variants:
    mod = load(src)
    for i in range(2):
        seed = bytes([i])
        seckey, pubkey = mod.generate_key(seed)
        msg = hashlib.sha256(seed).digest()
        sig = mod.sign_schnorr(seckey, msg)
        d = int.from_bytes(seckey, "big")
        label = "%s/seed%d(d=%dbit)" % (name, i, d.bit_length())
        lines.append("%s %s %s %s" % (label, msg.hex(), sig.hex(), pubkey.hex()))
        assert mod.verify_schnorr(pubkey, sig, msg), "python verifier disagreed"
open("/work/repro/beyond_input.txt", "w").write("\n".join(lines) + "\n")
print("Signatures made by the pinned Python signer, keys from generate_key:")
for l in lines:
    print("  " + l.split()[0])
print()
print("The pinned Python verifier accepts all of them. Now the node's own C++ verifier:")
