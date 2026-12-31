#!/usr/bin/env python3
"""F0 witness for Candidate B: stateless vectors omit 0-, 47-, 64-, and 304-byte keys.

Checks all 166 rows of verify.csv + verify_long.csv, compiles mutated copies of
verify.c under clang -O2 -fsanitize=address,undefined -fno-sanitize-recover=all -DSLACK=0
in a temporary directory (checkout_dir is never modified), verifies 166/166 pass, and
demonstrates forged stateless acceptance under 64-byte and 304-byte extended keys.
"""

import csv
import os
import subprocess
import sys
import tempfile

csv.field_size_limit(10**7)

REPO = "<CRYPTO_NOTES_OR_REF_REPO:anthropic-000011>"
VEC_DIR = os.path.join(REPO, "notes/000011-bitcoin-upgrade/scripts/vectors")
SHR_DIR = os.path.join(REPO, "notes/000011-bitcoin-upgrade/scripts/shrincs")
sys.path.insert(0, SHR_DIR)
sys.path.insert(0, VEC_DIR)

import shrincs as S

rows = []
for fn in ("verify.csv", "verify_long.csv"):
    with open(os.path.join(VEC_DIR, fn)) as f:
        for line_no, r in enumerate(csv.DictReader(f), 2):
            rows.append((
                fn, line_no,
                bytes.fromhex(r["pubkey"]),
                bytes.fromhex(r["message"]),
                bytes.fromhex(r["ctx"]),
                bytes.fromhex(r["signature"]),
                r["result"] == "TRUE",
                r["comment"],
            ))

sf_bad_pks = sorted({len(r[2]) for r in rows if not r[6] and r[7].startswith("stateful:") and len(r[2]) != 48})
sl_bad_pks = sorted({len(r[2]) for r in rows if not r[6] and r[7].startswith("stateless:") and len(r[2]) != 48})
sf_bad_pks_156 = sorted({len(r[2]) for r in rows if r[0] == "verify.csv" and not r[6] and r[7].startswith("stateful:") and len(r[2]) != 48})
sl_bad_pks_156 = sorted({len(r[2]) for r in rows if r[0] == "verify.csv" and not r[6] and r[7].startswith("stateless:") and len(r[2]) != 48})

print(f"Stateful  invalid pk.n (verify.csv only):  {sf_bad_pks_156}")
print(f"Stateless invalid pk.n (verify.csv only):  {sl_bad_pks_156}")
print(f"Stateful  invalid pk.n (all 166 vectors):  {sf_bad_pks}")
print(f"Stateless invalid pk.n (all 166 vectors):  {sl_bad_pks}")
assert sf_bad_pks == [0, 47, 49, 64, 304, 65584]
assert sl_bad_pks == [32, 49, 65584]
assert sl_bad_pks_156 == [32, 49]

# Take the first valid stateless row from verify.csv and append 16 bytes (64B) or 256 bytes (304B) to pk.
valid_sl = next(r for r in rows if r[6] and r[7].startswith("stateless:"))
_, _, pk0, msg0, ctx0, sig0, _, comment0 = valid_sl
assert S.shrincs_verify(msg0, sig0, ctx0, pk0)
pk_64 = pk0 + bytes(16)
pk_304 = pk0 + bytes(256)
assert not S.shrincs_verify(msg0, sig0, ctx0, pk_64)
assert not S.shrincs_verify(msg0, sig0, ctx0, pk_304)

src = open(os.path.join(VEC_DIR, "verify.c")).read()
OLD_VERIFY = """static int verify(Bytes pk, Bytes msg, Bytes ctx, Bytes sig) {
  if (ctx.n > 255) return 0;
  if (pk.n != 48) return 0;
  if (sig.n == 0) return 0;
  return sig.p[0] == 255 ? stateless(pk.p, msg, ctx, sig) : stateful(pk.p, msg, ctx, sig);
}"""
assert src.count(OLD_VERIFY) == 1

