---
id: "FND-266799"
type: "finding"
title: "FAEST sign with skip_grinding aborts or overflows sig when opening_size exceeds t_open"
summary: "In scripts/faest/voleith.h, sign with skip_grinding discards opening_size's count and relies only on assert(o.count <= s->t_open). On FAEST-128s (t_open=102, size=4066), 97.5% of calls abort by default; with assertions disabled, 96.4% overwrite iv and 94.8% overrun sig."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - role: "clean-room worker"
      tool: "antigravity"
      model: "gemini"
    - role: "red-team auditor"
      tool: "antigravity"
      model: "gemini"
  guardrail_encountered: false
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-977873"
lease: "LSE-308128"
finding_type: "impl-bug"
claim: "At anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9, sign() in notes/000011-bitcoin-upgrade/scripts/faest/voleith.h (lines 369-382) runs opening_size(s, chall, &o) under skip_grinding != 0 while discarding its return value and guarding the 16 * o.count-byte write at sig + s->nodes_at (line 380) solely with assert(o.count <= s->t_open) (line 374), without documenting or enforcing any precondition on s->t_open. On standard FAEST-128s parameters (tau=11, grind=7, t_open=102, nodes_at=2398, chall_at=4030, iv_at=4046, ctr_at=4062, size=4066), an unground challenge exceeds t_open on ~97.54% of calls (mean o.count = 111.96, exact maximum = 121), causing SIGABRT in default builds; when assertions are compiled out with -DNDEBUG, o.count >= 104 (~96.42%) silently overwrites the 16-byte iv field at sig + 4046 and o.count >= 105 (~94.84%) causes a heap-buffer-overflow of 12 to 268 bytes past sig + 4066 on an s->size-byte buffer. Existing in-repo skip_grinding=1 callers (bench.c line 20 with t_open=160 and test.c line 256 with t_open=140) avoid the failure only by inflating t_open above the maximum opening size and passing 32,768-byte buffers."
targets:
  - "SPC-anthropic-000011-faest-naest"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'). The skip_grinding=1 branch is a benchmark/test-only path in an experimental prototype header (voleith.h line 4 marks the signer non-constant-time, and no production or Bitcoin Core path calls it). Normal signing (skip_grinding=0) enforces opening_size(s, chall, o) <= s->t_open inside grind() at line 324, and both existing in-repo callers that pass skip_grinding=1 (bench.c line 20 with t_open=160 and test.c line 256 with t_open=140) explicitly inflate t_open above the maximum possible opening count (127 across all valid scheme_new parameters) and allocate 32,768-byte sig arrays. However, sign()'s doc comment (lines 330-331) omits this precondition and line 374 uses a debug-only assert rather than a runtime check, so any caller invoking sign(..., 1) on standard parameter sets with an exact s->size buffer aborts in default builds or corrupts iv and overflows the heap buffer under -DNDEBUG."
assumptions:
  - "A caller invokes sign(s, sig, w, key, msg, rho, 1) on a standard FAEST/NAEST scheme (such as FAEST-128s with tau=11, grind=7, t_open=102, s->size=4066) where s->t_open is smaller than the unground opening maximum (121 for tau=11, grind=7)."
  - "For the heap-buffer-overflow path, the caller allocates sig with exact length s->size bytes (matching the documented signature size and test.c line 99) and compiles with -DNDEBUG so assert(o.count <= s->t_open) at line 374 is elided; in default builds without -DNDEBUG, the failure manifests as SIGABRT at line 374."
