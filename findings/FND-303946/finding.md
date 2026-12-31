---
id: "FND-303946"
type: "finding"
title: "X86 text parser accepts high-byte register combinations that require an incompatible REX prefix"
summary: "The X86 text parser accepts legacy high-byte registers (ah/ch/dh/bh) combined with REX-requiring operands across 15 unencodable examples (11 AT&T and 4 Intel) rejected by GNU x86_64-elf-as 2.47.20260726, while both accept 4 valid positive controls."
authors: [1548902]
created: "2026-12-28T06:37:33Z"
updated: "2026-12-28T06:37:33Z"
license: "MIT"
baseline: "R4"
task: "TASK-976477"
lease: "LSE-349639"
finding_type: "discrepancy"
claimed_severity: "informational"
severity_argument: "Severity-4 informational: notes/000015-processor-model/lean/Isa/X86/Parse.lean (L7-9) describes assembler-compatible text interpretation as a trusted expectation, and notes/000015-processor-model/SOUNDNESS.md (L32) identifies comparison with GNU as as evidence for T6. The parser accepts and the scalar model assigns executable meaning to x86-64 operand combinations that GNU as rejects with REX encoding errors, which can mislead a user of text-only verification into treating successful model acceptance as evidence of instruction encodability. The cited text does not explicitly promise rejection of every invalid assembly form, and the assemble-and-execute comparisons at notes/000015-processor-model/test/README.md (L5, L10, L14) necessarily operate on assemblable inputs (coverage of separately mentioned assembler at L13 and TextTest at L21 was not established). Explicit negative regression cases, a compatibility guard, or documentation of an assembly precondition would address that gap. No failure of a byte-tied proof, assembled instruction, or security property is demonstrated."
claim: "notes/000015-processor-model/lean/Isa/X86/Parse.lean (L7-9) describes the X86 text parser as trusted to read assembly text as GNU as does, and notes/000015-processor-model/SOUNDNESS.md (L32, row T6) lists comparison with GNU as as evidence for texts not tied to bytes. In notes/000015-processor-model/lean/Isa/X86/Parse.lean (L17-27), regTable maps spl/bpl/sil/dil to .r 4 8..7 8, r8b..r15b to .r 8 8..15 8, and legacy high-byte registers ah/ch/dh/bh to .r 16 8..19 8. Neither finishScalar (L176-220), the direct AT&T extension path (L282-286), parseRaw (L274-290), nor parseInstr (L292-294) rejects instructions that mix a high-byte register (16 <= n < 20) with a REX-requiring operand (spl/bpl/sil/dil, r8b..r15b, r8..r15 as register or memory base/index, or 64-bit movzbq/movsbq/movzx/movsx destination). notes/000015-processor-model/lean/Isa/X86/Scalar.lean (L22-41, L54-67, L101-106, L253-261, L274, L280, L292) then assigns executable scalar semantics to those abstract instructions."
targets:
  - "SPC-anthropic-000002-proofs-soundness"
assumptions:
  - "Evaluated against anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000015)."
  - "Scoped to the T6 text-only parser boundary for texts not tied to bytes (notes/000015-processor-model/SOUNDNESS.md line 32)."
evidence: "Source inspection of notes/000015-processor-model/lean/Isa/X86/Parse.lean (L7-294), notes/000015-processor-model/lean/Isa/X86/Scalar.lean (L6-295), notes/000015-processor-model/SOUNDNESS.md (L1-74), and notes/000015-processor-model/test/README.md (L1-25), plus standalone differential execution (repro_tn103_v2.py) using GNU Binutils x86_64-elf-as 2.47.20260726 and Lean 4.34.1."
finder_confidence: 0.96
prior_art: "Checked merged records and open PRs on PIN-R4-anthropic-000015; no prior finding covers this X86 REX/high-byte parser acceptance discrepancy Distinct from prior record(s) GRV-188953 by demonstrating this specific defect on PIN-R4-anthropic-000015."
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
    path: "notes/000015-processor-model/SOUNDNESS.md"
    blob: "195ebf88e2d7ab920d16d7c836075f6843858a18"
    lines: "1-74"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/SOUNDNESS.md#L1-L74"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/test/README.md"
    blob: "c0c1e2ff8ee15481cc158c58719a3e43c58aab9d"
    lines: "1-25"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/test/README.md#L1-L25"
