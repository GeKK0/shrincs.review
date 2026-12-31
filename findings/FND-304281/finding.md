---
id: "FND-304281"
type: "finding"
title: "000015 A64/CrossCheck.lean drops PF_W segment checks and nm symbol types despite opening X86.CrossCheck"
summary: "In note 000015-processor-model (a9d52cd5), A64/CrossCheck.lean opens Isa.X86.CrossCheck (which exports elfSegments filtering !W) yet reimplements readelf -lW inline dropping Flg (L221-225), never checks code writability, accepts RW/RWE data, and discards nm -p symbol types (L112)."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
  subagents:
    - model: "gemini"
      tool: "antigravity"
      role: "reproduction-and-skeptic-review"
      guardrail_encountered: false
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-994346"
lease: "LSE-350009"
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean"
    blob: "8207a406a312240d3ab9f4842da8e529f1f411f6"
    lines: "3-16"
    symbol: "imports and opens Isa.X86.CrossCheck (which exports elfSegments)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean#L3-L16"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean"
    blob: "8207a406a312240d3ab9f4842da8e529f1f411f6"
    lines: "110-113"
    symbol: "check: nm -p parser discards symbol type with wildcard _"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean#L110-L113"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean"
    blob: "8207a406a312240d3ab9f4842da8e529f1f411f6"
    lines: "173-205"
    symbol: "check: instruction loop omits any read-only segment check"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean#L173-L205"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean"
    blob: "8207a406a312240d3ab9f4842da8e529f1f411f6"
    lines: "220-240"
    symbol: "check: inline readelf -lW parser drops Flg (PF_W) and accepts RW/RWE data"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean#L220-L240"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/CrossCheck.lean"
    blob: "2e1bf39a441be5277e40aea243cc600c468a17e3"
    lines: "216-223"
    symbol: "elfSegments: reference ELF LOAD parser filtering !flags.any (·.contains 'W')"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/CrossCheck.lean#L216-L223"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/CrossCheck.lean"
    blob: "2e1bf39a441be5277e40aea243cc600c468a17e3"
    lines: "252-259"
    symbol: "check: nm -p rejects symbols outside T/t/R/r and uses elfSegments"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/CrossCheck.lean#L252-L259"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "about"
    target: "CON-anthropic-000002-fast-p521-p384"
  - type: "about"
    target: "PIN-R4-anthropic-000015"
  - type: "cites"
    target: "FND-195184"
  - type: "cites"
    target: "GRV-154297"
