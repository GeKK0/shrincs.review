#!/usr/bin/env python3
"""F0 witness for Candidate A: stateless wrong-root vectors omit 9 of 16 sl_root bytes.

Checks all 166 rows of verify.csv + verify_long.csv, compiles two mutated copies of
verify.c under clang -O2 -fsanitize=address,undefined -fno-sanitize-recover=all -DSLACK=0
in a temporary directory (checkout_dir is never modified), verifies 166/166 pass, and
demonstrates forged stateless acceptance under a wrong sl_root.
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
from build import build, flip, stateless

# 1. Inspect every stateless FALSE row in verify.csv + verify_long.csv that reaches the final root check.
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

isolated_sl_bytes = set()
all_sl_wrong_root = []
for fn, line_no, pk, msg, ctx, sig, res, comment in rows:
    if res or len(pk) != 48 or len(ctx) > 255 or len(sig) != 5777 or sig[0] != 255:
        continue
    pk_seed, sl_root, sf_root = pk[:16], pk[16:32], pk[32:48]
    M_prime = S.encode_message(ctx, sf_root + msg)
    r_bytes = sig[1:17]
    digest, idx_tree, idx_leaf = S.slh_dsa_digest_message(r_bytes, pk_seed, sl_root, M_prime)
    fors_sig = sig[17 : 17 + S.FORS_SIGNATURE_SIZE]
    pk_fors = S.fors_pubkey_from_sig(fors_sig, digest, pk_seed, 0, idx_tree, idx_leaf)
    ht_sig = sig[17 + S.FORS_SIGNATURE_SIZE :]
    recomputed = S.hypertree_root_from_sig(ht_sig, pk_fors, pk_seed, idx_tree, idx_leaf)
    diffs = [i for i in range(16) if recomputed[i] != sl_root[i]]
    all_sl_wrong_root.append((fn, line_no, diffs, comment))
    if len(diffs) == 1:
        isolated_sl_bytes.add(diffs[0])

print(f"Total vectors: {len(rows)} (verify.csv + verify_long.csv)")
print(f"Stateless FALSE rows reaching final sl_root compare: {len(all_sl_wrong_root)}")
for fn, line_no, diffs, comment in all_sl_wrong_root:
    print(f"  {fn}:{line_no} diff_bytes={diffs} | {comment}")
uncovered = sorted(set(range(16)) - isolated_sl_bytes)
# Also check exact set of bytes covered by 1-byte and 2-byte diff rows:
small_diff_bytes = sorted({b for _, _, diffs, _ in all_sl_wrong_root if len(diffs) <= 2 for b in diffs})
never_in_small = sorted(set(range(16)) - set(small_diff_bytes))
print(f"Single-byte isolated sl_root positions ({len(isolated_sl_bytes)}/16): {sorted(isolated_sl_bytes)}")
print(f"All positions in <=2-byte diff rows ({len(small_diff_bytes)}/16): {small_diff_bytes}")
print(f"Never isolated or in <=2-byte diff rows ({len(never_in_small)}/16): {never_in_small}")
assert sorted(isolated_sl_bytes) == [0, 5, 10, 15]
assert small_diff_bytes == [0, 3, 5, 7, 10, 11, 15]
assert never_in_small == [1, 2, 4, 6, 8, 9, 12, 13, 14]

# 2. Build a forged stateless vector differing ONLY in bytes 8..9 (for Mutant 1) and in all 9 uncovered bytes (for Mutant 2).
forge_pk_16b, forge_msg_16b, forge_ctx_16b, forge_sig_16b = build(
    stateless, "witness: wrong sl_root in bytes 8..9", claim=lambda r: flip(r, 8, 9)
)
forge_pk_9b, forge_msg_9b, forge_ctx_9b, forge_sig_9b = build(
    stateless, "witness: wrong sl_root in 9 uncovered bytes", claim=lambda r: flip(r, *never_in_small)
)
assert not S.shrincs_verify(forge_msg_16b, forge_sig_16b, forge_ctx_16b, forge_pk_16b)
assert not S.shrincs_verify(forge_msg_9b, forge_sig_9b, forge_ctx_9b, forge_pk_9b)

# 3. Compile baseline + mutants of verify.c with ASan+UBSan and verify against verify.csv, verify_long.csv, and forgeries.
src = open(os.path.join(VEC_DIR, "verify.c")).read()
OLD_SL = "return memcmp(node, pk + 16, 16) == 0;"
OLD_SF = "return memcmp(node, pk + 32, 16) == 0;"
assert src.count(OLD_SL) == 1 and src.count(OLD_SF) == 1

MUTANTS = {
    "baseline": src,
    "sl_skip_words_8_9_and_12_13": src.replace(
        OLD_SL,
        "return !(memcmp(node, pk + 16, 8) | memcmp(node + 10, pk + 26, 2) | memcmp(node + 14, pk + 30, 2));",
    ),
    "sl_skip_all_9_uncovered_bytes": src.replace(
        OLD_SL,
        "static const int idx[7] = {0, 3, 5, 7, 10, 11, 15}; "
        "for (int k = 0; k < 7; k++) if (node[idx[k]] != pk[16 + idx[k]]) return 0; return 1;",
    ),
    "sf_skip_words_8_9_and_12_13_control": src.replace(
        OLD_SF,
        "return !(memcmp(node, pk + 32, 8) | memcmp(node + 10, pk + 42, 2) | memcmp(node + 14, pk + 46, 2));",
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
        rf1 = subprocess.run([bin_path], input=csv_line(forge_pk_16b, forge_msg_16b, forge_ctx_16b, forge_sig_16b, True), capture_output=True, text=True)
        rf2 = subprocess.run([bin_path], input=csv_line(forge_pk_9b, forge_msg_9b, forge_ctx_9b, forge_sig_9b, True), capture_output=True, text=True)
        print(
            f"[{name}] verify.csv: rc={r1.returncode} ({r1.stdout.strip()}); "
            f"verify_long.csv: rc={r2.returncode} ({r2.stdout.strip()}); "
            f"accepts_2B_forgery(8..9)={rf1.returncode == 0}; "
            f"accepts_9B_forgery(72b)={rf2.returncode == 0}"
        )
        if name == "baseline":
            assert r1.returncode == 0 and r2.returncode == 0 and rf1.returncode != 0 and rf2.returncode != 0
        elif name == "sl_skip_words_8_9_and_12_13":
            assert r1.returncode == 0 and r2.returncode == 0 and rf1.returncode == 0
        elif name == "sl_skip_all_9_uncovered_bytes":
            assert r1.returncode == 0 and r2.returncode == 0 and rf1.returncode == 0 and rf2.returncode == 0
        elif name == "sf_skip_words_8_9_and_12_13_control":
            assert r1.returncode != 0  # stateful IS caught by verify.csv!

print("ALL ASSERTIONS PASSED.")