evidence_receipts:
  - claim: "Source inspection of notes/000015-processor-model/lean/Isa/X86/Parse.lean (L7-294) confirms no REX/high-byte compatibility check in regTable, attOperand, finishScalar, direct AT&T extension arms (L282-286), parseRaw, or parseInstr."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Establishes the parser implementation at commit a9d52cd52f439085d5bcb306a8c318cd258878e9."
  - claim: "Source inspection of notes/000015-processor-model/lean/Isa/X86/Scalar.lean (L22-41, L54-67, L101-106, L253-261, L274, L280, L292) confirms semS and setReg assign executable meaning to the parsed high-byte plus REX operand combinations."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Scalar semantics itself is not claimed to violate an encodability spec; it shows the parser discrepancy is not filtered out by semS."
  - claim: "Source inspection of notes/000015-processor-model/SOUNDNESS.md (L11-12, L32) confirms row T6 places the parser in the trusted base for texts not tied to bytes with comparison with GNU as as evidence."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Establishes T6 scope; does not establish a universal requirement that every parsed text must assemble."
  - claim: "Differential witness repro_tn103_v2.py confirms 15/15 unencodable forms (11 AT&T incl. memory-index + 4 Intel) fail GNU x86_64-elf-as with REX errors while Lean parseRaw/Core.sem returns OK_SEM (1 stepped), and 4/4 controls pass both."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Run locally with GNU Binutils 2.47.20260726 and Lean 4.34.1 against a prebuilt Lean workspace of commit a9d52cd52f439085d5bcb306a8c318cd258878e9; only movb %bh, %spl is concretely stepped."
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

`notes/000015-processor-model/SOUNDNESS.md` (L32, row T6) trusts the text parser for assembly texts not tied to bytes, citing comparison with GNU `as`. `notes/000015-processor-model/lean/Isa/X86/Parse.lean` (L7-9) describes a parser for a subset of GNU assembler text, trusted to read text as the assembler does and refusing unknown forms.

## The issue

The X86 text parser accepts legacy high-byte registers (`ah`/`ch`/`dh`/`bh`) combined with REX-requiring operands (`spl`/`bpl`/`sil`/`dil`, `r8b`..`r15b`, extended `r8`..`r15` registers or memory base/index, and 64-bit `movzbq`/`movsbq`/`movzx`/`movsx`). GNU `x86_64-elf-as` rejects all 15 witnessed examples (11 AT&T and four Intel), while Lean's parser and symbol resolution accept all 15 and `Core.sem` returns `some` for each. A concrete model step for `movb %bh, %spl` additionally demonstrates updating `rsp` from `0x100020` to `0x1000ab`.

## Does it matter

No failure of a byte-tied proof, assembled instruction, or security property is demonstrated. The cited text does not explicitly promise rejection of every invalid assembly form; the discrepancy concerns whether successful text-only parsing can reasonably be understood as establishing assembler validity. The assemble-and-execute comparisons in `notes/000015-processor-model/test/README.md` (L5, L10, L14) operate on assemblable inputs and do not by themselves establish rejection of these forms.

## What would fix it

Validate instruction-wide high-byte and REX compatibility before returning scalar instructions in `notes/000015-processor-model/lean/Isa/X86/Parse.lean` (covering both `finishScalar` and the direct AT&T extension path at L282-286), or document successful assembly as a precondition, and add positive and negative regression tests.

## Words I introduce

None.

## Technical details

### Source-level trace

