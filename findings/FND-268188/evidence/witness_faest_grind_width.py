#!/usr/bin/env python3
"""Witness for PIN-R4-anthropic-000011: scripts/faest/test.c grinding-width vector/test gap.

Proves that mutating voleith.h L391 so the verifier checks only the top byte chall[15]
(a realistic single-byte grinding check matching standard FAEST-128s w=7 and FAEST-128f w=8,
ignoring grinding bits beyond 8 in chall[14]..chall[12] for grind > 8) — or even clamping
the grinding check at 3 bits (matching wrong_corrections()'s sole tested grind=3 set):
  1. Passes 100% of scripts/faest/test.c (both `./test 7` matching pinned `short.out`
     byte-for-byte, AND ASan+UBSan `./sanitized 9999` and `./sanitized 50`).
  2. Yet accepts malformed signatures with non-zero lower grinding bits that stock
     voleith.h verify() rejects (recompute_challenge() == 0):
     - Under the single-byte chall[15] mutant: on em (tau=16, grind=16, t_open=110)
       (a set explicitly tested in test.c L151), a signature with s->top = 1
       (chall[15] == 0x00, chall[14] == 0x01) is REJECTED by stock verify()
       but ACCEPTED by the mutant (cutting grinding work from 2^16 to 2^8, a 256x loss).
     - Under the 3-bit clamped mutant: even on standard FAEST-128f (aes, 17, 8, 108),
       a signature with s->top = 1 (top 7 bits 0, bit 0 of chall[15] == 1) is REJECTED
       by stock verify() but ACCEPTED by the mutant (cutting grinding from 2^8 to 2^3, 32x loss).
"""
import os
import shutil
import subprocess
import tempfile

REPO = "<LOCAL_PATH>"
FAEST_DIR = f"{REPO}/notes/000011-bitcoin-upgrade/scripts/faest"
OPENSSL_FLAGS = ["-I/opt/homebrew/opt/openssl@3/include", "-L/opt/homebrew/opt/openssl@3/lib", "-lcrypto"]

OLD_LINE = "if (load64(chall + 8) >> (64 - s->grind) || opening_size(s, chall, &o) > s->t_open) return 0;"
MUTANTS = {
    "stock": OLD_LINE,
    "single_byte_grind_check": "if ((s->grind < 8 ? (chall[15] >> (8 - s->grind)) : chall[15]) || opening_size(s, chall, &o) > s->t_open) return 0;",
    "clamped_3bit_grind_check": "if ((load64(chall + 8) >> (64 - (s->grind < 3 ? s->grind : 3))) || opening_size(s, chall, &o) > s->t_open) return 0;",
}

PROBE_C = r'''
#include "voleith.h"
int main(void) {
  primitives_init();
  relations_init();
  u8 sig[MAX_SIGNATURE], secret[48], key[96], msg_buf[32] = {1}, rho[16] = {2}, out_chall[16];
  span msg = {msg_buf, 32};
  witness w;

  // Case 1: em (16, 16, 110) — explicitly tested in test.c L151.
  // Set s->top = 1 -> top 15 bits of chall are 0 (chall[15] == 0x00), 16th grinding bit (chall[14] bit 0) == 1.
  scheme *s16 = scheme_new(RELATIONS + 1, 16, 16, 110);
  test_key(s16->rel, 0, secret, key, &w);
  s16->top = 1;
  sign(s16, sig, &w, key, msg, rho, 0);
  int ok16 = verify(s16, sig, key, msg);
  int mal16 = !recompute_challenge(s16, sig, key, msg, out_chall);
  printf("CASE1 em(16,16,110) top=1 chall[14..15]=%02x%02x verify=%d malformed=%d\n",
         sig[s16->chall_at + 14], sig[s16->chall_at + 15], ok16, mal16);
  scheme_free(s16);

  // Case 2: standard FAEST-128f aes (17, 8, 108) — explicitly tested in test.c L149.
  // Set s->top = 1 -> top 7 bits of chall are 0, 8th grinding bit (chall[15] bit 0) == 1.
  scheme *s8 = scheme_new(RELATIONS + 0, 17, 8, 108);
  test_key(s8->rel, 0, secret, key, &w);
  s8->top = 1;
  sign(s8, sig, &w, key, msg, rho, 0);
  int ok8 = verify(s8, sig, key, msg);
  int mal8 = !recompute_challenge(s8, sig, key, msg, out_chall);
  printf("CASE2 aes(17,8,108) top=1 chall[14..15]=%02x%02x verify=%d malformed=%d\n",
         sig[s8->chall_at + 14], sig[s8->chall_at + 15], ok8, mal8);
  scheme_free(s8);
  return 0;
}
'''

