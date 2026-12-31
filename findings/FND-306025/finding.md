---
id: "FND-306025"
type: "finding"
title: "Tutorial Model.wots verifier accepts bad lengths, blocks, and counters"
summary: >-
  On SHRINCS/libshrincs tutorial@0c572e74, Model.wots.shrincs_wots_verify
  omits length, 16-byte block-width, and 16-bit counter checks. It accepts
  overlong, empty, re-split, and negative or >=65536 counters that
  Sec.wots.scheme and src/wots.c reject; verify_modelE omits c < 65536.
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents: []
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-994498"
lease: "LSE-352061"
finding_type: "discrepancy"
targets:
  - "SPC-libshrincs-ssprove-tutorial"
  - "CON-libshrincs-proof-architecture"
claimed_severity: "low"
severity_argument: >-
  Low under policy/severity.yaml: a concrete specification-model discrepancy in
  a Tier-1 formal-review target (SHRINCS/libshrincs tutorial branch at
  0c572e74). It does not break the C implementation (src/wots.c fixes the
  514-byte signature layout and reads a 16-bit counter) or the SSProve
  reduction (Sec.wots.scheme checks size sg.1 == 32 and fixes 16-byte blocks),
  but Model.wots.shrincs_wots_verify is billed as the shared ground-truth model
  and silently accepts four malformed input classes whenever a caller or future
  lemma invokes it outside verify_modelE's extra preconditions.
claim: >-
  In SHRINCS/libshrincs tutorial branch at 0c572e747430af5a4fa7ddd7d3089fdffeb59d7d,
  Model.wots.shrincs_wots_verify (proof/model/wots.v L346-366) checks only
  valid_digest and T_sf equality without checking length sig = 32, Forall
  (fun b => length b = 16) sig, or 0 <= counter < 65536. Because list indexing
  defaults to zero_block (iteration.v L26; wots.v L86-87), 0-step chain_iter
  returns its input verbatim (wots.v L166), T_sf hashes concat(complete_ends)
  (wots.v L358), and H_grind encodes counter via to_byte counter 2 (wots.v L132;
  address.v L232-236; byte.v L68), the model verifier returns true on overlong
  (len=33), short/empty (len=0,1), non-16-byte re-split blocks across adjacent
  digit-15 chains, and wrapped negative or >=65536 Z counters; verify_modelE
  (model_bridge.v L614-618) bridges only size sig = 32 and map decode16 sig,
  and still omits c < 65536.
assumptions:
  - "Analyzes SHRINCS/libshrincs branch tutorial at commit 0c572e747430af5a4fa7ddd7d3089fdffeb59d7d (PIN-R4-libshrincs-tutorial)."
  - "All source definitions were read verbatim from commit-pinned blobs; SHA-256 counterexample computation was executed in standalone Python (evidence/verify_model_wots.py) rather than inside a Rocq runtime."
evidence: >-
  Read commit-pinned tutorial@0c572e74 files: docs/SSPROVE_SECURITY_REVIEW.tex
  L235-261 (blob e376b52e), proof/assumptions/ssprove.v L79-91 (blob 54f081fd),
  proof/model/wots.v L86-87, L113-132, L162-170, L346-366 (blob 3715eb94),
  proof/model/iteration.v L23-27 (blob 716ba724), proof/model/address.v
  L70-74, L232-246 (blob 055aeb02), proof/model/byte.v L66-79 (blob b6886cdc),
  proof/ssprove/wots/scheme.v L170-182 (blob 3e15a573),
  proof/ssprove/wots/model_bridge.v L605-640 (blob f0eaaef1), and src/wots.c
  L213-255 (blob 10fd0c5d). Reproduced all four invalid-signature classes in
  evidence/verify_model_wots.py with concrete SHA-256 witness counter=1459.
finder_confidence: 0.98
prior_art: >-
  Distinct from FND-056716 (tutorial VST public.v ADRS preconditions),
  FND-086742 (main/hgrind 16-bit sig_ctr vs tutorial nat in R_grind),
  GRV-035186 (libshrincs-full SSProve complete_ends), GRV-038475 (main
  Sec.wots.scheme size check), and GRV-034840 / GRV-038519 (main spec.v and
  Sec.wots.scheme counter bound). None examines tutorial Model.wots.shrincs_wots_verify
  accepting overlong, empty, re-split non-16-byte blocks, and wrapped Z counters.