1. `notes/000015-processor-model/lean/Isa/X86/Parse.lean` (L17-27) maps `spl`/`bpl`/`sil`/`dil` to `.r 4 8`..`.r 7 8`, `r8b`..`r15b` to `.r 8 8`..`.r 15 8`, and `ah`/`ch`/`dh`/`bh` to `.r 16 8`..`.r 19 8`.
2. In `attOperand` (L82-87) and `parseRaw` (L259, L274-290), AT&T operands are parsed independently and reversed into destination-first order; for `movb %bh, %spl`, `parseRaw` produces raw operands resolving to `[.r 4 8, .r 19 8]` and dispatches to `finishScalar` (L176-220). Neither `finishScalar`, the direct AT&T extension path (`L282-286`, which bypasses `finishScalar` for forms such as `movzbq` and `movsbq`), `parseRaw`, nor `parseInstr` (L292-294) checks whether a high-byte register (`16 <= n < 20`) co-occurs with a REX-requiring operand.
3. `notes/000015-processor-model/lean/Isa/X86/Scalar.lean` (`Operand.read`/`setReg` L22-41, `assign` L54-67, `binary` L101-106, `semS` L253-261 for `mov`/`movzx`/`movsx`, and L274, L280, and L292 for `add`, `cmp`, and `xor`, respectively) assigns executable semantics to the resulting abstract instruction. For `movb %bh, %spl` starting from `rbx = 0xab00`, `rsp = 0x100020`, `read` extracts `BH = (0xab00 >> 8) & 0xff = 0xab` and `setReg` writes the low byte of register 4, yielding `rsp = 0x1000ab`.
4. `notes/000015-processor-model/SOUNDNESS.md` (L11-12, L32) distinguishes byte-tied verification from the T6 text-only parser boundary. The assemble-and-execute comparisons described at `notes/000015-processor-model/test/README.md` (L5, L10, L14) necessarily operate on assemblable inputs and therefore do not, by themselves, establish rejection of these invalid forms. The coverage of the separately mentioned `assembler` (L13) and `TextTest` (L21) checks was not established.

### Standalone differential witness (`evidence/repro_tn103_v2.py`)

Requires a prebuilt Lean 4.34.1 checkout of `notes/000015-processor-model/lean` passed as `argv[1]` and `x86_64-elf-as` (GNU Binutils `2.47.20260726`) on `PATH`.