V_ORIG = open(f"{FAEST_DIR}/voleith.h").read()
assert V_ORIG.count(OLD_LINE) == 1
SHORT_OUT = open(f"{FAEST_DIR}/short.out").read()

with tempfile.TemporaryDirectory() as d:
    for f in os.listdir(FAEST_DIR):
        p = os.path.join(FAEST_DIR, f)
        if os.path.isfile(p):
            shutil.copy2(p, d)
    subprocess.run(
        ["python3", "crt.py", "11", "7", "17", "8", "13", "10", "19", "3", "17", "12", "16", "1", "16", "16", "8", "16"],
        cwd=d, check=True,
    )
    open(f"{d}/probe.c", "w").write(PROBE_C)

    for name, repl in MUTANTS.items():
        open(f"{d}/voleith.h", "w").write(V_ORIG.replace(OLD_LINE, repl, 1))
        subprocess.run(["cc", "-w", "-O2", "-DPORTABLE", "test.c", *OPENSSL_FLAGS, "-o", "test_bin"], cwd=d, check=True)
        subprocess.run(
            [
                "cc", "-w", "-O2", "-DPORTABLE", "-fsanitize=address,undefined",
                "-fno-sanitize=pointer-overflow,alignment,null,object-size", "-fno-sanitize-recover=all",
                "test.c", *OPENSSL_FLAGS, "-o", "san_bin",
            ],
            cwd=d, check=True,
        )
        subprocess.run(["cc", "-w", "-O2", "-DPORTABLE", "probe.c", *OPENSSL_FLAGS, "-o", "probe_bin"], cwd=d, check=True)

        # 1. Exact mutants.toml test.own + test.saved: ./test 7 == short.out byte-for-byte!
        r7 = subprocess.run(["./test_bin", "7"], cwd=d, capture_output=True, text=True, check=True)
        assert r7.stdout == SHORT_OUT, f"{name}: ./test 7 output differed from short.out!"
        # 2. Exact mutants.toml test.sanitize: ./sanitized 9999
        rs = subprocess.run(["./san_bin", "9999"], cwd=d, capture_output=True, text=True, check=True)
        # 3. Run malformed-grinding probe
        rp = subprocess.run(["./probe_bin"], cwd=d, capture_output=True, text=True, check=True)
        print(f"[{name}] ./test 7 == short.out (exact byte match) | ./sanitized 9999 == PASS")
        for line in rp.stdout.strip().splitlines():
            print(f"    {line}")
        if name == "stock":
            assert "CASE1" in rp.stdout and "verify=0 malformed=1" in rp.stdout.splitlines()[0]
            assert "CASE2" in rp.stdout and "verify=0 malformed=1" in rp.stdout.splitlines()[1]
        elif name == "single_byte_grind_check":
            assert "verify=1 malformed=0" in rp.stdout.splitlines()[0]
            assert "verify=0 malformed=1" in rp.stdout.splitlines()[1]
        elif name == "clamped_3bit_grind_check":
            assert "verify=1 malformed=0" in rp.stdout.splitlines()[0]
            assert "verify=1 malformed=0" in rp.stdout.splitlines()[1]

print("WITNESS_OK: all assertions passed")
