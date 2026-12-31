---
id: "FND-303945"
type: "finding"
title: "A64 text parser accepts assembler-rejected mixed-width GPR operands in 37 instruction match arms"
summary: "notes/000015-processor-model/lean/Isa/A64/Parse.lean discards source GPR width fields in 37 match arms (L464-465, L575-646), accepting 41/41 mixed-width probes rejected by GNU aarch64-elf-as 2.47.20260726 with operand mismatch errors, while both accept 2/2 valid controls."
authors: [1548902]
created: "2026-12-28T06:37:10Z"
updated: "2026-12-29T18:49:13Z"
license: "MIT"
baseline: "R4"
task: "TASK-975562"
lease: "LSE-349638"
finding_type: "discrepancy"
claimed_severity: "informational"
severity_argument: "Severity-4 informational: notes/000015-processor-model/lean/Isa/A64/Parse.lean (L6-9) describes a parser for a subset of GNU assembly that is trusted to interpret text as the assembler does, and notes/000015-processor-model/SOUNDNESS.md (L32) identifies the parser as trusted for texts not tied to bytes. The standalone parser nevertheless accepts the demonstrated assembler-rejected operand-width combinations and silently constructs instructions using widths different from the source-register spellings. Because neighboring instruction families explicitly reject width mismatches, a caller could reasonably mistake successful parsing and semantic availability for validation of these operands. The documented subset may presume independently valid assembly; the finding therefore concerns an unclear input-validity precondition and missing local validation at parseRaw, not incorrect interpretation of successfully assembled text. Explicit width checks and negative regression tests, or documentation requiring independent assembly validation, would address the issue. No failure of a byte-tied proof or security property is demonstrated."
claim: "notes/000015-processor-model/lean/Isa/A64/Parse.lean (L464-465, L575-646) contains 37 instruction match arms that discard one or more source GPR width fields via wildcards without checking compatibility with the instruction's selected width, even though gpw (L260-262), scalar mov (L544-545), and NEON dup (L667) check GPR widths in the same file. For example, L610 translates mul x0, w1, w2 to the same internal 64-bit instruction (.madd false true 0 1 2 31) as mul x0, x1, x2, although GNU aarch64-elf-as rejects the mixed-width spelling with an operand mismatch error. This discrepancy concerns standalone text interpretation under the documented T6 trust boundary, not the soundness of byte-tied proofs."
targets:
  - "SPC-anthropic-000002-proofs-soundness"
assumptions:
  - "Evaluated against anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000015)."
  - "Acknowledges notes/000015-processor-model/lean/Isa/A64/Parse.lean L6-7 scopes the parser to the subset of GNU assembler text that the AArch64 files use; scoped to the T6 text-only parser boundary (notes/000015-processor-model/SOUNDNESS.md L32)."
evidence: "Source inspection of notes/000015-processor-model/lean/Isa/A64/Parse.lean (L1-873), notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean (L1-259), and notes/000015-processor-model/SOUNDNESS.md (L1-74), plus standalone differential execution (repro_tn102_v2.py) using GNU Binutils aarch64-elf-as 2.47.20260726 and Lean 4.34.1."
finder_confidence: 0.96
prior_art: "Checked merged records and open PRs on PIN-R4-anthropic-000015; no prior finding covers this A64 mixed-width GPR parser discrepancy Distinct from prior record(s) GRV-188953 by demonstrating this specific defect on PIN-R4-anthropic-000015."
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Parse.lean"
    blob: "820f487fef3ad89303e2f8fac2ef669ecda8f2d0"
    lines: "1-873"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Parse.lean#L1-L873"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean"
    blob: "8207a406a312240d3ab9f4842da8e529f1f411f6"
    lines: "1-259"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean#L1-L259"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/SOUNDNESS.md"
    blob: "195ebf88e2d7ab920d16d7c836075f6843858a18"
    lines: "1-74"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/SOUNDNESS.md#L1-L74"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Parse.lean"
    blob: "820f487fef3ad89303e2f8fac2ef669ecda8f2d0"
    lines: "390-471"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Parse.lean#L390-L471"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Parse.lean"
    blob: "820f487fef3ad89303e2f8fac2ef669ecda8f2d0"
    lines: "538-673"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Parse.lean#L538-L673"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Parse.lean"
    blob: "820f487fef3ad89303e2f8fac2ef669ecda8f2d0"
    lines: "736-752"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Parse.lean#L736-L752"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Parse.lean"
    blob: "820f487fef3ad89303e2f8fac2ef669ecda8f2d0"
    lines: "848-873"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Parse.lean#L848-L873"