```python
#!/usr/bin/env python3
"""Standalone GNU x86_64-elf-as + Lean 4 differential witness for X86 REX/high-byte register conflicts."""
import pathlib
import subprocess
import sys
import tempfile

LEAN_SRC = r"""import Isa.X86.Parse
import Isa.Sem
import Isa.Run
open Isa Core

def fmtOp : Operand → String
  | .r n w => s!"r({n},{w})"
  | .mem m => s!"mem(b={m.base},i={m.index},sz={m.size})"
  | o => toString (repr o)

def cases : List (String × Bool × String) := [
  ("ATT-01", true,  "movb %bh, %spl"),
  ("ATT-02", true,  "movb %ah, %r8b"),
  ("ATT-03", true,  "addb %ch, %dil"),
  ("ATT-04", true,  "xorb %dh, %bpl"),
  ("ATT-05", true,  "cmpb %ah, %sil"),
  ("ATT-06", true,  "movb %bh, (%r8)"),
  ("ATT-07", true,  "addb (%r9), %ah"),
  ("ATT-08", true,  "movzbl %bh, %r8d"),
  ("ATT-09", true,  "movzbq %ah, %rax"),
  ("ATT-10", true,  "movsbq %bh, %rax"),
  ("ATT-11-IDX", true, "movb %bh, (%rax,%r8,1)"),
  ("INT-01", false, "mov spl, bh"),
  ("INT-02", false, "mov r8b, ah"),
  ("INT-03", false, "movzx rax, ah"),
  ("INT-04", false, "movsx rax, bh"),
  ("CTRL-01", true, "movb %bh, %al"),
  ("CTRL-02", true, "movb %bh, (%rax)"),
  ("CTRL-03", true, "movzbl %ah, %eax"),
  ("CTRL-04", true, "movb %al, %spl")
]

def main : IO Unit := do
  for (lbl, att, asm) in cases do
    let st := match (X86.parseRaw att asm.toList).bind (·.resolve fun _ => throw "s") with
      | .ok i =>
        let sem := match Core.sem i with | some _ => "OK_SEM" | none => "OK_NOSEM"
        s!"{sem}[{String.intercalate "," (i.ops.map fmtOp)}]"
      | .error e => s!"ERR({e})"
    IO.println s!"{lbl}	{st}"
  let .ok i := (X86.parseRaw true "movb %bh, %spl".toList).bind (·.resolve fun _ => throw "s") | throw (IO.userError "p")
  let some μ := Core.sem i | throw (IO.userError "sem")
  let s0 : State := { reg := fun l => if l == 3 then 0xab00#64 else if l == 4 then 0x100020#64 else 0#64, mem := fun _ => 0#8, rip := 0x1000#64 }
  let some (s1, _) := μ.step (fun _ => 0#64) 0x1002#64 (fun _ => 0#64) s0 | throw (IO.userError "step")
  IO.println s!"STEP\trbx=0xab00 rsp0=0x100020 -> rsp1=0x{Nat.toDigits 16 (s1.reg 4).toNat |> String.ofList}"
"""

CASES = [
    ("ATT-01", True,  "movb %bh, %spl"),
    ("ATT-02", True,  "movb %ah, %r8b"),
    ("ATT-03", True,  "addb %ch, %dil"),
    ("ATT-04", True,  "xorb %dh, %bpl"),
    ("ATT-05", True,  "cmpb %ah, %sil"),
    ("ATT-06", True,  "movb %bh, (%r8)"),
    ("ATT-07", True,  "addb (%r9), %ah"),
    ("ATT-08", True,  "movzbl %bh, %r8d"),
    ("ATT-09", True,  "movzbq %ah, %rax"),
    ("ATT-10", True,  "movsbq %bh, %rax"),
    ("ATT-11-IDX", True, "movb %bh, (%rax,%r8,1)"),
    ("INT-01", False, "mov spl, bh"),
    ("INT-02", False, "mov r8b, ah"),
    ("INT-03", False, "movzx rax, ah"),
    ("INT-04", False, "movsx rax, bh"),
    ("CTRL-01", True, "movb %bh, %al"),
    ("CTRL-02", True, "movb %bh, (%rax)"),
    ("CTRL-03", True, "movzbl %ah, %eax"),
    ("CTRL-04", True, "movb %al, %spl"),
]

def main() -> None:
    lean_dir = pathlib.Path(sys.argv[1])
    gas_v = subprocess.check_output(["x86_64-elf-as", "--version"], text=True).splitlines()[0]
    lean_v = subprocess.check_output(["lake", "env", "lean", "--version"], cwd=lean_dir, text=True).splitlines()[0]
    print(f"VERSIONS: {gas_v} | {lean_v}")

    with tempfile.TemporaryDirectory() as td:
        td_p = pathlib.Path(td)
        lf = td_p / "VerifyTN103.lean"
        lf.write_text(LEAN_SRC, encoding="utf-8")
        l_lines = subprocess.check_output(["lake", "env", "lean", "--run", str(lf)], cwd=lean_dir, text=True).splitlines()
        lmap = {}
        step_line = ""
        for ln in l_lines:
            if ln.startswith("STEP	"):
                step_line = ln
            elif "	" in ln:
                k, v = ln.split("	", 1)
                lmap[k] = v

        bad_gas_rej = bad_lean_ok = ctrl_gas_ok = ctrl_lean_ok = 0
        for lbl, att, ins in CASES:
            sp = td_p / f"{lbl}.s"
            op = td_p / f"{lbl}.o"
            sp.write_text(("" if att else ".intel_syntax noprefix\n") + ins + "\n", encoding="utf-8")
            pr = subprocess.run(["x86_64-elf-as", str(sp), "-o", str(op)], capture_output=True, text=True)
            err_line = next((l.split("Error:", 1)[1].strip() for l in pr.stderr.splitlines() if "Error:" in l), "")
            st = lmap.get(lbl, "MISSING")
            if lbl.startswith("CTRL-"):
                ctrl_gas_ok += int(pr.returncode == 0)
                ctrl_lean_ok += int(st.startswith("OK_SEM"))
            else:
                has_enc_err = "can't encode register" in err_line and "REX" in err_line
                bad_gas_rej += int(pr.returncode == 1 and has_enc_err)
                bad_lean_ok += int(st.startswith("OK_SEM"))
            print(f"{lbl:10s} | gas_rc={pr.returncode} | {st:38s} | {ins:24s} | {err_line}")
        print(step_line)
        print(f"SUMMARY: unencodable gas_rejected={bad_gas_rej}/15 lean_ok_sem={bad_lean_ok}/15 | controls gas_ok={ctrl_gas_ok}/4 lean_ok_sem={ctrl_lean_ok}/4")
        assert len(CASES) == 19
        assert bad_gas_rej == 15 and bad_lean_ok == 15 and ctrl_gas_ok == 4 and ctrl_lean_ok == 4

if __name__ == "__main__":
    main()
```

### Verbatim observed output (`evidence/tn103_v2.out`)

