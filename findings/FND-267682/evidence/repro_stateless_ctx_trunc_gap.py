#!/usr/bin/env python3
"""Standalone witness: verify.csv and verify_long.csv omit any stateless 256-byte context-truncation vector.

generate.py L108-114 constructs 'context of 256 bytes signed as its first 255' only for stateful
(verify.csv row 91), omitting the stateless counterpart from both verify.csv (156 rows) and
verify_long.csv (10 rows). A faulty verify.c that silently truncates ctx.n > 255 to 255 bytes on
stateless signatures passes 156/156 verify.csv and 10/10 verify_long.csv, yet falsely accepts a
stateless signature verified against a 256-byte context that was signed for only its first 255 bytes.
"""
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("crypto-notes")
VEC_DIR = REPO / "notes/000011-bitcoin-upgrade/scripts/vectors"
sys.path.insert(0, str(REPO / "notes/000011-bitcoin-upgrade/scripts/shrincs"))
import shrincs


def compile_verifier(src_text: str, out_path: Path):
    cmd = [
        "clang",
        "-w",
        "-O1",
        "-I/opt/homebrew/opt/openssl/include",
        "-L/opt/homebrew/opt/openssl/lib",
        "-xc",
        "-",
        "-lcrypto",
        "-o",
        str(out_path),
    ]
    subprocess.run(cmd, input=src_text, text=True, check=True)


def run_csv(bin_path: Path, csv_path: Path):
    return subprocess.run([str(bin_path)], stdin=open(csv_path, "rb"), capture_output=True, text=True)


def main():
    orig_src = (VEC_DIR / "verify.c").read_text()
    target = "if (ctx.n > 255) return 0;"
    mutant = "if (ctx.n > 255) { if (sig.n && sig.p[0] == 255) ctx.n = 255; else return 0; }"
    assert orig_src.count(target) == 1
    mut_src = orig_src.replace(target, mutant)

    with tempfile.TemporaryDirectory() as tmp:
        tmp_path = Path(tmp)
        stock_bin = tmp_path / "verify_stock"
        mut_bin = tmp_path / "verify_mutant"
        compile_verifier(orig_src, stock_bin)
        compile_verifier(mut_src, mut_bin)

        # 1. Both stock and mutant pass 100% of verify.csv (156 rows) and verify_long.csv (10 rows).
        for name in ("verify.csv", "verify_long.csv"):
            p = VEC_DIR / name
            r_stock = run_csv(stock_bin, p)
            r_mut = run_csv(mut_bin, p)
            print(f"{name:16s} stock={r_stock.returncode} ({r_stock.stdout.strip()}) | mutant={r_mut.returncode} ({r_mut.stdout.strip()})")
            assert r_stock.returncode == 0 and r_mut.returncode == 0

        # 2. Construct an invalid stateless vector: ctx=256 bytes, signed for ctx[:255] (first 255 bytes).
        seed = bytes(range(48))
        sk, pk = shrincs.shrincs_keygen(seed, bytes([0, 1]))
        msg = bytes(i % 256 for i in range(32))
        ctx256 = bytes(i % 256 for i in range(256))
        sig_255 = shrincs.shrincs_sign(msg, ctx256[:255], sk, None, None)
        assert shrincs.shrincs_verify(msg, sig_255, ctx256[:255], pk) is True
        assert shrincs.shrincs_verify(msg, sig_255, ctx256, pk) is False

        probe_csv = tmp_path / "probe.csv"
        probe_csv.write_text(
            "pubkey,message,ctx,signature,result,comment\n"
            f"{pk.hex()},{msg.hex()},{ctx256.hex()},{sig_255.hex()},FALSE,stateless: context of 256 bytes signed as its first 255\n"
        )
        p_stock = run_csv(stock_bin, probe_csv)
        p_mut = run_csv(mut_bin, probe_csv)
        print(f"probe(256B ctx)  stock rc={p_stock.returncode} (correctly rejects) | mutant rc={p_mut.returncode} ({p_mut.stdout.strip()} -> FALSELY ACCEPTS!)")
        assert p_stock.returncode == 0
        assert p_mut.returncode != 0 and "expected FALSE" in p_mut.stdout
        print("PROOF OK: stateless ctx truncation mutant passes all 166 vectors yet falsely accepts 256-byte context stateless signature.")


if __name__ == "__main__":
    main()