pins:
  - pin: "PIN-R4-libshrincs-tutorial"
    path: "docs/SSPROVE_SECURITY_REVIEW.tex"
    blob: "e376b52e7f95da4ca0ece51b1f9a1734f76f6dad"
    lines: "235-261"
    symbol: "sec:trust and sec:review-start; make audit runs Print Assumptions queries in proof/assumptions/ssprove.v"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/docs/SSPROVE_SECURITY_REVIEW.tex#L235-L261"
links:
  - type: "about"
    target: "SPC-libshrincs-ssprove-tutorial"
  - type: "about"
    target: "CON-libshrincs-proof-architecture"
---

## What the text says

In `docs/SSPROVE_SECURITY_REVIEW.tex` (lines 235–261), `make audit` runs `Print Assumptions` from `proof/assumptions/ssprove.v`. That file (lines 79–91) presents `Model.wots` as the ground-truth model bridged by `verify_modelE`. In `src/wots.c` (lines 213–255), a WOTS+C signature is a fixed 514-byte array: a 2-byte big-endian counter and 32 16-byte chain tips.

## The issue

This finding is about the `libshrincs` tutorial Rocq model (`proof/model/wots.v`), not the SHRINCS specification itself. `Model.wots.shrincs_wots_verify` (lines 346–366) checks only the constant-sum digest gate and public-key equality, omitting length, 16-byte block-width, and 16-bit counter checks. Because out-of-bounds reads default to a 16-byte zero block, zero-step chaining returns its input unchanged, `T_sf` hashes concatenated ends, and `H_grind` wraps `counter` modulo 65536 via `to_byte counter 2`, it accepts overlong, short or empty, re-split non-16-byte, and negative or 65536-and-above counters.

## Does it matter

C and the SSProve games verifier reject malformed lengths and block widths, so runtime verification and the security reduction still hold. However, downstream lemmas calling `Model.wots.shrincs_wots_verify` directly inherit an over-permissive ground-truth verifier, and `verify_modelE` itself still omits `c < 65536`.

## What would fix it

Guard `Model.wots.shrincs_wots_verify` with `length sig = 32`, 16-byte block widths, and `0 <= counter < 65536` (or fixed-width types), and add `c < 65536` to `verify_modelE`.

## Words I introduce

None.

---

## Detailed source trace (`SHRINCS/libshrincs` at `0c572e747430af5a4fa7ddd7d3089fdffeb59d7d`)

Because `PIN-R4-libshrincs-tutorial` indexes only the tutorial guide files under `docs/`, the Rocq and C files in the same commit tree (`0c572e747430af5a4fa7ddd7d3089fdffeb59d7d`) are cited below by exact path, git blob SHA-1, line range, and commit-pinned permalink:

1. **Audit claim (`proof/assumptions/ssprove.v` L79–91, blob `54f081fd103dede15257a10737737eceed48db80`):**
   - Permalink: https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/assumptions/ssprove.v#L79-L91
   - States that `Sec.wots.model_bridge`'s headline lemmas (including `verify_modelE`, L90) prove "the games scheme computes the same thing as the ground-truth `Model.wots` at the concrete truncated-SHA256 instantiation."