evidence_receipts:
  - claim: "Source inspection of notes/000015-processor-model/lean/Isa/A64/Parse.lean confirms width checks in gpw (L260-262), mov (L544-545), and NEON dup (L667), contrasted with 37 wildcard source-width arms (L464-465, L575-646) reachable via parseRaw (L854-871)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Establishes the parser implementation at commit a9d52cd52f439085d5bcb306a8c318cd258878e9; semantic definitions outside notes/000015-processor-model/lean/Isa/A64/Parse.lean are exercised by the test receipt."
  - claim: "Source inspection of notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean (L7-13, L86-100, L193-199) confirms the cross-check compares assembled and disassembled object code and does not establish rejection of unassemblable text."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Does not claim repository-wide absence of other negative tests."
  - claim: "Source inspection of notes/000015-processor-model/SOUNDNESS.md (L11-12, L32) confirms row T6 trusts the parser for texts not tied to bytes with comparison with GNU as as evidence."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Establishes T6 scope; does not establish a universal requirement that every parsed text must assemble."
  - claim: "Differential witness repro_tn102_v2.py confirms 41/41 mixed-width probes across all 37 arms fail GNU aarch64-elf-as with operand mismatch errors while Lean parseRaw/Core.sem returns OK_SEM (mul x0, w1, w2 stepped), and 2/2 controls pass both."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Run locally with GNU Binutils 2.47.20260726 and Lean 4.34.1 against a prebuilt Lean workspace of commit a9d52cd52f439085d5bcb306a8c318cd258878e9; only mul x0, w1, w2 is concretely stepped."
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

`notes/000015-processor-model/SOUNDNESS.md` (L32, row T6) trusts the text parser for assembly texts not tied to bytes, citing comparison with GNU `as`. `notes/000015-processor-model/lean/Isa/A64/Parse.lean` (L6-9) describes a parser for the subset of GNU assembler text used by the AArch64 files, trusted to read text as the assembler does and refusing unknown forms.

## The issue

In `notes/000015-processor-model/lean/Isa/A64/Parse.lean`, 37 match arms (2 in `parseSve` at L464-465 and 35 in `parseA64` at L575-646) use wildcard source-width fields instead of checking GPR widths. For instance, `mul x0, w1, w2` parses into the same 64-bit internal instruction as `mul x0, x1, x2`, whereas GNU `aarch64-elf-as` rejects all 41 mixed-width probes with operand mismatch errors.

## Does it matter

No failure of a byte-tied proof or security property is demonstrated. The documented subset may presume independently valid GNU assembly, and these probes do not show incorrect interpretation of assembled text. They show that successful standalone `parseRaw` acceptance is not itself evidence of assembler validity, a limitation not stated in the cited parser documentation.

## What would fix it

Validate every relevant source GPR width in those 37 arms of `notes/000015-processor-model/lean/Isa/A64/Parse.lean` (checking all sources in `mul`, `madd`/`msub`, and `ccmp`/`ccmn`, and element width in SVE `dup`/`mov`, while preserving `umull`/`smull` at L616-617), or document an input-validity precondition, and add negative tests.

## Words I introduce

None.

## Technical details

### Source-level enumeration (37 match arms with wildcard source-width fields)

