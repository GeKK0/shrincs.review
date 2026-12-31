"""Regenerate key a of hashstone feature_tapscript_c2.py (ShrincsKey(b"a"), depth 24, L121-133, L238, L245-246)
with the pinned reference test_framework/crypto/shrincs.py (blob 292e9629), and check it against the five
pq_script_assets.json rows whose stateful signature sits at leaf height 232, index 1 (rows 3, 19, 20, 37, 38).
Own code; the reference module is loaded from its file path. usage:
python3 -I regen.py <shrincs.py path> <pq_script_assets.json path>"""
import hashlib
import importlib.util
import json
import sys

spec = importlib.util.spec_from_file_location("ref_shrincs", sys.argv[1])
ref = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ref)
rows = json.load(open(sys.argv[2]))
CTX = b"bitcoin/tapscript"  # feature_tapscript_c2.py L95

sk, pk = ref.shrincs_keygen(hashlib.sha384(b"a").digest(), bytes([0, 24]))
print("key a pubkey:", pk.hex())
print("leaf_select(unbalanced 24, counter 22):", ref.shrincs_sf_leaf_select(bytes([0, 24]), 22))
print("leaf_select(unbalanced 24, counter 20):", ref.shrincs_sf_leaf_select(bytes([0, 24]), 20))

S = 1 + 16 + 3 + 2 + 512 + 23 * 16  # SignatureSize(232): depth 23, (23 + 7) // 8 = 3-byte index
print("SignatureSize(232) =", S)


def sig_of(row):
    e = rows[row]
    side = e.get("success") or e.get("failure")
    w = [bytes.fromhex(x) for x in side["witness"]]
    sigs = [x for x in w if len(x) in (S, S + 1) and x[0] == 232]
    assert len(sigs) == 1, (row, [len(x) for x in w])
    script_has_pk = any(pk in x for x in w)
    return sigs[0], script_has_pk, ("success" if "success" in e else "failure"), e.get("error"), e["comment"]


calib = ref.shrincs_sign(bytes(32), CTX, sk, 22, None)
print("calibration sign(bytes(32), counter 22): %d bytes, verify=%s" % (len(calib), ref.shrincs_verify(bytes(32), calib, CTX, pk)))
auth0 = None
for row in (3, 19, 20, 37, 38):
    s, has_pk, side, err, comment = sig_of(row)
    body = s[:S]
    ht = s[S:].hex() or "none"
    auth = body[1 + 16 + 3 + 2 + 512:]
    auth0 = auth0 or auth
    print("row %d %s err=%r ht=%s key a in witness=%s indicator=%d index=%d R=%s auth_path_sha256=%s same_auth_as_row3=%s wots_sha256=%s | %s" % (
        row, side, err, ht, has_pk, body[0], int.from_bytes(body[17:20], "big"), body[1:17].hex()[:16], hashlib.sha256(auth).hexdigest()[:16],
        auth == auth0, hashlib.sha256(body[22:534]).hexdigest()[:16], comment))
    if row == 3:
        print("  row 3 signature == reference sign(bytes(32), CTX, key a, counter 22):", body == calib,
              "; verifies on bytes(32):", ref.shrincs_verify(bytes(32), body, CTX, pk))

# Key deep of feature_tapscript_c2.py L240: ShrincsKey(b"deep", depth=255); rows 9 and 11 (L351, L353, counter 254).
skd, pkd = ref.shrincs_keygen(hashlib.sha384(b"deep").digest(), bytes([0, 255]))
print("key deep pubkey:", pkd.hex())
print("leaf_select(unbalanced 255, counter 254):", ref.shrincs_sf_leaf_select(bytes([0, 255]), 254))
for row in (9, 11):
    e = rows[row]
    side = e.get("success") or e.get("failure")
    w = [bytes.fromhex(x) for x in side["witness"]]
    print("row %d: key deep in witness=%s, signature lengths %s | %s" % (row, any(pkd in x for x in w), [len(x) for x in w if len(x) > 1000], e["comment"]))