2. **Missing checks in `Model.wots.shrincs_wots_verify` (`proof/model/wots.v` L86–87, L130–132, L162–170, L346–366, blob `3715eb94c6fa07b4c0c82b1f91f00e56c88d2ca4`):**
   - Permalink: https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/model/wots.v#L346-L366
   - `complete_ends` (L346–352) iterates `i` over `0..31` and reads `sig[i]` via the `l[i] := nth i l default` notation (`proof/model/iteration.v` L26, blob `716ba724119f8c4d5f7c70cdc92c64e10c4e54bf`, https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/model/iteration.v#L23-L27) where `default_block := zero_block := repeat zero_byte 16` (`wots.v` L86–87).
     - **Class 1 (Overlong `sig`, `length sig > 32`):** Elements at indices `>= 32` are never read, so appending arbitrary blocks leaves `complete_ends` identical.
     - **Class 2 (Short/empty `sig`, `length sig < 32`):** Missing indices silently default to `zero_block` (16 zero bytes), so `sig = []` evaluates identically to 32 all-zero chain tips.
   - `shrincs_wots_chain_iter` (L162–170, https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/model/wots.v#L162-L170) has base case `| O => fun _ => X` (L166). When `ds[i] = w_pred = 15`, `w_pred - ds[i] = 0`, so `sig[i]` is returned verbatim regardless of `length sig[i]`. Then `shrincs_wots_pubkey_from_sig` (L356–358) hashes `concat (complete_ends ...)`.
     - **Class 3 (Non-16-byte re-split blocks):** Whenever two adjacent chains satisfy `ds[j] = ds[j+1] = 15`, moving bytes across the boundary between `sig[j]` and `sig[j+1]` (for example `(17B, 15B)` or `(32B, 0B)`) preserves `concat (complete_ends ...)` byte-for-byte, so `T_sf` recovers the exact same `pk`.
   - `H_grind` (L130–132, https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/model/wots.v#L130-L132) encodes `counter : Z` via `to_byte counter 2` (`proof/model/address.v` L232–236, blob `055aeb02b7f3f0e496c8a32cb26612a85d96d906`, https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/model/address.v#L232-L236), which emits `[byte_mod256 (x / 256); byte_mod256 x]` using modular `machine.Byte.repr` (`proof/model/byte.v` L66–79, blob `b6886cdc72e96cc3dda9ca6dc573a8305d993709`, https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/model/byte.v#L66-L79).
     - **Class 4 (Wrapped `Z` counters):** For every integer `k`, `to_byte (c + 65536 * k) 2 = to_byte c 2`, so `shrincs_wots_verify` accepts infinitely many negative and `>= 65536` counters.

3. **Comparison with `Sec.wots.scheme`, `model_bridge.v`, and `src/wots.c`:**
   - `proof/ssprove/wots/scheme.v` L178–181 (blob `3e15a573697b656722f144793303ddb915016cc8`, https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/ssprove/wots/scheme.v#L178-L181) requires `size sg.1 == wcp_chain_count P` (`32`), types every element as fixed 16-byte `N_shrincs`, and types the counter as `nat` (non-negative, though unbounded above).
   - `proof/ssprove/wots/model_bridge.v` L614–618 (blob `f0eaaef1b8601a63366482fbe5f7d6cb3fe0a561`, https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/ssprove/wots/model_bridge.v#L614-L618) bridges only under the explicit hypothesis `size sig = chain_count_shrincs` and the fixed-width `map decode16 sig` embedding, while quantifying over arbitrary `c : nat` with no `c < 65536` bound.
   - `src/wots.c` L213–255 (blob `10fd0c5d4cd7047af81c0c6a21e0065744736419`, https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/src/wots.c#L213-L255) takes `const uint8_t sig[static restrict SHRINCS_WOTS_SIG_BYTES]` (`514` bytes = `2 + 32*16`) and reads a 16-bit counter `((uint32_t)sig[0] << 8) | ((uint32_t)sig[1])`, so all four classes are unrepresentable in C.

## Concrete WOTS+C counterexample (`evidence/verify_model_wots.py`)

With `pk_seed = 000102030405060708090a0b0c0d0e0f`, `sk_seed = 101112131415161718191a1b1c1d1e1f`, `M = 00*32`, and anchor `(nh=0, ni=0)` using the exact `SF_SHRINCS_WOTS_*` tags (`16, 17, 21, 22` from `proof/model/address.v` L70–74):

- `counter = 1459` (`to_byte 1459 2 = 05b3`) produces valid constant-sum digits (`sum(ds) = 240`) with adjacent maximum digits `ds[29] = 15` and `ds[30] = 15`.
- Honest public key: `pk = 995d047548343baea47773b3a094fc82`.
- All-zero-tip public key: `pk_zero = ab8fe68752c184fef381fc6025b00882`.
- Running `python3 evidence/verify_model_wots.py` prints:

```text
counter=1459 sum(ds)=240 ds[29]=15 ds[30]=15
pk=995d047548343baea47773b3a094fc82
pk_zero=ab8fe68752c184fef381fc6025b00882
to_byte(1459,2) == to_byte(-64077,2) == to_byte(66995,2) == 05b3
overlong(33)=True empty(0)=True short(1)=True
resplit(17B,15B)=True resplit(32B,0B)=True
wrapped_neg(-64077)=True wrapped_hi(66995)=True
```