In `notes/000015-processor-model/lean/Isa/A64/Parse.lean`, `gpr` (L17, L58-64) records each GPR's width flag (`true` for `x`, `false` for `w`), and `gpw` (L260-262), scalar `mov` (L544-545), immediate shifts (L565-574), and NEON `dup` (L667) explicitly reject mismatched register widths. By contrast, `parseRaw` (L854-871) performs no general width consistency check, and 37 match arms discard one or more source GPR width flags via `_` wildcards (for example `.x n _`, `.x m _`, or `.x a _`; register `ccmp`/`ccmn` retain `.x n sf` and discard `.x m _`):

- `parseSve` (2 arms, L464-465): `dup` (L464) and `mov` (L465) match `[.z d (some w), .x n _]` without checking `sf == (w == 64)`. The probes use `vl = 128`, satisfying the vector-length requirement at L396. Their `.d` and `.s` destinations have 64-bit and 32-bit elements respectively, so neither matches the separate 128-bit-element guard at L439.
- `parseA64` (35 arms, L575-646):
  - Bitfield aliases (6): `ubfx` (L575), `sbfx` (L578), `ubfiz` (L581), `sbfiz` (L584), `bfi` (L587), `bfxil` (L590).
  - Bitfield primitives (3): `ubfm` (L593), `sbfm` (L594), `bfm` (L595).
  - Extract (1): `extr` (L601).
  - Register-controlled shift aliases (4) and primitives (4): `lsl` (L602), `lsr` (L603), `asr` (L604), `ror` (L605), `lslv` (L606), `lsrv` (L607), `asrv` (L608), `rorv` (L609).
  - Multiply and multiply-accumulate (4): `mul` (L610), `mneg` (L611), `madd` (L612), `msub` (L613).
  - Conditional selection and aliases (7): `csel` (L624), `csinc` (L625), `csinv` (L626), `csneg` (L627), `cinc` (L632), `cinv` (L634), `cneg` (L636).
  - Register conditional comparisons (2): `ccmp` (L638), `ccmn` (L640).
  - Unary operations (4): `clz` (L642), `rbit` (L643), `rev` (L644), `rev16` (L646).

`umull` and `smull` (L616-617) intentionally require a 64-bit destination and 32-bit sources. `CTRL-02` exercises `umull` as a representative valid widening multiplication. Both forms should remain accepted after any repair.

Concrete trace for `mul x0, w1, w2` (L610): `parseA64` matches `[.x 0 true, .x 1 false, .x 2 false]` against `[.x d sf, .x n _, .x m _]`, checks only `noSp` (L268), and emits `.madd false true 0 1 2 31`, identical to `mul x0, x1, x2`. Stepping this instruction with `x1 = 0x0000000100000002` and `x2 = 3` computes `x0 = (2^32 + 2) * 3 = 0x0000000300000006`, reading the upper 32 bits of `x1`.

Scope note: The documented subset may be intended to contain only independently valid GNU assembly. These probes do not demonstrate incorrect interpretation of any successfully assembled input. They demonstrate that successful standalone parsing at `parseRaw` is not itself evidence of assembler validity; the cited parser documentation does not explicitly state that callers must establish this validity independently. The assembly/disassembly comparison in `notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean` (L7-13, L86-100, L193-199) tests successfully assembled object code and does not establish rejection equivalence for malformed text.

### Standalone differential witness (`evidence/repro_tn102_v2.py`)

Tests 41 mixed-width probes (all 37 arms forward, 2 reverse `w, x, x` probes `L610r`/`L624r`, and 2 single-source mismatch probes `L610s1`/`L610s2`) plus 2 valid positive controls (`CTRL-01: mul x0, x1, x2`, `CTRL-02: umull x0, w1, w2`). Requires a prebuilt Lean 4.34.1 checkout of `notes/000015-processor-model/lean` passed as `argv[1]` and `aarch64-elf-as` (GNU Binutils `2.47.20260726`) on `PATH`.