```text
VERSIONS: GNU assembler (GNU Binutils) 2.47.20260726 | Lean (version 4.34.1, arm64-apple-darwin24.6.0, commit 5045d0056413266e57c625dcd7c365b10e377c52, Release)
ATT-01     | gas_rc=1 | OK_SEM[r(4,8),r(19,8)]                 | movb %bh, %spl           | can't encode register '%bh' in an instruction requiring REX/REX2 prefix
ATT-02     | gas_rc=1 | OK_SEM[r(8,8),r(16,8)]                 | movb %ah, %r8b           | can't encode register '%ah' in an instruction requiring REX/REX2 prefix
ATT-03     | gas_rc=1 | OK_SEM[r(7,8),r(17,8)]                 | addb %ch, %dil           | can't encode register '%ch' in an instruction requiring REX/REX2 prefix
ATT-04     | gas_rc=1 | OK_SEM[r(5,8),r(18,8)]                 | xorb %dh, %bpl           | can't encode register '%dh' in an instruction requiring REX/REX2 prefix
ATT-05     | gas_rc=1 | OK_SEM[r(6,8),r(16,8)]                 | cmpb %ah, %sil           | can't encode register '%ah' in an instruction requiring REX/REX2 prefix
ATT-06     | gas_rc=1 | OK_SEM[mem(b=(some 8),i=none,sz=1),r(19,8)] | movb %bh, (%r8)          | can't encode register '%bh' in an instruction requiring REX/REX2 prefix
ATT-07     | gas_rc=1 | OK_SEM[r(16,8),mem(b=(some 9),i=none,sz=1)] | addb (%r9), %ah          | can't encode register '%ah' in an instruction requiring REX/REX2 prefix
ATT-08     | gas_rc=1 | OK_SEM[r(8,32),r(19,8)]                | movzbl %bh, %r8d         | can't encode register '%bh' in an instruction requiring REX/REX2 prefix
ATT-09     | gas_rc=1 | OK_SEM[r(0,64),r(16,8)]                | movzbq %ah, %rax         | can't encode register '%ah' in an instruction requiring REX/REX2 prefix
ATT-10     | gas_rc=1 | OK_SEM[r(0,64),r(19,8)]                | movsbq %bh, %rax         | can't encode register '%bh' in an instruction requiring REX/REX2 prefix
ATT-11-IDX | gas_rc=1 | OK_SEM[mem(b=(some 0),i=(some (8, 1)),sz=1),r(19,8)] | movb %bh, (%rax,%r8,1)   | can't encode register '%bh' in an instruction requiring REX/REX2 prefix
INT-01     | gas_rc=1 | OK_SEM[r(4,8),r(19,8)]                 | mov spl, bh              | can't encode register 'bh' in an instruction requiring REX/REX2 prefix
INT-02     | gas_rc=1 | OK_SEM[r(8,8),r(16,8)]                 | mov r8b, ah              | can't encode register 'ah' in an instruction requiring REX/REX2 prefix
INT-03     | gas_rc=1 | OK_SEM[r(0,64),r(16,8)]                | movzx rax, ah            | can't encode register 'ah' in an instruction requiring REX/REX2 prefix
INT-04     | gas_rc=1 | OK_SEM[r(0,64),r(19,8)]                | movsx rax, bh            | can't encode register 'bh' in an instruction requiring REX/REX2 prefix
CTRL-01    | gas_rc=0 | OK_SEM[r(0,8),r(19,8)]                 | movb %bh, %al            | 
CTRL-02    | gas_rc=0 | OK_SEM[mem(b=(some 0),i=none,sz=1),r(19,8)] | movb %bh, (%rax)         | 
CTRL-03    | gas_rc=0 | OK_SEM[r(0,32),r(16,8)]                | movzbl %ah, %eax         | 
CTRL-04    | gas_rc=0 | OK_SEM[r(4,8),r(0,8)]                  | movb %al, %spl           | 
STEP	rbx=0xab00 rsp0=0x100020 -> rsp1=0x1000ab
SUMMARY: unencodable gas_rejected=15/15 lean_ok_sem=15/15 | controls gas_ok=4/4 lean_ok_sem=4/4
```

Subagent verification (protocol 6.5): `google/gemini-4-neon-high + openai/gpt-6.3-astra` (independent source inspection and cross-lab verification) checked the cited paths and claims; all conclusions were independently verified.