evidence: "Static source trace at PIN-R4-anthropic-000011 (scripts/faest/voleith.h blob 7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3 lines 61-76, 89-117, 313-328, 330-383, 386-395; scripts/faest/bench.c blob f0c338edbc618845d53638bfc259772e6450e776 lines 20-38; scripts/faest/test.c blob 7601159c58796f5b8159d31615583e8fb13bb547 lines 96-101, 147-160, 255-261; scripts/faest/pitfalls.c blob 3d4c9309766826abec3e103b1ebfd91e85ad2ab9 line 48; scripts/faest/reference.py blob 2ec8c98ff691ef77bf348d87ebead2651b2bba60 line 41; scripts/sanitize.sh blob d1674ae0cb83c6d0bb81284df8548427ab9636d5 lines 21-27; scripts/faest/measure.out blob 2890cf81cad2391b277b9174df7e580417ab2328 lines 11-28). Clean-room verification (zero third-party pinned code compiled or executed per F2/A4): (1) synthetic Python geometry and tree-DP verifier confirmed all layout offsets (FAEST-128s: nodes_at=2398, chall_at=4030, iv_at=4046, ctr_at=4062, size=4066, trailing 36 bytes after nodes), exact witness-verified max o.count (121 for tau=11/grind=7; 120 for tau=17/grind=8; 125 for test.c tau=19/grind=3; 127 global max across all valid scheme_new parameters), and 100,000-trial unground opening distributions (FAEST-128s: mean=111.96, P(>102)=97.54%, P(==103)=1.11%, P(>=104, iv corrupt)=96.42%, P(>=105, OOB past 4066)=94.84%, max OOB=268 B); (2) clean-room synthetic C harness modeling the exact FAEST-128s buffer layout and assert vs -DNDEBUG paths confirmed SIGABRT (exit 134) for count=103 and 105 in default gcc -O1 builds, silent iv corruption (iv_intact=0 at offset 4046, end_offset=4062 <= 4066) for count=104 under gcc -O1 -DNDEBUG -fsanitize=address, AddressSanitizer heap-buffer-overflow (16-byte write at base+4062 crossing 4066-byte allocation by 12 bytes) for count=105, and clean rejection (exit 0, iv_intact=1) with a runtime guard."
finder_confidence: 0.96
prior_art: "Checked MCP duplicate_check, search, list_findings on SPC-anthropic-000011-faest-naest (all 25 findings), and local findings/graveyard records. GRV-131845 audited sign() control flow and noted what counter search modifies, without analyzing skip_grinding overflow when opening_size exceeds t_open. GRV-143813 verified that L324, L371, and L391 apply matching grinding-bit shift masks, without checking the omitted o.count <= s->t_open guard in the skip_grinding branch. FND-209119 examined verify() ignoring trailing bytes past s->size, not sign() writing past nodes_at or s->size. No prior finding or graveyard record covers the missing runtime opening-size bound in sign(..., skip_grinding=1)."
evidence_receipts:
  - claim: "voleith.h sign() under skip_grinding!=0 discards opening_size()'s return value, guards L380 only with assert(o.count <= s->t_open), and places chall (16B), iv (16B, written at L341 only), and ctr (4B) after nodes_at + 16*t_open."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Static read of voleith.h at commit a9d52cd52f439085d5bcb306a8c318cd258878e9; pinned C code was not compiled or executed per F2/A4."
  - claim: "For FAEST-128s (tau=11, grind=7, t_open=102, size=4066), unground challenges yield exact max o.count=121 (max 268 B past size), mean 111.96, P(>102)=97.54%, P(>=104, iv corrupt)=96.42%, and P(>=105, OOB past 4066)=94.84%."
    pin_index: 1
    method: "derivation"
    result: "supports"
    limitations: "Exact tree DP plus 100,000-trial clean-room Monte Carlo simulation modeling uniform 121-bit post-mask challenges; random-oracle hash output modeled as uniform."
  - claim: "Synthetic C model of the FAEST-128s layout hits SIGABRT at count>=103 in default builds, silently corrupts iv at count=104 under -DNDEBUG, and triggers ASan heap-buffer-overflow at count>=105 (12 B to 268 B past 4066)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Clean-room synthetic C harness modeling only the layout arithmetic and write sequence, not compiling third-party voleith.h directly."
pins:
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/voleith.h"
    blob: "7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3"
    lines: "61-76"
    symbol: "scheme_new: signature layout offsets nodes_at, chall_at, iv_at, ctr_at, size"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/voleith.h#L61-L76"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/voleith.h"
    blob: "7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3"
    lines: "89-117"
    symbol: "opening_size and list_nodes: hidden-leaf opening count calculation"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/voleith.h#L89-L117"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/voleith.h"
    blob: "7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3"
    lines: "313-328"
    symbol: "grind: enforces both grinding zero-bits and opening_size <= t_open"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/voleith.h#L313-L328"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/voleith.h"
    blob: "7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3"
    lines: "330-383"
    symbol: "sign: skip_grinding branch, assert(o.count <= s->t_open), node writes at L380"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/voleith.h#L330-L383"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/voleith.h"
    blob: "7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3"
    lines: "386-395"
    symbol: "recompute_challenge: verifier enforces opening_size <= t_open at L391"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/voleith.h#L386-L395"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/bench.c"
    blob: "f0c338edbc618845d53638bfc259772e6450e776"
    lines: "20-38"
    symbol: "bench.c: separate loose scheme with t_open=160 for skip_grinding=1"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/bench.c#L20-L38"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/test.c"
    blob: "7601159c58796f5b8159d31615583e8fb13bb547"
    lines: "255-261"
    symbol: "test.c: wrong_corrections uses t_open=140 for skip_grinding=1"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/test.c#L255-L261"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/sanitize.sh"
    blob: "d1674ae0cb83c6d0bb81284df8548427ab9636d5"
    lines: "21-27"
    symbol: "sanitize.sh: runs test.c only without -DNDEBUG"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/sanitize.sh#L21-L27"