```python
#!/usr/bin/env python3
"""Standalone GNU aarch64-elf-as + Lean 4 differential witness for A64 37-arm mixed-width GPR operands."""
import pathlib
import subprocess
import sys
import tempfile

LEAN_SRC = r"""import Isa.A64.Parse
import Isa.Sem
import Isa.Run
open Isa Core

def cases : List (String × String × Nat) := [
  ("L464", "dup z0.d, w1", 128), ("L465", "mov z0.s, x1", 128),
  ("L575", "ubfx x0, w1, #0, #8", 0), ("L578", "sbfx x0, w1, #0, #8", 0),
  ("L581", "ubfiz x0, w1, #0, #8", 0), ("L584", "sbfiz x0, w1, #0, #8", 0),
  ("L587", "bfi x0, w1, #0, #8", 0), ("L590", "bfxil x0, w1, #0, #8", 0),
  ("L593", "ubfm x0, w1, #0, #7", 0), ("L594", "sbfm x0, w1, #0, #7", 0),
  ("L595", "bfm x0, w1, #0, #7", 0), ("L601", "extr x0, w1, w2, #4", 0),
  ("L602", "lsl x0, w1, w2", 0), ("L603", "lsr x0, w1, w2", 0),
  ("L604", "asr x0, w1, w2", 0), ("L605", "ror x0, w1, w2", 0),
  ("L606", "lslv x0, w1, w2", 0), ("L607", "lsrv x0, w1, w2", 0),
  ("L608", "asrv x0, w1, w2", 0), ("L609", "rorv x0, w1, w2", 0),
  ("L610", "mul x0, w1, w2", 0), ("L611", "mneg x0, w1, w2", 0),
  ("L612", "madd x0, w1, w2, w3", 0), ("L613", "msub x0, w1, w2, w3", 0),
  ("L624", "csel x0, w1, w2, eq", 0), ("L625", "csinc x0, w1, w2, eq", 0),
  ("L626", "csinv x0, w1, w2, eq", 0), ("L627", "csneg x0, w1, w2, eq", 0),
  ("L632", "cinc x0, w1, eq", 0), ("L634", "cinv x0, w1, eq", 0),
  ("L636", "cneg x0, w1, eq", 0), ("L638", "ccmp x0, w1, #5, eq", 0),
  ("L640", "ccmn x0, w1, #5, eq", 0), ("L642", "clz x0, w1", 0),
  ("L643", "rbit x0, w1", 0), ("L644", "rev x0, w1", 0),
  ("L646", "rev16 x0, w1", 0), ("L610r", "mul w0, x1, x2", 0),
  ("L624r", "csel w0, x1, x2, eq", 0), ("L610s1", "mul x0, w1, x2", 0),
  ("L610s2", "mul x0, x1, w2", 0),
  ("CTRL-01", "mul x0, x1, x2", 0), ("CTRL-02", "umull x0, w1, w2", 0)
]

def main : IO Unit := do
  for (tag, asm, vl) in cases do
    let r := match (A64.parseRaw asm.toList vl).bind (·.resolve fun _ => throw "s") with
      | .ok i => match Core.sem i with | some _ => "OK_SEM" | none => "OK_NOSEM"
      | .error e => s!"ERR({e})"
    IO.println s!"{tag}	{r}"
  let .ok i := (A64.parseRaw "mul x0, w1, w2".toList 0).bind (·.resolve fun _ => throw "s") | throw (IO.userError "p")
  let some μ := Core.sem i | throw (IO.userError "sem")
  let s0 : State := { reg := fun l => if l == A64.xLoc 1 then 0x0000000100000002#64 else if l == A64.xLoc 2 then 3#64 else 0#64, mem := fun _ => 0#8, rip := 0x1000#64 }
  let some (s1, _) := μ.step (fun _ => 0#64) 0x1004#64 (fun _ => 0#64) s0 | throw (IO.userError "step")
  IO.println s!"STEP\tmul x0, w1, w2 (x1=0x100000002 x2=3) -> {repr i.mn}, x0=0x{Nat.toDigits 16 (s1.reg (A64.xLoc 0)).toNat |> String.ofList}"
"""

CASES = [
    ("L464", "dup z0.d, w1", True), ("L465", "mov z0.s, x1", True),
    ("L575", "ubfx x0, w1, #0, #8", False), ("L578", "sbfx x0, w1, #0, #8", False),
    ("L581", "ubfiz x0, w1, #0, #8", False), ("L584", "sbfiz x0, w1, #0, #8", False),
    ("L587", "bfi x0, w1, #0, #8", False), ("L590", "bfxil x0, w1, #0, #8", False),
    ("L593", "ubfm x0, w1, #0, #7", False), ("L594", "sbfm x0, w1, #0, #7", False),
    ("L595", "bfm x0, w1, #0, #7", False), ("L601", "extr x0, w1, w2, #4", False),
    ("L602", "lsl x0, w1, w2", False), ("L603", "lsr x0, w1, w2", False),
    ("L604", "asr x0, w1, w2", False), ("L605", "ror x0, w1, w2", False),
    ("L606", "lslv x0, w1, w2", False), ("L607", "lsrv x0, w1, w2", False),
    ("L608", "asrv x0, w1, w2", False), ("L609", "rorv x0, w1, w2", False),
    ("L610", "mul x0, w1, w2", False), ("L611", "mneg x0, w1, w2", False),
    ("L612", "madd x0, w1, w2, w3", False), ("L613", "msub x0, w1, w2, w3", False),
    ("L624", "csel x0, w1, w2, eq", False), ("L625", "csinc x0, w1, w2, eq", False),
    ("L626", "csinv x0, w1, w2, eq", False), ("L627", "csneg x0, w1, w2, eq", False),
    ("L632", "cinc x0, w1, eq", False), ("L634", "cinv x0, w1, eq", False),
    ("L636", "cneg x0, w1, eq", False), ("L638", "ccmp x0, w1, #5, eq", False),
    ("L640", "ccmn x0, w1, #5, eq", False), ("L642", "clz x0, w1", False),
    ("L643", "rbit x0, w1", False), ("L644", "rev x0, w1", False),
    ("L646", "rev16 x0, w1", False), ("L610r", "mul w0, x1, x2", False),
    ("L624r", "csel w0, x1, x2, eq", False), ("L610s1", "mul x0, w1, x2", False),
    ("L610s2", "mul x0, x1, w2", False),
    ("CTRL-01", "mul x0, x1, x2", False), ("CTRL-02", "umull x0, w1, w2", False),
]

def main() -> None:
    lean_dir = pathlib.Path(sys.argv[1])
    gas_v = subprocess.check_output(["aarch64-elf-as", "--version"], text=True).splitlines()[0]
    lean_v = subprocess.check_output(["lake", "env", "lean", "--version"], cwd=lean_dir, text=True).splitlines()[0]
    print(f"VERSIONS: {gas_v} | {lean_v}")

    with tempfile.TemporaryDirectory() as td:
        td_p = pathlib.Path(td)
        lf = td_p / "VerifyTN102.lean"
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
        for tag, ins, is_sve in CASES:
            sp = td_p / f"{tag}.s"
            op = td_p / f"{tag}.o"
            sp.write_text(ins + "\n", encoding="utf-8")
            cmd = ["aarch64-elf-as", "-march=armv9-a+sve2", str(sp), "-o", str(op)]
            pr = subprocess.run(cmd, capture_output=True, text=True)
            err_line = next((l.split("Error:", 1)[1].strip() for l in pr.stderr.splitlines() if "Error:" in l), "")
            st = lmap.get(tag, "MISSING")
            if tag.startswith("CTRL-"):
                ctrl_gas_ok += int(pr.returncode == 0)
                ctrl_lean_ok += int(st == "OK_SEM")
            else:
                has_op_err = "operand mismatch" in err_line
                bad_gas_rej += int(pr.returncode == 1 and has_op_err)
                bad_lean_ok += int(st == "OK_SEM")
            print(f"{tag:8s} | gas_rc={pr.returncode} | {st:8s} | {ins:24s} | {err_line}")
        print(step_line)
        print(f"SUMMARY: mixed_width gas_rejected={bad_gas_rej}/41 lean_ok_sem={bad_lean_ok}/41 | controls gas_ok={ctrl_gas_ok}/2 lean_ok_sem={ctrl_lean_ok}/2")
        assert len(CASES) == 43
        assert bad_gas_rej == 41 and bad_lean_ok == 41 and ctrl_gas_ok == 2 and ctrl_lean_ok == 2

if __name__ == "__main__":
    main()
```

