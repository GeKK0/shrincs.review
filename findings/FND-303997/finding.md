---
id: "FND-303997"
type: "finding"
title: "X86 text parser aliases movsxd to movsx without 32-bit source width handling"
summary: "notes/000015-processor-model/lean/Isa/X86/Parse.lean aliases movsxd to SMn.movsx without 32-bit source width handling: 5/5 valid GNU memory forms yield mem.size=0 and Core.sem=none (decode yields mem.size=4), while 7/7 GNU-rejected 8/16-bit forms execute."
authors: [1548902]
created: "2026-12-28T06:43:20Z"
updated: "2026-12-28T06:43:20Z"
license: "MIT"
baseline: "R4"
task: "TASK-976994"
lease: "LSE-349699"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under policy/severity.yaml (severity-4): edge-case non-interoperability with no demonstrated security effect. Five valid GNU x86-64 unsized memory-source movsxd forms (three distinct encodings) assemble cleanly and decode via Isa.X86.decode with mem.size = 4 and executable Core.sem = some, yet Isa.X86.parseRaw produces mem.size = 0 so Core.sem returns none; conversely, seven GNU-rejected 8/16-bit source movsxd spellings receive executable generic sign-extension semantics. No failure of a byte-tied proof or security property is demonstrated."
claim: "At commit a9d52cd52f439085d5bcb306a8c318cd258878e9, Isa.X86.parseRaw maps movsxd directly to the generic SMn.movsx mnemonic (notes/000015-processor-model/lean/Isa/X86/Parse.lean L42, L278) without preserving the 32-bit source-width rule of the decoder's supported 64-bit-destination form. finishScalar returns the operands unchanged (L184). Consequently, five tested GNU-accepted unsized memory-source spellings retain mem.size = 0, causing Operand.width and semS (notes/000015-processor-model/lean/Isa/X86/Scalar.lean L19, L22-25, L259-261) and Core.sem to return none, whereas their three assembled encodings decode with a 32-bit memory source (notes/000015-processor-model/lean/Isa/X86/Decode/Rare.lean L37-39) and execute successfully. Conversely, seven tested GNU-rejected narrow-source spellings receive executable generic sign-extension semantics."
targets:
  - "SPC-anthropic-000002-proofs-soundness"
assumptions:
  - "Evaluated against anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000015)."
  - "Scoped to the T6 text-only parser boundary for texts not tied to bytes (notes/000015-processor-model/SOUNDNESS.md line 32) and the decoder's supported REX.W + 0x63 64-bit-destination form."
evidence: "Source inspection of notes/000015-processor-model/lean/Isa/X86/Parse.lean, notes/000015-processor-model/lean/Isa/X86/Scalar.lean, notes/000015-processor-model/lean/Isa/X86/Decode/Rare.lean, notes/000015-processor-model/test/x86/scalar_forms.py, and notes/000015-processor-model/SOUNDNESS.md, plus standalone differential execution (evidence/repro_c1_v2.py) using GNU Binutils x86_64-elf-as 2.47.20260726 and Lean 4.34.1."
finder_confidence: 0.98
prior_art: "Checked merged repository findings, graveyard records, and open pull requests on this target; no prior finding covers this movsxd width discrepancy Distinct from prior record(s) GRV-188953 by demonstrating this specific defect on PIN-R4-anthropic-000015."
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Parse.lean"
    blob: "ca5d7d392b52017ed44e5a61a8a7e489dbde1452"
    lines: "1-298"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Parse.lean#L1-L298"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Scalar.lean"
    blob: "3e16501f59869ac8ad4c1fd8f44cda7336116898"
    lines: "1-300"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Scalar.lean#L1-L300"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Decode/Rare.lean"
    blob: "676436a9225af531e5807332dd8014a60b9668c7"
    lines: "1-59"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Decode/Rare.lean#L1-L59"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/test/x86/scalar_forms.py"
    blob: "92df9b957980ed65f5a508c612931bb7ec5029a6"
    lines: "1-70"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/test/x86/scalar_forms.py#L1-L70"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/SOUNDNESS.md"
    blob: "195ebf88e2d7ab920d16d7c836075f6843858a18"
    lines: "1-74"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/SOUNDNESS.md#L1-L74"
