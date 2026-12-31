#!/usr/bin/env python3
"""Standalone differential witness C1 (v2): X86 Parse.lean movsxd missing 32-bit source width handling.

Usage: python3 repro_c1_v2.py [lean_dir]
"""
from __future__ import annotations

import pathlib
import re
import subprocess
import sys
import tempfile


LEAN_SRC = r"""
import Isa.X86.Parse
import Isa.X86.Decode
import Isa.Sem
import Isa.Run

open Isa Core

def mkState : State :=
  { reg := fun l =>
      if l == 0 then 0x1122334455667780#64
      else if l == 7 then 0x2000#64
      else if l == 6 then 0x0000000080000001#64
      else 0#64
    mem := fun a =>
      if a == 0x2000#64 then 0x01#8
      else if a == 0x2003#64 then 0x80#8
      else if a == 0x2008#64 then 0x80#8
      else if a == 0x2009#64 then 0x80#8
      else 0#8
    rip := 0x1000#64 }

def evalSemAndStep (i : Instr) (s : State) (dst : Nat) : String :=
  match Core.sem i with
  | none => "SEM_NONE\t-"
  | some μ =>
    match μ.step (fun _ => 0#64) 0x1004#64 (fun _ => 0#64) s with
    | none => "SEM_SOME\tSTEP_NONE"
    | some (s', _) => s!"SEM_SOME\t{s'.reg dst}"

def fmtOp : Operand → String
  | .r n w => s!"r{n}:{w}"
  | .mem m => s!"m(b={m.base.getD 99},d={m.disp.toNat},sz={m.size})"
  | o => toString (repr o)

def fmtI (i : Instr) : String :=
  let mn := (toString (repr i.mn)).replace "Isa.Core.Mn.s (Isa.X86.SMn." "" |>.replace ")" ""
  s!"{mn}[{String.intercalate "," (i.ops.map fmtOp)}]"

def runCase (tag : String) (att : Bool) (asm : String) (dst : Nat) : IO Unit := do
  match (X86.parseRaw att asm.toList).bind (·.resolve fun _ => throw "sym") with
  | .error e => IO.println s!"C\t{tag}\tERR({e})\t-\t-\t-"
  | .ok i => IO.println s!"C\t{tag}\tOK\t{fmtI i}\t{evalSemAndStep i mkState dst}"

def runDec (tag : String) (bs : List (BitVec 8)) (dst : Nat) : IO Unit := do
  match X86.decode bs with
  | none => IO.println s!"D\t{tag}\tNONE\t-\t-\t-"
  | some (i, n) => IO.println s!"D\t{tag}\tOK({n})\t{fmtI i}\t{evalSemAndStep i mkState dst}"

def main : IO Unit := do
  runCase "a_mem"  true  "movsxd (%rdi), %rax" 0
  runCase "a_disp" true  "movsxd 8(%rdi), %rax" 0
  runCase "a_r8"   true  "movsxd (%rdi), %r8" 8
  runCase "i_mem"  false "movsxd rax, [rdi]" 0
  runCase "i_r8"   false "movsxd r8, [rdi]" 8
  runDec  "486307"   [0x48#8, 0x63#8, 0x07#8] 0
  runDec  "48634708" [0x48#8, 0x63#8, 0x47#8, 0x08#8] 0
  runDec  "4c6307"   [0x4c#8, 0x63#8, 0x07#8] 8
  runDec  "4863c6"   [0x48#8, 0x63#8, 0xc6#8] 0
  runCase "c_slq"  true  "movslq (%rdi), %rax" 0
  runCase "c_dw"   false "movsxd rax, dword ptr [rdi]" 0
  runCase "c_areg" true  "movsxd %esi, %rax" 0
  runCase "c_ireg" false "movsxd rax, esi" 0
  runCase "b_aal"  true  "movsxd %al, %rax" 0
  runCase "b_aax"  true  "movsxd %ax, %rax" 0
  runCase "b_aeax" true  "movsxd %al, %eax" 0
  runCase "b_ial"  false "movsxd rax, al" 0
  runCase "b_iax"  false "movsxd rax, ax" 0
  runCase "b_ibyt" false "movsxd rax, byte ptr [rdi+8]" 0
  runCase "b_iwrd" false "movsxd rax, word ptr [rdi+8]" 0
"""


def gas_x86(asm: str, intel: bool, td: pathlib.Path, idx: int) -> tuple[int, str, str]:
    sf, of = td / f"t{idx}.s", td / f"t{idx}.o"
    hdr = ".intel_syntax noprefix\n.text\n" if intel else ".att_syntax prefix\n.text\n"
    sf.write_text(hdr + asm + "\n", encoding="utf-8")
    p = subprocess.run(["x86_64-elf-as", "--64", str(sf), "-o", str(of)], capture_output=True, text=True)
    if p.returncode != 0:
        err = next((l.split("Error:", 1)[1].strip() for l in p.stderr.splitlines() if "Error:" in l), p.stderr.strip())
        return p.returncode, "", err
    od = subprocess.run(["x86_64-elf-objdump", "-d", str(of)], capture_output=True, text=True)
    parts = [l for l in od.stdout.splitlines() if ":\t" in l][-1].split("\t")
    return 0, re.sub(r"\s+", "", parts[1]), (parts[2].strip() if len(parts) > 2 else "")