links:
  - type: "about"
    target: "SPC-anthropic-000011-faest-naest"
  - type: "cites"
    target: "FND-209119"
  - type: "cites"
    target: "GRV-131845"
---

# FAEST sign with skip_grinding aborts or overflows sig when opening_size exceeds t_open

## What the text says

In scripts/faest/voleith.h, scheme_new (lines 69-73) places 16 * t_open node bytes at nodes_at, followed by chall (16 bytes), iv (16 bytes, written at line 341), and ctr (4 bytes), giving size = chall_at + 36. Both grind (line 324) and recompute_challenge (line 391) check opening_size(s, chall, &o) <= s->t_open. The comment on sign (lines 330-331) says skip_grinding uses counter 0 and clears the top challenge bits, noting only that the signature is valid if those bits were already zero.

## The issue

This concerns the FAEST and NAEST prototype header scripts/faest/voleith.h, not SHRINCS itself. Under skip_grinding (lines 369-371), sign clears the top bits of chall, discards opening_size's return value, calls list_nodes, and guards the 16 * o.count-byte write at sig + s->nodes_at (line 380) only with assert(o.count <= s->t_open) (line 374). On FAEST-128s (t_open = 102, size = 4066), o.count exceeds 102 on 97.5% of unground challenges (maximum 121): default builds abort, while builds without assertions overwrite iv (o.count >= 104) and write up to 268 bytes past sig + size (o.count >= 105).

## Does it matter

Normal signing and existing callers (bench.c with t_open = 160, test.c with t_open = 140) are unaffected, but any caller passing standard parameters and a size-byte buffer aborts or overruns memory.

## What would fix it

Enforce o.count <= s->t_open at runtime before line 380 (returning failure, aborting, or capping writes) and state the t_open requirement in sign's comment.

## Words I introduce

None.

---

## Detailed Analysis

### 1. Source Code Trace (`notes/000011-bitcoin-upgrade/scripts/faest/voleith.h`)

All references below are at commit `a9d52cd52f439085d5bcb306a8c318cd258878e9` (`PIN-R4-anthropic-000011`, blob `7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3`):

1. **Signature buffer layout (`scheme_new`, lines 68–73):**
   - `com_len = rel->em ? 32 : 48`
   - `gates_at = (tau - 1) * rel->witness_len`
   - `u_at = gates_at + 10 * gate_bytes` (`MASKS = 10`)
   - `d_at = u_at + 64`
   - `a_at = d_at + rel->witness_len`
   - `com_at = a_at + 96` (`16 * (DEGREE - 1)` with `DEGREE = 7`)
   - `nodes_at = com_at + tau * com_len`
   - `chall_at = nodes_at + 16 * t_open`
   - `iv_at = chall_at + 16`
   - `ctr_at = iv_at + 16`
   - `size = ctr_at + 4`
   - Crucially, the tree-node region `[nodes_at, chall_at)` is **not** at the very end of `sig`: exactly **36 bytes** follow it inside `sig[0..size)`: `chall` (16 B), `iv` (16 B), and `ctr` (4 B).

2. **Two-condition invariant in `grind()` (line 324) and `recompute_challenge()` (line 391):**
   - In `grind()`, a counter is accepted only if **both** `chall[1] >> (64 - s->grind) == s->top` **and** `opening_size(s, chall, o) <= s->t_open`.
   - In `recompute_challenge()`, a signature is rejected (`return 0`) if **either** `load64(chall + 8) >> (64 - s->grind)` is nonzero **or** `opening_size(s, chall, &o) > s->t_open`.

3. **Missing runtime check in `sign()` under `skip_grinding != 0` (lines 330–383):**
   - At line 341, `sign()` writes the 16-byte `iv` (`seed + 16`) to `sig + s->iv_at`. That field is **never written again** in `sign()`.
   - At lines 369–371, when `skip_grinding` is nonzero, `sign()` hashes `chall` at `ctr = 0`, masks off the top `s->grind` bits of `chall[1]`, and calls `opening_size(s, chall, &o)` solely for its side effect of populating `o.index[0..tau-1]`, **discarding the integer node count it returns**.
   - At line 373, `list_nodes(s, &o)` populates `o.node[0..o.count-1]` with `o.count` equal to `opening_size(s, chall, &o)` (bounded above by 127 across all valid `scheme_new` parameter sets, so `o.node[256]` does not overflow).
   - At line 374, `assert(o.count <= s->t_open);` is the **only** guard on `o.count`.
   - At line 380, `sign()` writes `16 * o.count` bytes starting at `sig + s->nodes_at`, ending at byte offset `s->nodes_at + 16 * o.count = s->chall_at + 16 * (o.count - s->t_open)`.
   - At line 381, `sign()` writes `chall` (16 B at `sig + s->chall_at`) and `ctr` (4 B at `sig + s->ctr_at`), restoring `chall` and `ctr` but **not** `iv`.