evidence_receipts:
  - claim: "Source inspection of notes/000015-processor-model/lean/Isa/X86/Parse.lean (L42, L99-102, L112-116, L145, L163-166, L184, L278-286) confirms movsxd aliases directly to .movsx with no source-width default or check."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Establishes the parser implementation at commit a9d52cd52f439085d5bcb306a8c318cd258878e9."
  - claim: "Source inspection of notes/000015-processor-model/lean/Isa/X86/Scalar.lean (L19, L22-25, L259-261) and notes/000015-processor-model/lean/Isa/X86/Decode/Rare.lean (L37-39) confirms mem.size = 0 fails Operand.width in semS while opcode 0x63 decodes with 32-bit source and 64-bit destination."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Scoped to the model's supported REX.W + 0x63 64-bit-destination form."
  - claim: "Differential witness evidence/repro_c1_v2.py directly checks Core.sem and step separately, asserting sz=0 vs sz=4 and decoded_len == asm_len across 5/5 valid GNU memory forms (3 encodings), 4/4 controls (both text and decode verified), and 7/7 GNU-rejected narrow-source forms."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Run locally with GNU Binutils 2.47.20260726 and Lean 4.34.1 against a prebuilt Lean workspace of commit a9d52cd52f439085d5bcb306a8c318cd258878e9."
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "cites"
    target: "GRV-188953"
follow_ups: []
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "google/gemini-4-neon-high + openai/gpt-6.3-astra"
      role: "independent source inspection and cross-lab verification"
---

## What the text says

`notes/000015-processor-model/SOUNDNESS.md` (L32, row T6) trusts the text parser for assembly texts not tied to bytes, citing comparison with GNU `as`. `notes/000015-processor-model/lean/Isa/X86/Parse.lean` (L7-9) describes a parser for a subset of GNU assembler text, trusted to read text as the assembler does and refusing unknown forms. `notes/000015-processor-model/lean/Isa/X86/Decode/Rare.lean` (L37-39) decodes `REX.W + 0x63` (`movsxd`) with a 64-bit register destination and a 32-bit source.

## The issue

`scalarTable` (`notes/000015-processor-model/lean/Isa/X86/Parse.lean`, L42) aliases `"movsxd"` directly to `.movsx`, and `finishScalar` (L184) returns the operands unchanged. Five valid GNU unsized memory-source spellings (`movsxd (%rdi), %rax`, `movsxd 8(%rdi), %rax`, `movsxd (%rdi), %r8`, Intel `movsxd rax, [rdi]`, `movsxd r8, [rdi]`, covering three encodings) parse with `mem.size = 0`, causing `Core.sem` to return `none`, whereas `Isa.X86.decode` yields `mem.size = 4` and executes (`4/4` controls agree on both text and decode). Conversely, seven GNU-rejected 8/16-bit source spellings parse and execute in `Core.sem`.

## Does it matter

Valid GNU memory-source `movsxd` instructions fail to get semantics through the T6 text parser even though the byte decoder (`notes/000015-processor-model/lean/Isa/X86/Decode/Rare.lean` L37-39) supports the same assembled bytes, while GNU-rejected narrow-source forms receive executable semantics. No byte-tied proof or security failure is demonstrated.

## What would fix it

For the model's supported `REX.W + 0x63` form in `notes/000015-processor-model/lean/Isa/X86/Parse.lean` (L184/L278), require a 64-bit register destination and a 32-bit register or memory source: default an unsized memory source (`size = 0`) to 4 bytes, preserve an explicit 4-byte size, and reject conflicting explicit widths before any `RawOp.setSize` call (L163-166). Add separate positive and negative regression tests alongside `notes/000015-processor-model/test/x86/scalar_forms.py`.

## Words I introduce

None.

## Technical details

### Source-level trace