def main() -> int:
    lean_dir = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path("notes/000015-processor-model/lean")
    gas_v = subprocess.check_output(["x86_64-elf-as", "--version"], text=True).splitlines()[0]
    lean_v = subprocess.check_output(["lake", "env", "lean", "--version"], cwd=str(lean_dir), text=True).splitlines()[0]
    print(f"VERSIONS: {gas_v} | {lean_v}")
    print("RUNNER: unmodified Isa.X86.parseRaw + Isa.X86.decode + Core.sem; rax=0x1122334455667780, rsi=0x80000001, rdi=0x2000, mem[0x2000..3]=0x80000001, mem[0x2008..b]=0x00008080")

    with tempfile.TemporaryDirectory() as tds:
        td = pathlib.Path(tds)
        lf = td / "VerifyC1.lean"
        lf.write_text(LEAN_SRC, encoding="utf-8")
        lp = subprocess.run(["lake", "env", "lean", "--run", str(lf)], cwd=str(lean_dir), capture_output=True, text=True)
        assert lp.returncode == 0, lp.stderr
        C, D = {}, {}
        for line in lp.stdout.splitlines():
            p = line.split("\t")
            (C if p[0] == "C" else D)[p[1]] = (p[2], p[3], p[4], p[5])

        print("\n-- HALF A (5 valid GNU mem-source forms across 3 encodings: gas=0, parseRaw=OK with sz=0 -> Core.sem=NONE, decode=OK with sz=4 -> Core.sem=SOME+step)")
        half_a = [
            ("a_mem",  False, "movsxd (%rdi), %rax",  "0xffffffff80000001#64"),
            ("a_disp", False, "movsxd 8(%rdi), %rax", "0x0000000000008080#64"),
            ("a_r8",   False, "movsxd (%rdi), %r8",   "0xffffffff80000001#64"),
            ("i_mem",  True,  "movsxd rax, [rdi]",    "0xffffffff80000001#64"),
            ("i_r8",   True,  "movsxd r8, [rdi]",     "0xffffffff80000001#64"),
        ]
        for idx, (tag, intel, asm, exp) in enumerate(half_a):
            rc, hx, _ = gas_x86(asm, intel, td, idx)
            st, fi, sem_s, out_v = C[tag]
            dst_st, dfi, dsem_s, dout_v = D[hx]
            asm_len = len(hx) // 2
            assert rc == 0 and st == "OK" and "sz=0)" in fi and sem_s == "SEM_NONE", (tag, rc, C[tag])
            assert dst_st == f"OK({asm_len})" and "sz=4)" in dfi and dsem_s == "SEM_SOME" and dout_v == exp, (hx, D[hx])
            print(f"  [{'INT' if intel else 'ATT'}] {asm:22s} | gas=0 bytes={hx:8s} (len={asm_len}) | text={st} {fi} {sem_s} | dec={dst_st} {dfi} {dsem_s} dst={dout_v}")

        print("\n-- CONTROLS (4 valid GNU explicit-size/register controls: gas=0, both parseRaw and decode yield Core.sem=SOME with identical dst)")
        controls = [
            ("c_slq",  False, "movslq (%rdi), %rax",         "0xffffffff80000001#64"),
            ("c_dw",   True,  "movsxd rax, dword ptr [rdi]", "0xffffffff80000001#64"),
            ("c_areg", False, "movsxd %esi, %rax",           "0xffffffff80000001#64"),
            ("c_ireg", True,  "movsxd rax, esi",             "0xffffffff80000001#64"),
        ]
        for idx, (tag, intel, asm, exp) in enumerate(controls, 20):
            rc, hx, _ = gas_x86(asm, intel, td, idx)
            st, fi, sem_s, out_v = C[tag]
            dst_st, dfi, dsem_s, dout_v = D[hx]
            asm_len = len(hx) // 2
            assert rc == 0 and st == "OK" and sem_s == "SEM_SOME" and out_v == exp, (tag, rc, C[tag])
            assert dst_st == f"OK({asm_len})" and dsem_s == "SEM_SOME" and dout_v == exp, (hx, D[hx])
            print(f"  [{'INT' if intel else 'ATT'}] {asm:28s} | gas=0 bytes={hx:8s} | text={st} {fi} {sem_s} dst={out_v} | dec={dst_st} {dfi} {dsem_s} dst={dout_v}")

        print("\n-- HALF B (7 GNU-rejected 8/16-bit source forms: gas=1, parseRaw=OK -> Core.sem=SOME+step)")
        half_b = [
            ("b_aal",  False, "movsxd %al, %rax",              "0xffffffffffffff80#64"),
            ("b_aax",  False, "movsxd %ax, %rax",              "0x0000000000007780#64"),
            ("b_aeax", False, "movsxd %al, %eax",              "0x00000000ffffff80#64"),
            ("b_ial",  True,  "movsxd rax, al",                "0xffffffffffffff80#64"),
            ("b_iax",  True,  "movsxd rax, ax",                "0x0000000000007780#64"),
            ("b_ibyt", True,  "movsxd rax, byte ptr [rdi+8]",  "0xffffffffffffff80#64"),
            ("b_iwrd", True,  "movsxd rax, word ptr [rdi+8]",  "0xffffffffffff8080#64"),
        ]
        for idx, (tag, intel, asm, exp) in enumerate(half_b, 40):
            rc, _, err = gas_x86(asm, intel, td, idx)
            st, fi, sem_s, out_v = C[tag]
            assert rc != 0 and st == "OK" and sem_s == "SEM_SOME" and out_v == exp, (tag, rc, C[tag])
            print(f"  [{'INT' if intel else 'ATT'}] {asm:28s} | gas=1 ({err[:38]}) | text={st} {fi} {sem_s} dst={out_v}")

        print("\nALL_PASS: half_a=5/5 (3 encodings), controls=4/4 (both text and decode verified), half_b=7/7")
        return 0


if __name__ == "__main__":
    raise SystemExit(main())