MUTANTS = {
    "baseline": src,
    "sl_accepts_64B_key": src.replace(
        OLD_VERIFY,
        """static int verify(Bytes pk, Bytes msg, Bytes ctx, Bytes sig) {
  if (ctx.n > 255) return 0;
  if (sig.n == 0) return 0;
  if (sig.p[0] == 255) {
    if (pk.n != 48 && pk.n != 64) return 0;
    return stateless(pk.p, msg, ctx, sig);
  }
  if (pk.n != 48) return 0;
  return stateful(pk.p, msg, ctx, sig);
}""",
    ),
    "sl_uint8_pk_len_verify_csv_only": src.replace(
        OLD_VERIFY,
        """static int verify(Bytes pk, Bytes msg, Bytes ctx, Bytes sig) {
  if (ctx.n > 255) return 0;
  if (sig.n == 0) return 0;
  if (sig.p[0] == 255) {
    if ((uint8_t)pk.n != 48) return 0;
    return stateless(pk.p, msg, ctx, sig);
  }
  if (pk.n != 48) return 0;
  return stateful(pk.p, msg, ctx, sig);
}""",
    ),
    "sf_accepts_64B_key_control": src.replace(
        OLD_VERIFY,
        """static int verify(Bytes pk, Bytes msg, Bytes ctx, Bytes sig) {
  if (ctx.n > 255) return 0;
  if (sig.n == 0) return 0;
  if (sig.p[0] == 255) {
    if (pk.n != 48) return 0;
    return stateless(pk.p, msg, ctx, sig);
  }
  if (pk.n != 48 && pk.n != 64) return 0;
  return stateful(pk.p, msg, ctx, sig);
}""",
    ),
}

def csv_line(pk, msg, ctx, sig, expect_true):
    return f"pubkey,message,ctx,signature,result,comment\n{pk.hex()},{msg.hex()},{ctx.hex()},{sig.hex()},{'TRUE' if expect_true else 'FALSE'},witness\n"

with tempfile.TemporaryDirectory() as d:
    for name, code in MUTANTS.items():
        c_path = os.path.join(d, f"{name}.c")
        bin_path = os.path.join(d, name)
        with open(c_path, "w") as f:
            f.write(code)
        cmd = [
            "clang", "-O2", "-g", "-fsanitize=address,undefined", "-fno-sanitize-recover=all",
            "-DSLACK=0", "-I/opt/homebrew/opt/openssl@3/include", "-L/opt/homebrew/opt/openssl@3/lib",
            "-include", os.path.join(VEC_DIR, "checked.h"), c_path, "-lcrypto", "-o", bin_path,
        ]
        subprocess.run(cmd, check=True)
        r1 = subprocess.run([bin_path], stdin=open(os.path.join(VEC_DIR, "verify.csv")), capture_output=True, text=True)
        r2 = subprocess.run([bin_path], stdin=open(os.path.join(VEC_DIR, "verify_long.csv")), capture_output=True, text=True)
        ra64 = subprocess.run([bin_path], input=csv_line(pk_64, msg0, ctx0, sig0, True), capture_output=True, text=True)
        ra304 = subprocess.run([bin_path], input=csv_line(pk_304, msg0, ctx0, sig0, True), capture_output=True, text=True)
        print(
            f"[{name}] verify.csv: rc={r1.returncode} ({r1.stdout.strip()}); "
            f"verify_long.csv: rc={r2.returncode} ({r2.stdout.strip()}); "
            f"accepts_64B_sl_pk={ra64.returncode == 0}; "
            f"accepts_304B_sl_pk={ra304.returncode == 0}"
        )
        if name == "baseline":
            assert r1.returncode == 0 and r2.returncode == 0 and ra64.returncode != 0 and ra304.returncode != 0
        elif name == "sl_accepts_64B_key":
            assert r1.returncode == 0 and r2.returncode == 0 and ra64.returncode == 0
        elif name == "sl_uint8_pk_len_verify_csv_only":
            assert r1.returncode == 0 and r2.returncode != 0 and ra304.returncode == 0
        elif name == "sf_accepts_64B_key_control":
            assert r1.returncode != 0  # stateful IS caught by verify.csv!

print("ALL ASSERTIONS PASSED.")
