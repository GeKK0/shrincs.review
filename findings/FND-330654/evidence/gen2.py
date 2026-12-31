# Sign messages of 200, 201, 202 and 300 bytes with the pinned reference signer
# (test/functional/test_framework/crypto/shrincs.py, blob 292e9629, the source the vector
# comments name) and write one row per message: pubkey msg ctx sig valid comment.
# The unit tests never verify a message above 201 bytes (the longest vector message is 200
# bytes and the only message mutation appends one zero byte), so a verifier that truncates
# messages at 201 bytes is suite-equivalent yet wrong above that. These rows expose it.
import sys, hashlib
sys.path.insert(0, "/work/py")
import shrincs as S
seed = hashlib.sha256(b"TASK-996354 long-message probe").digest() + bytes(16)
res = S.shrincs_keygen(seed, bytes([S.FXMSS_SHAPE_UNBALANCED, 1]))
if isinstance(res, S.Err):
    raise SystemExit("keygen failed: %r" % (res,))
sk, pk = res
print("keygen ok, pubkey", pk.hex()[:16] + "...")
out = open(sys.argv[1], "w")
for n in (200, 201, 202, 300):
    msg = (hashlib.sha256(b"long-message-%d" % n).digest() * (n // 32 + 1))[:n]
    assert len(msg) == n
    sig = S.shrincs_sign(msg, b"", sk, 0, None)
    if isinstance(sig, S.Err):
        raise SystemExit("sign failed: %r" % (sig,))
    assert S.shrincs_verify(msg, sig, b"", pk) is True, "python verify failed at %d bytes" % n
    out.write(" ".join([pk.hex(), msg.hex(), "-", sig.hex(), "1",
                        "long%d_bytes_state0_python_verified" % n]) + "\n")
    print("signed and python-verified a %d-byte message, sig %d bytes" % (n, len(sig)))
out.close()