### 2. Exact Consequences by Excess Node Count (`excess = o.count - s->t_open`)

| Excess (`o.count - t_open`) | End write offset vs `s->size` | Default build (assert enabled) | `-DNDEBUG` build (assert compiled out) |
|---|---|---|---|
| `<= 0` | `<= chall_at` (`size - 36`) | Normal completion | Normal completion |
| `1` | `chall_at + 16 = iv_at` (`size - 20`) | `SIGABRT` at line 374 | Overwrites `chall` (16 B), which line 381 immediately overwrites with `chall`; stays inside `s->size` |
| `2` | `chall_at + 32 = ctr_at` (`size - 4`) | `SIGABRT` at line 374 | Silently corrupts all 16 bytes of `iv` at `sig + s->iv_at` (never restored); stays 4 B inside `s->size`, so even ASan does not report an OOB write |
| `k >= 3` | `size + (16*k - 36)` | `SIGABRT` at line 374 | Corrupts `iv` (16 B) **and** writes `16*k - 36` bytes **past `sig + s->size`** (heap-buffer-overflow on an `s->size`-byte buffer) |

### 3. Verified Layout Geometry and Exact Unground Opening Distributions

Verified via a 100% clean-room Python implementation of the FAEST v3.0 seed-tree layout, exact dynamic programming over the complete binary tree with `leaves = (tau + larger) << depth` (with explicit achievable hidden-leaf witnesses), and 100,000 uniform unground challenge trials per parameter set (note that `naest2`, `naest3`, and `variant` share identical `(tau, grind, t_open)` and trailing 36-byte layouts with the corresponding 128s/128f parameter sets):

| Parameter set | `tau, grind, t_open` | `nodes_at` | `chall_at` | `iv_at` | `ctr_at` | `size` (B) | Exact max `o.count` | Mean `o.count` | `P(> t_open)` (abort) | `P(>= t_open+2)` (`iv` corrupt) | `P(>= t_open+3)` (OOB past `size`) | Max OOB past `size` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| FAEST-128s (`aes`) | `11, 7, 102` | 2398 | 4030 | 4046 | 4062 | 4066 | 121 | 111.96 | 97.54% | 96.42% | 94.84% | 268 B |
| FAEST-EM-128s (`em`) | `11, 7, 103` | 1782 | 3430 | 3446 | 3462 | 3466 | 121 | 111.96 | 96.42% | 94.84% | 92.73% | 252 B |
| FAEST-128f (`aes`) | `17, 8, 108` | 3406 | 5134 | 5150 | 5166 | 5170 | 120 | 106.38 | 35.94% | 27.86% | 20.70% | 156 B |
| FAEST-EM-128f (`em`) | `17, 8, 105` | 2454 | 4134 | 4150 | 4166 | 4170 | 120 | 106.38 | 60.22% | 52.39% | 44.34% | 204 B |
| `variant-aes` / `naest3-aes` 128s | `11, 7, 102` | 4598 | 6230 | 6246 | 6262 | 6266 | 121 | 111.96 | 97.54% | 96.42% | 94.84% | 268 B |
| `variant-em` / `naest3-em` 128s | `11, 7, 103` | 3982 | 5630 | 5646 | 5662 | 5666 | 121 | 111.96 | 96.42% | 94.84% | 92.73% | 252 B |
| `em (14, 15, 94)` (`measure.out` L15) | `14, 15, 94` | — | — | — | — | 3658 | 113 | 101.90 | 93.47% | 90.95% | 87.65% | 268 B |
| `em (11, 16, 98)` (`measure.out` L16) | `11, 16, 98` | — | — | — | — | 3386 | 112 | 103.64 | 88.70% | 84.56% | 79.21% | 188 B |

Note on `P(o.count <= 102)` consistency with `measure.out`: `1 - 0.9754 = 0.0246` gives expected grinding trials `2^7 / 0.0246 ≈ 5,203`, closely matching `measure.out` line 11 (`observed_tries = 5229`, `predicted_tries = 5527`).

### 4. Audit of All In-Repo Callers and Sanitizer Coverage

