#!/usr/bin/env python3
"""Witness for PIN-R4-anthropic-000011: verify.csv / verify_long.csv zero-root early-return vector gap.

Proves that mutating verify.c's wrapper early-returns (L128 ctx.n > 255 and L130 sig.n == 0)
to return an all-zero root compared against pk+32 (the exact failure mode generate.py L181-188
and faults.py L103-114 target for 4 inner checks):
  1. Passes 156/156 rows of verify.csv AND 10/10 rows of verify_long.csv (166/166 total),
     including under AddressSanitizer + UBSan with -DSLACK=0 -include checked.h.
  2. Accepts zero-work forgeries on arbitrary messages under a valid single-mode public key
     whose unused stateful root is zero (the exact key from verify.csv row 'stateless: unused root is zero')
     via an empty signature (L130 mutant) or a 256-byte context (L128 mutant), which stock verify.c rejects.
"""
import csv
import os
import subprocess
import sys
import tempfile

csv.field_size_limit(10**7)

REPO = "<LOCAL_PATH>"
VEC_DIR = f"{REPO}/notes/000011-bitcoin-upgrade/scripts/vectors"
VERIFY_C = open(f"{VEC_DIR}/verify.c").read()
OPENSSL_FLAGS = ["-I/opt/homebrew/opt/openssl@3/include", "-L/opt/homebrew/opt/openssl@3/lib", "-lcrypto"]

# Grab the exact valid stateless-only pubkey (sf_root = 0^16) from verify.csv
valid_zero_sf_pk = None
with open(f"{VEC_DIR}/verify.csv") as f:
    for r in csv.DictReader(f):
        if r["comment"] == "stateless: unused root is zero":
            valid_zero_sf_pk = r["pubkey"]
            assert r["result"] == "TRUE"
            assert valid_zero_sf_pk[64:96] == "00" * 16
            break
assert valid_zero_sf_pk is not None

FORGED_MSG = b"forged spend on arbitrary message with zero secret key".hex()
FORGERY_ROWS = [
    ("empty_sig_on_zero_sf_pk", valid_zero_sf_pk, FORGED_MSG, "", ""),
    ("ctx256_on_zero_sf_pk", valid_zero_sf_pk, FORGED_MSG, "00" * 256, "ff"),
]

MUTANTS = {
    "stock": VERIFY_C,
    "zero_root_on_empty_sig_L130": VERIFY_C.replace(
        "if (sig.n == 0) return 0;",
        "if (sig.n == 0) return !memcmp(pk.p + 32, zeros, 16);",
        1,
    ),
    "zero_root_on_ctx_gt_255_L128": VERIFY_C.replace(
        "if (ctx.n > 255) return 0;",
        "if (ctx.n > 255) return pk.n == 48 && !memcmp(pk.p + 32, zeros, 16);",
        1,
    ),
    "zero_root_on_both_L128_L130": VERIFY_C.replace(
        "if (ctx.n > 255) return 0;",
        "if (ctx.n > 255) return pk.n == 48 && !memcmp(pk.p + 32, zeros, 16);",
        1,
    ).replace(
        "if (sig.n == 0) return 0;",
        "if (sig.n == 0) return !memcmp(pk.p + 32, zeros, 16);",
        1,
    ),
}

with tempfile.TemporaryDirectory() as d:
    for name, src in MUTANTS.items():
        bin_fast = f"{d}/{name}_fast"
        bin_san = f"{d}/{name}_san"
        subprocess.run(["cc", "-w", "-O2", "-xc", "-", *OPENSSL_FLAGS, "-o", bin_fast], input=src, text=True, check=True)
        subprocess.run(
            [
                "cc", "-w", "-O1", "-fsanitize=address,undefined", "-fno-sanitize-recover=all",
                "-DSLACK=0", "-include", f"{VEC_DIR}/checked.h", "-xc", "-", *OPENSSL_FLAGS, "-o", bin_san,
            ],
            input=src, text=True, check=True,
        )
        r1 = subprocess.run([bin_fast], stdin=open(f"{VEC_DIR}/verify.csv"), capture_output=True, text=True)
        r2 = subprocess.run([bin_fast], stdin=open(f"{VEC_DIR}/verify_long.csv"), capture_output=True, text=True)
        s1 = subprocess.run([bin_san], stdin=open(f"{VEC_DIR}/verify.csv"), capture_output=True, text=True)
        s2 = subprocess.run([bin_san], stdin=open(f"{VEC_DIR}/verify_long.csv"), capture_output=True, text=True)
        assert r1.returncode == 0 and r2.returncode == 0, f"{name} failed fast vectors"
        assert s1.returncode == 0 and s2.returncode == 0, f"{name} failed sanitized vectors: {s1.stderr} {s2.stderr}"
        print(f"[{name}] verify.csv: {r1.stdout.strip()} | verify_long.csv: {r2.stdout.strip()} | ASan+UBSan: PASS (166/166)")

        # Check forged inputs (CSV asks for result=TRUE; rc==0 means verifier ACCEPTED the forgery!)
        for fname, pk, msg, ctx, sig in FORGERY_ROWS:
            csv_in = f"pubkey,message,ctx,signature,result,comment\n{pk},{msg},{ctx},{sig},TRUE,{fname}\n"
            rf = subprocess.run([bin_fast], input=csv_in, capture_output=True, text=True)
            accepted = (rf.returncode == 0)
            print(f"    forgery {fname:26s}: {'ACCEPTED (FORGED!)' if accepted else 'rejected'}")
            if name == "stock":
                assert not accepted, f"stock unexpectedly accepted {fname}"
            elif name == "zero_root_on_empty_sig_L130" and fname == "empty_sig_on_zero_sf_pk":
                assert accepted
            elif name == "zero_root_on_ctx_gt_255_L128" and fname == "ctx256_on_zero_sf_pk":
                assert accepted
            elif name == "zero_root_on_both_L128_L130":
                assert accepted

print("WITNESS_OK: all assertions passed")