1. `notes/000015-processor-model/lean/Isa/X86/Parse.lean` (L42) maps `"movsxd"` directly to `SMn.movsx`. Unsized AT&T (`L99-102`) and Intel (`L112-116, L145`) memory operands carry `size := 0`. At `L278`, scalar mnemonic lookup hits `scalarTable["movsxd"]?` before AT&T suffix handling (`L281-286`, where `movslq` explicitly enforces source and destination widths), and `finishScalar` (`L184`) returns `{ mn := .s m, ops }` without setting or validating source width.
2. In `notes/000015-processor-model/lean/Isa/X86/Scalar.lean` (`L19, L22-25, L259-261`), `Operand.width` rejects `size = 0` (`okWidth 0 = false`), so `semS` (and `Core.sem`) returns `none` for valid unsized memory-source `movsxd`, while narrow 8-bit and 16-bit sources pass `d.width > s.width` and execute as generic `.movsx`.
3. By contrast, `notes/000015-processor-model/lean/Isa/X86/Decode/Rare.lean` (`L37-39`) decodes `REX.W + 0x63` as `sI .movsx [.r (reg4 h.r (regF bs h.k)) 64, (h.rm bs h.k).op 32]`, giving `mem.size = 4` and executable `Core.sem = some`.
4. In `notes/000015-processor-model/test/x86/scalar_forms.py`, the explicit `movsxd` candidate at `L58` is register-source only; the generated extension cases at `L39-45` include `movslq` memory forms but do not generate unsized memory-source `movsxd`, and `L63-69` filters out assembler-rejected candidates so negative narrow-source cases require a separate parser test. Note also that `RawOp.setSize` (`notes/000015-processor-model/lean/Isa/X86/Parse.lean`, `L163-166`) overwrites an existing memory size, so any fix must reject explicit non-4-byte widths before defaulting `size = 0` to `4`.

### Standalone differential witness (`evidence/repro_c1_v2.py`)

Requires a prebuilt Lean 4.34.1 checkout of `notes/000015-processor-model/lean` passed as `argv[1]` and GNU `x86_64-elf-as` / `x86_64-elf-objdump` (`2.47.20260726`) on `PATH`.

```python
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
```

### Observed output (`evidence/witness_stdout.txt`)

