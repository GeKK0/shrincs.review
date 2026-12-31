#!/usr/bin/env python3
"""Reproducer for A64/CrossCheck.lean missing PF_W segment check and discarded nm -p symbol types.

Uses exact gcc/ld/readelf/nm commands from notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean
(L92, L96, L111-113, L221-240) contrasted with Isa/X86/CrossCheck.lean (L160, L205-211, L217-223, L254-259).
"""
import os
import subprocess
import tempfile


def main() -> None:
    asm_src = (
        '.section .mycode,"awx",@progbits\n'
        '.globl f_rwe\n'
        'f_rwe:\n'
        '  nop\n'
        '  ret\n'
        '.section .mydata,"aw",@progbits\n'
        '.p2align 3, 0\n'
        '.globl d_rw\n'
        'd_rw:\n'
        '  .quad 0x1122334455667788\n'
    )
    with tempfile.TemporaryDirectory() as td:
        s_file = os.path.join(td, "rwe_repro.S")
        o_file = os.path.join(td, "rwe_repro.o")
        exe_file = os.path.join(td, "rwe_repro.out")
        with open(s_file, "w", encoding="utf-8") as fh:
            fh.write(asm_src)

        subprocess.run(
            ["gcc", "-g", "-c", "-Wa,-L", "-x", "assembler-with-cpp", s_file, "-o", o_file],
            check=True,
        )
        ld_res = subprocess.run(
            ["ld", "-static", "--unresolved-symbols=ignore-all", "-e", "0", "-o", exe_file, o_file],
            capture_output=True,
            text=True,
            check=True,
        )
        readelf_out = subprocess.run(["readelf", "-lW", exe_file], capture_output=True, text=True, check=True).stdout
        nm_out = subprocess.run(["nm", "-p", exe_file], capture_output=True, text=True, check=True).stdout

    print("=== readelf -lW LOAD segments ===")
    x86_segs, a64_segs = [], []
    for l in readelf_out.splitlines():
        parts = [p for p in l.split(" ") if p]
        if parts and parts[0] == "LOAD":
            print(" ", l.strip())
            off, va, fs = int(parts[1], 0), int(parts[2], 0), int(parts[4], 0)
            flags = parts[6:]
            # X86/CrossCheck.lean:222: if !flags.any (·.contains 'W')
            if not any("W" in fl for fl in flags):
                x86_segs.append((va, off, fs))
            # A64/CrossCheck.lean:223-225: drops flags completely
            a64_segs.append((va, off, fs))

    print("\n=== nm -p symbols ===")
    syms = {}
    x86_odd = []
    for l in nm_out.splitlines():
        parts = l.split(" ")
        if len(parts) == 3 and parts[2] in ("f_rwe", "d_rw"):
            a, ty, n = parts
            print(f"  {a} {ty} {n}")
            syms[n] = (int(a, 16), ty)
            if ty not in ("T", "t", "R", "r"):
                x86_odd.append((n, ty))

    f_va, f_ty = syms["f_rwe"]
    d_va, d_ty = syms["d_rw"]
    x86_f_ok = any(va <= f_va and f_va + 1 <= va + fs for va, _, fs in x86_segs)
    x86_d_ok = any(va <= d_va and d_va + 8 <= va + fs for va, _, fs in x86_segs)
    a64_d_ok = any(va <= d_va and d_va + 8 <= va + fs for va, _, fs in a64_segs)

    print("\n=== Comparison ===")
    print(f"ld stderr has RWX warning: {'RWX' in ld_res.stderr}")
    print(f"X86/CrossCheck.lean: f_rwe in RO={x86_f_ok}, d_rw in RO={x86_d_ok}, nm odd={x86_odd}")
    print(f"A64/CrossCheck.lean: code seg checked=False, d_rw in segs={a64_d_ok}, nm ty checked=False")


if __name__ == "__main__":
    main()