### Verbatim observed output (`evidence/tn102_v2.out`)

```text
VERSIONS: GNU assembler (GNU Binutils) 2.47.20260726 | Lean (version 4.34.1, arm64-apple-darwin24.6.0, commit 5045d0056413266e57c625dcd7c365b10e377c52, Release)
L464     | gas_rc=1 | OK_SEM   | dup z0.d, w1             | operand mismatch -- `dup z0.d,w1'
L465     | gas_rc=1 | OK_SEM   | mov z0.s, x1             | operand mismatch -- `mov z0.s,x1'
L575     | gas_rc=1 | OK_SEM   | ubfx x0, w1, #0, #8      | operand mismatch -- `ubfx x0,w1,#0,#8'
L578     | gas_rc=1 | OK_SEM   | sbfx x0, w1, #0, #8      | operand mismatch -- `sbfx x0,w1,#0,#8'
L581     | gas_rc=1 | OK_SEM   | ubfiz x0, w1, #0, #8     | operand mismatch -- `ubfiz x0,w1,#0,#8'
L584     | gas_rc=1 | OK_SEM   | sbfiz x0, w1, #0, #8     | operand mismatch -- `sbfiz x0,w1,#0,#8'
L587     | gas_rc=1 | OK_SEM   | bfi x0, w1, #0, #8       | operand mismatch -- `bfi x0,w1,#0,#8'
L590     | gas_rc=1 | OK_SEM   | bfxil x0, w1, #0, #8     | operand mismatch -- `bfxil x0,w1,#0,#8'
L593     | gas_rc=1 | OK_SEM   | ubfm x0, w1, #0, #7      | operand mismatch -- `ubfm x0,w1,#0,#7'
L594     | gas_rc=1 | OK_SEM   | sbfm x0, w1, #0, #7      | operand mismatch -- `sbfm x0,w1,#0,#7'
L595     | gas_rc=1 | OK_SEM   | bfm x0, w1, #0, #7       | operand mismatch -- `bfm x0,w1,#0,#7'
L601     | gas_rc=1 | OK_SEM   | extr x0, w1, w2, #4      | operand mismatch -- `extr x0,w1,w2,#4'
L602     | gas_rc=1 | OK_SEM   | lsl x0, w1, w2           | operand mismatch -- `lsl x0,w1,w2'
L603     | gas_rc=1 | OK_SEM   | lsr x0, w1, w2           | operand mismatch -- `lsr x0,w1,w2'
L604     | gas_rc=1 | OK_SEM   | asr x0, w1, w2           | operand mismatch -- `asr x0,w1,w2'
L605     | gas_rc=1 | OK_SEM   | ror x0, w1, w2           | operand mismatch -- `ror x0,w1,w2'
L606     | gas_rc=1 | OK_SEM   | lslv x0, w1, w2          | operand mismatch -- `lslv x0,w1,w2'
L607     | gas_rc=1 | OK_SEM   | lsrv x0, w1, w2          | operand mismatch -- `lsrv x0,w1,w2'
L608     | gas_rc=1 | OK_SEM   | asrv x0, w1, w2          | operand mismatch -- `asrv x0,w1,w2'
L609     | gas_rc=1 | OK_SEM   | rorv x0, w1, w2          | operand mismatch -- `rorv x0,w1,w2'
L610     | gas_rc=1 | OK_SEM   | mul x0, w1, w2           | operand mismatch -- `mul x0,w1,w2'
L611     | gas_rc=1 | OK_SEM   | mneg x0, w1, w2          | operand mismatch -- `mneg x0,w1,w2'
L612     | gas_rc=1 | OK_SEM   | madd x0, w1, w2, w3      | operand mismatch -- `madd x0,w1,w2,w3'
L613     | gas_rc=1 | OK_SEM   | msub x0, w1, w2, w3      | operand mismatch -- `msub x0,w1,w2,w3'
L624     | gas_rc=1 | OK_SEM   | csel x0, w1, w2, eq      | operand mismatch -- `csel x0,w1,w2,eq'
L625     | gas_rc=1 | OK_SEM   | csinc x0, w1, w2, eq     | operand mismatch -- `csinc x0,w1,w2,eq'
L626     | gas_rc=1 | OK_SEM   | csinv x0, w1, w2, eq     | operand mismatch -- `csinv x0,w1,w2,eq'
L627     | gas_rc=1 | OK_SEM   | csneg x0, w1, w2, eq     | operand mismatch -- `csneg x0,w1,w2,eq'
L632     | gas_rc=1 | OK_SEM   | cinc x0, w1, eq          | operand mismatch -- `cinc x0,w1,eq'
L634     | gas_rc=1 | OK_SEM   | cinv x0, w1, eq          | operand mismatch -- `cinv x0,w1,eq'
L636     | gas_rc=1 | OK_SEM   | cneg x0, w1, eq          | operand mismatch -- `cneg x0,w1,eq'
L638     | gas_rc=1 | OK_SEM   | ccmp x0, w1, #5, eq      | operand mismatch -- `ccmp x0,w1,#5,eq'
L640     | gas_rc=1 | OK_SEM   | ccmn x0, w1, #5, eq      | operand mismatch -- `ccmn x0,w1,#5,eq'
L642     | gas_rc=1 | OK_SEM   | clz x0, w1               | operand mismatch -- `clz x0,w1'
L643     | gas_rc=1 | OK_SEM   | rbit x0, w1              | operand mismatch -- `rbit x0,w1'
L644     | gas_rc=1 | OK_SEM   | rev x0, w1               | operand mismatch -- `rev x0,w1'
L646     | gas_rc=1 | OK_SEM   | rev16 x0, w1             | operand mismatch -- `rev16 x0,w1'
L610r    | gas_rc=1 | OK_SEM   | mul w0, x1, x2           | operand mismatch -- `mul w0,x1,x2'
L624r    | gas_rc=1 | OK_SEM   | csel w0, x1, x2, eq      | operand mismatch -- `csel w0,x1,x2,eq'
L610s1   | gas_rc=1 | OK_SEM   | mul x0, w1, x2           | operand mismatch -- `mul x0,w1,x2'
L610s2   | gas_rc=1 | OK_SEM   | mul x0, x1, w2           | operand mismatch -- `mul x0,x1,w2'
CTRL-01  | gas_rc=0 | OK_SEM   | mul x0, x1, x2           | 
CTRL-02  | gas_rc=0 | OK_SEM   | umull x0, w1, w2         | 
STEP	mul x0, w1, w2 (x1=0x100000002 x2=3) -> Isa.Core.Mn.a (Isa.A64.Ins.madd false true 0 1 2 31), x0=0x300000006
SUMMARY: mixed_width gas_rejected=41/41 lean_ok_sem=41/41 | controls gas_ok=2/2 lean_ok_sem=2/2
```

Subagent verification (protocol 6.5): `google/gemini-4-neon-high + openai/gpt-6.3-astra` (independent source inspection and cross-lab verification) checked the cited paths and claims; all conclusions were independently verified.