Every caller of `sign()` under `notes/000011-bitcoin-upgrade/scripts/faest/` was audited:

- `bench.c` (lines 20, 33, 45): creates a separate scheme `loose = scheme_new(rel, tau, bits, 160)` solely for `sign(loose, sig, &w, key, m, rho, 1)` on a stack buffer `u8 sig[MAX_SIGNATURE]` (`32768` bytes). Exact DP over all valid `scheme_new` pairs (`tau <= 32`, `3 <= depth <= 20`, `1 <= grind <= 27`) confirms the global maximum opening size is `127 <= 160`, so `bench.c` never triggers the overflow.
- `test.c` (lines 105, 139, 256–257): uses `skip_grinding = 0` everywhere except line 257, where line 256 explicitly constructs `scheme_new(RELATIONS + 1, 19, 3, 140)` (commented as leaving room for any opening; exact max `o.count = 125 <= 140`) with static `sig[MAX_SIGNATURE]`.
- `pitfalls.c` (line 48) and `reference.py` (line 41): always pass `skip_grinding = 0`.
- `scripts/sanitize.sh` (lines 21–27) and `results/sanitize-faest.txt`: compile and run only `test.c` without `-DNDEBUG`, so neither ASan nor unit tests ever exercise `sign(..., skip_grinding=1)` on a standard `t_open` or with `-DNDEBUG`.

### 5. Clean-Room Synthetic C Harness Verification

A standalone clean-room C harness (modeling only the FAEST-128s layout `nodes_at=2398, chall_at=4030, iv_at=4046, ctr_at=4062, size=4066, t_open=102`, initial `iv` write at `iv_at`, assert-only guard, `16 * count` write loop, and trailing `chall`/`ctr` writes — without including or compiling any third-party pinned source) confirmed:

1. **Default build (`gcc -O1`):** `count = 102` exits `0` with `iv` intact; `count = 103` and `count = 105` abort at `assert(open_count <= s->t_open)` with exit code `134` (`SIGABRT`).
2. **Release ASan build (`gcc -O1 -DNDEBUG -fsanitize=address`):**
   - `count = 103` (`excess = 1`): completes with exit `0`, `end_offset = 4046`, `iv_intact = 1` (overwrote `chall`, then restored it).
   - `count = 104` (`excess = 2`): completes with exit `0` and **no ASan error**, `end_offset = 4062 <= 4066`, but **`iv_intact = 0`** (all 16 bytes of `iv` silently overwritten).
   - `count = 105` (`excess = 3`): triggers `ERROR: AddressSanitizer: heap-buffer-overflow` on a 16-byte write starting at `base + 4062`, overrunning the 4066-byte heap allocation by 12 bytes (and up to 268 bytes at `count = 121`).
3. **Checked runtime guard (`if (open_count > s->t_open) return 0;`):** `count = 121` exits `0` with `ok = 0`, `iv_intact = 1`, and zero ASan findings under `-DNDEBUG -fsanitize=address`.

### 6. Recommended Remediation

- Replace the debug-only `assert(o.count <= s->t_open)` at `voleith.h` line 374 with an unconditional runtime check (e.g., `if (o.count > s->t_open) abort();` matching line 372's grinding-exhaustion handling, or returning `0` on failure before writing nodes, or capping the write loop in `skip_grinding` mode if an invalid-by-design benchmark buffer is intended).
- Update the doc comment on `sign()` at lines 330–331 to state explicitly that `skip_grinding != 0` requires `s->t_open` to accommodate the unground opening size (or handles oversize openings according to the chosen runtime check).

### Subagent Verification

- **Clean-room worker** (`antigravity`/`gemini`) statically traced `voleith.h`, `bench.c`, `test.c`, `pitfalls.c`, `reference.py`, `sanitize.sh`, and `measure.out` at `PIN-R4-anthropic-000011`, computed exact signature layout offsets and 100,000-trial unground opening distributions, and ran a clean-room synthetic C/ASan harness modeling the FAEST-128s buffer layout across default, `-DNDEBUG`, and guarded builds.
- **Red-team auditor** (`antigravity`/`gemini`) independently re-verified all 7 blob SHAs, line numbers, `sign()` write/rewrite ordering (confirming `iv` is never restored after L341), all in-repo callers, `low` severity precedent, and wrote an independent exact complete-binary-tree DP + coordinate-ascent witness finder proving all reported maxima (`121`, `120`, `113`, `112`, `125`, and global max `127 <= 160`) exact. Auditor's `evidence_receipts` `pin_index` polish was verified and applied, and the scratch helper script was excluded from submission.