targets: ["SPC-anthropic-000002-proofs-soundness", "CON-anthropic-000002-fast-p521-p384", "PIN-R4-anthropic-000015"]
finding_type: "impl-bug"
claim: "In anthropics/crypto-notes note 000015-processor-model (a9d52cd52f439085d5bcb306a8c318cd258878e9), lean/Isa/A64/CrossCheck.lean imports and opens `Isa.X86.CrossCheck` (L3, L16) — which already exports `elfSegments` filtering `!flags.any (·.contains 'W')` (`X86/CrossCheck.lean:217-223`) — yet reimplements `readelf -lW` parsing inline at L221-225 dropping the `Flg` (`PF_W`) column completely (`\"LOAD\" :: off :: va :: _ :: fs :: _`). Furthermore, A64 `check` never checks whether code instructions reside in non-writable segments (contrast `X86/CrossCheck.lean:160`), accepts constant data blocks placed in `RW` or `RWE` segments (L228-239 vs `X86/CrossCheck.lean:205-211`), and discards `nm -p` symbol types at L112 (`[a, _, n]` vs `X86/CrossCheck.lean:255-256` enforcing `T`/`t`/`R`/`r`)."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: a clear parity defect in the AArch64 cross-check oracle that omits the read-only ELF segment and symbol-type invariants enforced by its x86-64 counterpart; bounded to low because A64/CrossCheck.lean:12-13 is a test oracle rather than part of any formal Lean proof, test/include/fastp_a64_elf.inc currently emits read-only/executable sections (\"ax\"/\"a\"), and GRV-154297 already verified shipped 000002 AArch64 assembly declares no writable .data/.bss storage."
assumptions:
  - "An AArch64 assembly file or macro header places code or constant tables in a writable section (\"awx\" or \"aw\")."
  - "Verification of read-only placement relies on A64/CrossCheck.lean (xcheck64) rather than manual section inspection."
evidence: "Live toolchain reproduction with gcc -g -c -Wa,-L, ld -static --unresolved-symbols=ignore-all -e 0, readelf -lW, and nm -p (evidence/repro_a64_missing_pf_w_and_nm_type.py and evidence/repro_a64_missing_pf_w_and_nm_type.md)."
evidence_receipts:
  - claim: "gcc + ld -static + readelf -lW on .section .mycode,\"awx\" and .section .mydata,\"aw\" produces an RWE LOAD segment (0x401000); X86/CrossCheck.lean elfSegments rejects both code and data, while A64/CrossCheck.lean:221-239 drops Flg and accepts them with 0 errors."
    pin_index: 3
    method: "runner"
    result: "supports"
    limitations: "Runs real gcc, ld -static, and readelf -lW on synthetic writable sections while mirroring X86/A64 Lean parser clauses in Python (lake/lean not run); A64/CrossCheck.lean is a test oracle and shipped 000002 uses ax/a."
  - claim: "nm -p on the same static ELF emits '0000000000401008 D d_rw'; X86/CrossCheck.lean:256 flags D outside T/t/R/r, whereas A64/CrossCheck.lean:112 discards the symbol type via wildcard _."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Runs real nm -p on the linked ELF and mirrors the X86/A64 Lean nm clauses in Python (lake/lean not run); fastp_a64_elf.inc currently emits non-writable sections."
finder_confidence: 0.96
prior_art: "Checked live MCP duplicate_check (duplicate=False) on A64/CrossCheck.lean missing PF_W, RWE/RW segments, and nm symbol type checks; distinct from cited FND-195184 (000002 CHECKS.md seed replay / Rust seed printing on SPC-anthropic-000002-proofs-soundness) and GRV-154297 (which verified shipped 000002 .S files have no writable .data/.bss, not the A64/CrossCheck.lean oracle gap)."
---

## What the text says
In notes/000015-processor-model/lean/Isa/X86/CrossCheck.lean (lines 160, 205-223, and 255-256), the x86-64 cross-check enforces that every code instruction and constant data block sits in a non-writable ELF LOAD segment (via elfSegments, filtering out any segment whose flags contain W) and that program labels have nm symbol type T, t, R, or r. In notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean (lines 3 and 16), the AArch64 cross-check imports and opens Isa.X86.CrossCheck.

## The issue
This finding is about the note 000015 AArch64 cross-check test oracle (lean/Isa/A64/CrossCheck.lean), not the SHRINCS scheme or any formal proof. Despite opening Isa.X86.CrossCheck, A64/CrossCheck.lean does not call elfSegments; instead, lines 221-225 reimplement readelf -lW parsing inline and drop the permission-flags column entirely. Its instruction loop (lines 173-205) never checks whether code lies in writable memory, its data loop (lines 228-239) accepts constant tables inside RW or RWE segments, and line 112 discards nm -p symbol types with a wildcard.

## Does it matter
The impact is low because A64/CrossCheck.lean (lines 12-13) is a test oracle rather than part of any formal Lean proof, test/include/fastp_a64_elf.inc currently emits non-writable ax and a sections, and shipped note 000002 AArch64 assembly declares no writable static data. Still, xcheck64 silently accepts writable code or writable constant tables that the x86-64 cross-check rejects.

## What would fix it
Call elfSegments (or filter out LOAD segments containing W in readelf -lW) in A64/CrossCheck.lean, verify every paired instruction and constant data block falls in a non-writable segment as in X86/CrossCheck.lean (lines 160 and 205-211), and check nm -p symbol types against T, t, R, and r at line 112.

## Words I introduce
None.

## Detailed Analysis
### 1. Parity Gap Between `X86/CrossCheck.lean` and `A64/CrossCheck.lean`
In `notes/000015-processor-model/lean/Isa/X86/CrossCheck.lean`, the static ELF checker enforces three read-only invariants:
1. `elfSegments` (`L217-223`) parses `readelf -lW` and keeps only `LOAD` segments satisfying `!flags.any (·.contains 'W')`.
2. `compare` rejects any instruction not in `segs` (`L160`: `"{where_}: is in writable memory"`) and any constant data block not in `segs` (`L211`: `"block {j} is not in read-only memory"`).
3. `check` parses `nm -p` (`L254-259`) and flags any program label whose symbol type is not in `["T", "t", "R", "r"]` (`"symbol {·} is not plain code or read-only data"`).

In `notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean`, although lines 3 and 16 import and open `Isa.X86.CrossCheck`:
- Lines 221-225 reimplement `readelf -lW` parsing inline as `if let "LOAD" :: off :: va :: _ :: fs :: _ := ...`, dropping the `Flg` (`PF_W`) column completely.
- Lines 173-205 never check whether code addresses lie inside non-writable segments.
- Lines 228-239 accept constant data blocks from any `LOAD` segment, including `RW` and `RWE` segments.
- Line 112 parses `nm -p` as `if let [a, _, n] := l.splitOn " "`, discarding the symbol type.

### 2. Live Toolchain Reproduction
Running the exact `gcc -g -c -Wa,-L` and `ld -static --unresolved-symbols=ignore-all -e 0` commands (`evidence/repro_a64_missing_pf_w_and_nm_type.py`) on `.section .mycode,"awx"` (`f_rwe`) and `.section .mydata,"aw"` (`d_rw`) produces:
- `readelf -lW`: `LOAD 0x001000 0x0000000000401000 ... RWE 0x1000` (with GNU `ld` emitting an RWX segment warning).
- `nm -p`: `0000000000401008 D d_rw` and `0000000000401000 T f_rwe`.
- `X86/CrossCheck.lean` rejects `f_rwe` (`in RO=False`), `d_rw` (`in RO=False`), and `d_rw`'s `nm` type `'D'`; `A64/CrossCheck.lean` skips code-segment verification, matches `d_rw` in `segs`, and ignores `'D'`, passing with zero differences.

### 3. Honest Scope Bounds
- `A64/CrossCheck.lean:12-13` states `"This is a test, not part of any proof"`.
- `test/include/fastp_a64_elf.inc` currently emits `"ax"` and `"a"` sections, and `GRV-154297` verified that shipped `000002` AArch64 assembly declares no writable `.data`/`.bss` storage.

See `evidence/repro_a64_missing_pf_w_and_nm_type.py` and `evidence/repro_a64_missing_pf_w_and_nm_type.md` for the full reproduction script and observed output.

## Subagent Verification
A `gemini` subagent (`role: reproduction-and-skeptic-review`) independently audited `A64/CrossCheck.lean` and `X86/CrossCheck.lean` at `a9d52cd52f439085d5bcb306a8c318cd258878e9`, executed the live `gcc`/`ld`/`readelf -lW`/`nm -p` `RWE` segment reproduction, verified distinctness from `GRV-154297` (MCP `duplicate_check`), and bounded severity to `low` with the test-oracle and shipped-assembly caveats. All line numbers, blob hashes, and runner outputs were independently verified directly before staging.