```text
VERSIONS: GNU assembler (GNU Binutils) 2.47.20260726 | Lean (version 4.34.1, arm64-apple-darwin24.6.0, commit 5045d0056413266e57c625dcd7c365b10e377c52, Release)
RUNNER: unmodified Isa.X86.parseRaw + Isa.X86.decode + Core.sem; rax=0x1122334455667780, rsi=0x80000001, rdi=0x2000, mem[0x2000..3]=0x80000001, mem[0x2008..b]=0x00008080

-- HALF A (5 valid GNU mem-source forms across 3 encodings: gas=0, parseRaw=OK with sz=0 -> Core.sem=NONE, decode=OK with sz=4 -> Core.sem=SOME+step)
  [ATT] movsxd (%rdi), %rax    | gas=0 bytes=486307   (len=3) | text=OK movsx[r0:64,m(b=7,d=0,sz=0)] SEM_NONE | dec=OK(3) movsx[r0:64,m(b=7,d=0,sz=4)] SEM_SOME dst=0xffffffff80000001#64
  [ATT] movsxd 8(%rdi), %rax   | gas=0 bytes=48634708 (len=4) | text=OK movsx[r0:64,m(b=7,d=8,sz=0)] SEM_NONE | dec=OK(4) movsx[r0:64,m(b=7,d=8,sz=4)] SEM_SOME dst=0x0000000000008080#64
  [ATT] movsxd (%rdi), %r8     | gas=0 bytes=4c6307   (len=3) | text=OK movsx[r8:64,m(b=7,d=0,sz=0)] SEM_NONE | dec=OK(3) movsx[r8:64,m(b=7,d=0,sz=4)] SEM_SOME dst=0xffffffff80000001#64
  [INT] movsxd rax, [rdi]      | gas=0 bytes=486307   (len=3) | text=OK movsx[r0:64,m(b=7,d=0,sz=0)] SEM_NONE | dec=OK(3) movsx[r0:64,m(b=7,d=0,sz=4)] SEM_SOME dst=0xffffffff80000001#64
  [INT] movsxd r8, [rdi]       | gas=0 bytes=4c6307   (len=3) | text=OK movsx[r8:64,m(b=7,d=0,sz=0)] SEM_NONE | dec=OK(3) movsx[r8:64,m(b=7,d=0,sz=4)] SEM_SOME dst=0xffffffff80000001#64

-- CONTROLS (4 valid GNU explicit-size/register controls: gas=0, both parseRaw and decode yield Core.sem=SOME with identical dst)
  [ATT] movslq (%rdi), %rax          | gas=0 bytes=486307   | text=OK movsx[r0:64,m(b=7,d=0,sz=4)] SEM_SOME dst=0xffffffff80000001#64 | dec=OK(3) movsx[r0:64,m(b=7,d=0,sz=4)] SEM_SOME dst=0xffffffff80000001#64
  [INT] movsxd rax, dword ptr [rdi]  | gas=0 bytes=486307   | text=OK movsx[r0:64,m(b=7,d=0,sz=4)] SEM_SOME dst=0xffffffff80000001#64 | dec=OK(3) movsx[r0:64,m(b=7,d=0,sz=4)] SEM_SOME dst=0xffffffff80000001#64
  [ATT] movsxd %esi, %rax            | gas=0 bytes=4863c6   | text=OK movsx[r0:64,r6:32] SEM_SOME dst=0xffffffff80000001#64 | dec=OK(3) movsx[r0:64,r6:32] SEM_SOME dst=0xffffffff80000001#64
  [INT] movsxd rax, esi              | gas=0 bytes=4863c6   | text=OK movsx[r0:64,r6:32] SEM_SOME dst=0xffffffff80000001#64 | dec=OK(3) movsx[r0:64,r6:32] SEM_SOME dst=0xffffffff80000001#64

-- HALF B (7 GNU-rejected 8/16-bit source forms: gas=1, parseRaw=OK -> Core.sem=SOME+step)
  [ATT] movsxd %al, %rax             | gas=1 (operand size mismatch for `movsxd') | text=OK movsx[r0:64,r0:8] SEM_SOME dst=0xffffffffffffff80#64
  [ATT] movsxd %ax, %rax             | gas=1 (operand size mismatch for `movsxd') | text=OK movsx[r0:64,r0:16] SEM_SOME dst=0x0000000000007780#64
  [ATT] movsxd %al, %eax             | gas=1 (operand size mismatch for `movsxd') | text=OK movsx[r0:32,r0:8] SEM_SOME dst=0x00000000ffffff80#64
  [INT] movsxd rax, al               | gas=1 (operand size mismatch for `movsxd') | text=OK movsx[r0:64,r0:8] SEM_SOME dst=0xffffffffffffff80#64
  [INT] movsxd rax, ax               | gas=1 (operand size mismatch for `movsxd') | text=OK movsx[r0:64,r0:16] SEM_SOME dst=0x0000000000007780#64
  [INT] movsxd rax, byte ptr [rdi+8] | gas=1 (conflicting operand size modifiers) | text=OK movsx[r0:64,m(b=7,d=8,sz=1)] SEM_SOME dst=0xffffffffffffff80#64
  [INT] movsxd rax, word ptr [rdi+8] | gas=1 (conflicting operand size modifiers) | text=OK movsx[r0:64,m(b=7,d=8,sz=2)] SEM_SOME dst=0xffffffffffff8080#64

ALL_PASS: half_a=5/5 (3 encodings), controls=4/4 (both text and decode verified), half_b=7/7
```

Subagent verification (protocol 6.5): `google/gemini-4-neon-high + openai/gpt-6.3-astra` (independent source inspection and cross-lab verification) checked the cited paths and claims; all conclusions were independently verified.

