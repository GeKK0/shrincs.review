---
id: "FND-323059"
type: "finding"
title: "sender_create_outputs overwrites aliased recipients[1]->scan_pubkey, deriving an alien shared secret"
summary: "In secp521r1_silentpayments_sender_create_outputs (main_impl.h:157-292), writing generated_outputs[0] at L278 mutates a 1-byte-aliased recipients[1]->scan_pubkey from P1 to valid curve point P2, deriving an alien ECDH shared_secret(P2) at L268 and returning 1 with 0 ARG_CHECK errors."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
  subagents: []
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-995461"
lease: "LSE-371157"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "157-292"
    symbol: "secp521r1_silentpayments_sender_create_outputs"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L157-L292"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "28-36"
    symbol: "p521_sp_recipient_sort_cmp"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L28-L36"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "112-134"
    symbol: "p521_sp_create_output_pubkey"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L112-L134"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1_silentpayments.h"
    blob: "0770169b74e1b7a70339859f5cfdf465e2b82ed0"
    lines: "43-88"
    symbol: "secp521r1_silentpayments_recipient, secp521r1_silentpayments_sender_create_outputs"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1_silentpayments.h#L43-L88"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/doc/silentpayments.md"
    blob: "28fca25dbfb66ed748d91e17e01faf407d6100d3"
    lines: "1-35"
    symbol: "Silent Payments module documentation"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/doc/silentpayments.md#L1-L35"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1.h"
    blob: "af846ba67a23e32a20e0dd7029c91af005a806dd"
    lines: "90-92"
    symbol: "secp521r1_pubkey"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1.h#L90-L92"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "262-276"
    symbol: "secp521r1_pubkey_load, secp521r1_pubkey_save"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L262-L276"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "329-345"
    symbol: "secp521r1_ec_pubkey_cmp"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L329-L345"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "865-873"
    symbol: "p521_ge_to_bytes"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L865-L873"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - type: "cites"
    target: "FND-241800"
  - type: "cites"
    target: "FND-166813"
  - type: "cites"
    target: "FND-287703"
  - type: "cites"
    target: "FND-117061"
  - type: "cites"
    target: "FND-108602"
  - type: "cites"
    target: "GRV-073116"
  - type: "cites"
    target: "GRV-084389"
targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-schnorr-nonces-protections"]
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_silentpayments_sender_create_outputs (p521/src/modules/silentpayments/main_impl.h:157-292) writes each 132-byte output pubkey into generated_outputs[recipients[i]->index] inside the output loop (L278 -> p521_sp_create_output_pubkey at L112-134 -> secp521r1_pubkey_save at L130) while subsequent iterations still read later recipients' scan_pubkey (L259, L261) and spend_pubkey (L278 -> L120) directly from caller memory. Neither p521/include/secp521r1_silentpayments.h (L43-88) nor p521/doc/silentpayments.md (L1-35) documents a non-aliasing precondition between generated_outputs and recipients. Because secp521r1_pubkey (p521/include/secp521r1.h:90-92) has 1-byte alignment (unsigned char data[132]), placing generated_outputs[0] at arena + 5 and recipients[1] at 8-byte-aligned arena + 136 creates a valid-alignment 1-byte tail overlap (&generated_outputs[0]->data[131] == &recipients[1]->scan_pubkey.data[0]). When recipients[1]->scan_pubkey is the NIST P-521 point P1 = (x1, y_even) with x1 < 2^520 (byte 0 == 0x00), r0 sorts before r1 under p521_sp_recipient_sort_cmp (main_impl.h:28-36, either r0.scan == P1 with index 0 < 1 or distinct packed66(P0) < packed66(P1)), and iteration 0 satisfies the precondition y_out0[65] == 0x01 (generated_outputs[0]->data[131] == 0x01; otherwise 254/256 outputs fail closed in secp521r1_pubkey_load at L259/L261 and 0x00 leaves P1 unchanged), L183 zero-fill leaves P1 intact, L202 validation passes with 0 ARG_CHECK errors, L278 overwrites byte 0 of recipients[1]->scan_pubkey from 0x00 to 0x01—silently mutating it into valid curve point P2 = (x1 + 2^520, y_even)—and iteration i = 1 loads P2 at L261 and derives the alien ECDH shared_secret(P2) at L268 instead of shared_secret(P1), returning 1 with 0 ARG_CHECK errors under the default aborting illegal_callback. This cross-iteration mutation persists completely even after applying FND-241800's L285 removal fix."
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect.') and matches accepted low Silent Payments aliasing precedents FND-241800, FND-287703, FND-166813, and FND-117061. Disjoint caller buffers are unaffected, no in-tree caller passes overlapping buffers, and triggering requires a 1-byte tail overlap plus y_out0[65] == 0x01, but the public API documents no non-aliasing rule and silently mutates recipients[1]->scan_pubkey into P2 to derive an alien ECDH shared secret while returning 1, surviving past FND-241800's L285 fix."
assumptions:
  - "Standard ILP32/LP64/LLP64 ABI where secp521r1_pubkey (unsigned char data[132]) has 1-byte alignment and alignof(size_t) <= 8; the caller places generated_outputs[0] at offset 5 and recipients[1] at 8-byte-aligned offset 136 inside a dynamically allocated workspace (no declared type), with all writes to byte 136 occurring via unsigned char * (memset at L183, p521_ge_to_bytes at L130), avoiding alignment, const-object, and strict-aliasing UB."
  - "Default aborting illegal_callback is active; P1 = (x1, y_even) and P2 = (x1 + 2^520, y_even) are exact NIST P-521 curve points whose 132-byte internal encodings differ solely in byte 0 (0x00 vs 0x01); r0 sorts before r1 via p521_sp_recipient_sort_cmp (main_impl.h:28-36: r0.scan == P1 with index 0 < 1, or packed66(P0) < packed66(P1)); and iteration 0 produces generated_outputs[0]->data[131] == y_out0[65] == 0x01."
  - "Static source verification and standalone stdlib python3 -I NIST P-521 / libp521/v4 SHAKE256 byte-arena verification only; no upstream C code was compiled or executed on the host."
evidence: "Standalone stdlib python3 -I NIST P-521 + libp521/v4 SHAKE256 byte-arena verification (evidence/repro.py) asserting y_out0[65] == 0x01 (generated_outputs[0]->data[131] == 0x01) and packed66(P0) < packed66(P1) for Witness A (same scan_pubkey P1, spend0 = 821*G, disjoint out1 = 01bf0bf14dba458ff3f66f9c vs overlap alien P2 out1 = 006d449eaa8658174bfec8cc) and Witness B (distinct scan_pubkeys P0 = 185*G with packed66(P0) < packed66(P1), spend0 = 632*G, disjoint out1 = 01ca03fa6ef61ca5f1d5c381 vs overlap alien P2 out1 = 006d449eaa8658174bfec8cc), both returning 1 with 0 ARG_CHECK errors and persisting identically under FND-241800's L285-only fix, plus a precondition control (spend0 = 1*G, y_out0[65] == 0xf4 -> aborts at L259 under default callback, or ret = 0 with 2 ARG_CHECKs at L259/L261 under non-aborting callback) and pre-loop snapshot control."
evidence_receipts:
  - claim: "secp521r1_silentpayments_sender_create_outputs sorts via p521_sp_recipient_sort_cmp (main_impl.h:28-36, packed66 order) and writes generated_outputs at L278 while later iterations read recipients[i]->scan_pubkey (L259/L261) and derive shared_secret (L268)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of p521/src/modules/silentpayments/main_impl.h lines 28-36, 112-134, and 157-292 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - claim: "p521/include/secp521r1_silentpayments.h (L43-88) and p521/doc/silentpayments.md (L1-35) state no non-aliasing requirement between generated_outputs and recipients."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Checked complete header declaration and full 35-line Silent Payments doc file at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - claim: "Exact stdlib P-521 + libp521/v4 byte-arena model (evidence/repro.py) verifies y_out0[65]==0x01 and packed66(P0)<packed66(P1) produce alien shared_secret(P2) output 006d449eaa8658174bfec8cc (ret=1, arg_checks=0) persisting under L285-only fix, while y_out0[65]==0xf4 fails closed at L259/L261."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Pure Python stdlib arithmetic and byte-arena model in evidence/repro.py; no upstream C code compiled or executed."
    evidence_path: "findings/FND-323059/evidence/repro.py"
finder_confidence: 0.96
prior_art: "Strictly distinct from FND-241800 (accepted low): FND-241800 overlaps generated_outputs[0] with the same recipient recipients[0]->scan_pubkey so L285 re-reads the mutated key while recipients[1]->scan_pubkey remains intact at P1, deriving the correct shared_secret(P1) with k erroneously reset to 0; fixing FND-241800 (updating current_scan_pubkey before L278 and deleting L285) leaves this cross-iteration recipients[1]->scan_pubkey corruption completely open, as proven by both Witness A (same scan key) and Witness B (distinct scan keys packed66(P0) < packed66(P1), where L285 plays no role), both deriving an alien ECDH shared_secret(P2). Strictly distinct from FND-166813 (accepted low, L278 overwriting recipients[0]->index causing out-of-bounds array indexing; no index field is overlapped here), FND-287703 (accepted low, found_outputs overlapping tx_outputs in recipient_scan_outputs), FND-117061 (L183 pre-zeroing outpoint/seckeys/keypairs), and FND-108602 (missing output zeroing on early error returns). Also distinct from null-result graveyard records GRV-073116 (which analyzed only full same-object aliasing wiped to 0x00^132 by L183 and failing closed at L202/L205) and GRV-084389 (which analyzed isolated p521_sp_create_output_pubkey output==spend aliasing at L112-134 and full-alias L183 zeroing, leaving cross-iteration 1-byte tail overlap onto recipients[1]->scan_pubkey with y_out0[65]==0x01 untested)."
---

## What the text says

In `rbitcoin-org/libsecp521r1`, `secp521r1_silentpayments_sender_create_outputs` (`p521/src/modules/silentpayments/main_impl.h`, lines 157-292) zeroes every `generated_outputs[i]` (lines 181-184), validates all `recipients[i]` (lines 199-208), sorts `recipients` by 66-byte packed scan key and index (`p521_sp_recipient_sort_cmp`, lines 28-36), and writes each 132-byte output at line 278 inside the loop. Neither `p521/include/secp521r1_silentpayments.h` (lines 43-88) nor `p521/doc/silentpayments.md` documents a non-aliasing rule between `generated_outputs` and `recipients`.

## The issue

This finding is about the `libsecp521r1` C library, not the SHRINCS scheme. Writing `generated_outputs[0]` at line 278 runs before later iterations read `recipients[1]->scan_pubkey` at lines 259 and 261. Under a valid-alignment 1-byte tail overlap over a leading-zero `x` scan key `P1`, when recipient 0 sorts first and writes trailing byte `y_out0[65] == 0x01`, entry zeroing and validation succeed, iteration 0 mutates `recipients[1]->scan_pubkey` into valid curve point `P2`, and iteration 1 derives an alien ECDH shared secret for `P2`, returning `1` with zero illegal-argument errors.

## Does it matter

No in-tree caller passes overlapping buffers and triggering requires `y_out0[65] == 0x01`, so disjoint callers are unaffected. Still, the undocumented aliasing hazard silently mutates a later recipient's scan key across iterations to derive an alien shared secret while returning `1`, surviving even after removing the line 285 re-read.

## What would fix it

Document a strict non-aliasing requirement between `generated_outputs` and `recipients` in `p521/include/secp521r1_silentpayments.h`, or snapshot all validated recipient pubkeys and indices into scratch memory before writing any `generated_outputs[i]`.

## Words I introduce

None.

## Detailed Analysis

### 1. Verified Pinned Source and Blob Table

Every file and line range below was verified directly against `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258`:

| Path | Lines | Verified Blob SHA | Role |
|---|---|---|---|
| `p521/src/modules/silentpayments/main_impl.h` | `157-292` | `6c109d312c71c08a3f45acb6a9fe7493c84b7fb6` | `secp521r1_silentpayments_sender_create_outputs` (L181-184 memset, L199-208 validate, L255 sort, L259/L261/L268 read & ECDH, L278 write) |
| `p521/src/modules/silentpayments/main_impl.h` | `28-36` | `6c109d312c71c08a3f45acb6a9fe7493c84b7fb6` | `p521_sp_recipient_sort_cmp` (lexicographic `packed66(scan_pubkey)` order via `secp521r1_ec_pubkey_cmp`, tie-broken by `index`) |
| `p521/src/modules/silentpayments/main_impl.h` | `112-134` | `6c109d312c71c08a3f45acb6a9fe7493c84b7fb6` | `p521_sp_create_output_pubkey` (L120 spend load, L130 `secp521r1_pubkey_save`) |
| `p521/include/secp521r1_silentpayments.h` | `43-88` | `0770169b74e1b7a70339859f5cfdf465e2b82ed0` | `secp521r1_silentpayments_recipient` layout & sender API declaration (no aliasing restriction) |
| `p521/doc/silentpayments.md` | `1-35` | `28fca25dbfb66ed748d91e17e01faf407d6100d3` | Silent Payments documentation (zero aliasing/overlap mentions) |
| `p521/include/secp521r1.h` | `90-92` | `af846ba67a23e32a20e0dd7029c91af005a806dd` | `secp521r1_pubkey` (`unsigned char data[132]`, 1-byte alignment) |
| `p521/src/p521_impl.h` | `262-276` | `96863a2cd061c76388cd4fe181b1edc6cbefa648` | `secp521r1_pubkey_load` / `secp521r1_pubkey_save` |
| `p521/src/p521_impl.h` | `329-345` | `96863a2cd061c76388cd4fe181b1edc6cbefa648` | `secp521r1_ec_pubkey_cmp` (66-byte `SECP521R1_EC_PACKED` `memcmp`, zeroing failed serializations) |
| `p521/src/group_impl.h` | `865-873` | `e4879a33d4acb762f2fd5531d3a1b34d925a21b7` | `p521_ge_to_bytes` (`BE66(x) \|\| BE66(y)` via `unsigned char *`) |

### 2. Root Cause: Mid-Loop Write-Before-Read Aliasing Across Iterations

Inside `secp521r1_silentpayments_sender_create_outputs` (`p521/src/modules/silentpayments/main_impl.h:157-292`):
1. Lines 181-184 zero every `generated_outputs[i]` (`132` bytes).
2. Lines 199-208 validate every `recipients[i]` (`index == i`, valid `scan_pubkey`, valid `spend_pubkey`).
3. Line 255 sorts the `recipients` pointer array using `p521_sp_recipient_sort_cmp` (`main_impl.h:28-36`), which orders strictly by `secp521r1_ec_pubkey_cmp` (`p521_impl.h:329-345`, lexicographic 66-byte `packed66(scan_pubkey)`) and breaks ties by `index`. Thus recipient 0 precedes recipient 1 whenever either `r0.scan == r1.scan` (with `index 0 < 1`) or `packed66(P0) < packed66(P1)`.
4. Inside the loop (`for (i = 0; i < n_recipients; i++)`), line 278 writes the 132-byte output pubkey `BE66(x) || BE66(y)` into `generated_outputs[recipients[i]->index]` via `p521_sp_create_output_pubkey` -> `secp521r1_pubkey_save` -> `p521_ge_to_bytes`.
5. On subsequent iteration `i = 1`, lines 259 and 261 re-read `recipients[1]->scan_pubkey` directly from caller memory, and line 268 computes `p521_sp_create_shared_secret(shared_secret, &pk, &seckey_sum_scalar)` using whatever point now resides in `recipients[1]->scan_pubkey`.

Because `secp521r1_pubkey` is `struct { unsigned char data[132]; }` (1-byte aligned), a caller placing:
- `recipients[0]` at `arena + 512` (8-byte aligned, disjoint),
- `generated_outputs[1]` at `arena + 800` (disjoint),
- `generated_outputs[0]` at `arena + 5` (bytes `5..136`, 1-byte aligned), and
- `recipients[1]` at `arena + 136` (bytes `136..407`, 8-byte aligned)

creates a valid-alignment 1-byte tail overlap at `arena[136]`:
`&generated_outputs[0]->data[131] == &recipients[1]->scan_pubkey.data[0]`.

Using the exact NIST P-521 same-`y` point pair `P1 = (x1, y_even)` and `P2 = (x1 + 2^520, y_even)`:
- `x1 = 0x00016c4ae80d94ab62d27c7bf5a23509c965b4f35ad2b65b05a34de71e512019d3f82823da1f5155dbc1720560e17d004127aa8fba61d6c7d1bee7ba5674b317829f` (`data[0] == 0x00`)
- `x2 = x1 + 2^520` (`data[0] == 0x01`), bytes `1..131` identical
- `y_even = 0x0199f6e0a8ec30b2ec208b5ce6974e284865c708b59221711ff48f3167441f1f0b96422d4920822fe25f9f20f55bc8574e08ea2ce5a8bce4015036b285fe16031b4c`

**Critical `y_out0[65] == 0x01` precondition:** Because `P1.data[0] == 0x00`, the entry `memset` at line 183 writes `0x00` over `0x00`, leaving `recipients[1]->scan_pubkey == P1` untouched so line 202 passes with zero `ARG_CHECK` errors. On iteration `i = 0`, silent cross-iteration mutation requires the trailing output byte `generated_outputs[0]->data[131] == y_out0[65] == 0x01` (otherwise, for `254/256` outputs with `y_out0[65] >= 0x02`, the overwritten `x >= 2^521 > p` fails closed in `secp521r1_pubkey_load` at L259/L261, and for `1/256` outputs with `y_out0[65] == 0x00`, `P1` remains unchanged). When `y_out0[65] == 0x01`, L278 overwrites `arena[136]` to `0x01`, mutating `recipients[1]->scan_pubkey` into valid curve point `P2`. On iteration `i = 1`, line 259 sees `P2 != current_scan_pubkey`, line 261 loads valid `P2` with zero `ARG_CHECK` errors, line 268 derives the **alien ECDH shared secret `shared_secret(P2)`**, and line 278 writes `spend1 + sp_tweak(shared_secret(P2), 0) * G` into `generated_outputs[1]`, returning `1`.

### 3. Deterministic Reproduction (`evidence/repro.py`)

Running `python3 -I evidence/repro.py` (`sender_sk = 1`, `outpoint = 0x11^36`, `spend1 = 2*G`) asserts `generated_outputs[0]->data[131] == y_out0[65] == 0x01` and `packed66(P0) < packed66(P1)`, verifying two positive witnesses, a precondition-necessity control (`y_out0[65] == 0xf4`, where the default aborting `illegal_callback` aborts on the first `ARG_CHECK` inside `secp521r1_ec_pubkey_cmp` -> `secp521r1_ec_pubkey_serialize` at `p521_impl.h:319`, while the non-aborting model records `arg_checks = 2` at L259 and L261 and returns `0`), and disjoint / L285-fix / snapshot controls:

| Witness / Configuration | `r0.scan` / `r0.spend` (`y_out0[65]`) | `r1.scan` | Return / `ARG_CHECK` | `generated_outputs[1]` x-prefix (`12` bytes) | Shared Secret / Outcome |
|---|---|---|---|---|---|
| **Witness A (same scan key)** — Disjoint control | `P1` / `821*G` (`0x01`) | `P1` | `1` / `0` | `01bf0bf14dba458ff3f66f9c` | `shared_secret(P1)`, `k = 1` (expected) |
| **Witness A** — 1-byte tail overlap (unmodified) | `P1` / `821*G` (`0x01`) | `P1` | `1` / `0` | **`006d449eaa8658174bfec8cc`** | **Alien `shared_secret(P2)`**, `k = 0` |
| **Witness A** — Overlap + `FND-241800` L285 fix | `P1` / `821*G` (`0x01`) | `P1` | `1` / `0` | **`006d449eaa8658174bfec8cc`** | **STILL alien `shared_secret(P2)`**, `k = 0` |
| **Witness A** — Overlap + pre-loop snapshot fix | `P1` / `821*G` (`0x01`) | `P1` | `1` / `0` | `01bf0bf14dba458ff3f66f9c` | `shared_secret(P1)`, `k = 1` (fixed) |
| **Witness B (`packed66(P0) < packed66(P1)`)** — Disjoint control | `185*G` / `632*G` (`0x01`) | `P1` | `1` / `0` | `01ca03fa6ef61ca5f1d5c381` | `shared_secret(P1)`, `k = 0` (expected) |
| **Witness B** — 1-byte tail overlap (unmodified) | `185*G` / `632*G` (`0x01`) | `P1` | `1` / `0` | **`006d449eaa8658174bfec8cc`** | **Alien `shared_secret(P2)`**, `k = 0` |
| **Witness B** — Overlap + `FND-241800` L285 fix | `185*G` / `632*G` (`0x01`) | `P1` | `1` / `0` | **`006d449eaa8658174bfec8cc`** | **STILL alien `shared_secret(P2)`**, `k = 0` |
| **Witness B** — Overlap + pre-loop snapshot fix | `185*G` / `632*G` (`0x01`) | `P1` | `1` / `0` | `01ca03fa6ef61ca5f1d5c381` | `shared_secret(P1)`, `k = 0` (fixed) |
| **Precondition Control (`y_out0[65] != 0x01`)** — Overlap | `P1` / `1*G` (`0xf4`) | `P1` | `0` / `2` | `None` (aborts at L259 / fails closed) | `secp521r1_pubkey_load` fails at L259/L261 |

### 4. Honest Caveats and Checked Non-Defects

1. **No in-tree overlapping callers and `1/256` trailing-byte precondition:** Inspecting callers of `secp521r1_silentpayments_sender_create_outputs` across `p521/` confirms all in-tree callers (`p521/src/test_verify.c`, `p521/src/ctime_tests.c`) pass disjoint arrays, and even under a 1-byte tail overlap silent mutation requires `generated_outputs[0]->data[131] == y_out0[65] == 0x01` (otherwise `secp521r1_pubkey_load` fails closed or leaves `P1` unchanged), keeping severity conservatively at `low`.
2. **Sibling `recipient_scan_outputs` check (no defect on `shared_secret` / `unlabeled_spend_pubkey`):** In `secp521r1_silentpayments_recipient_scan_outputs` (`main_impl.h:519-715`), `shared_secret[66]` is a stack-local buffer (L533) rather than a caller pointer, and `unlabeled_spend_pubkey` is loaded once into local `unlabeled_spend_pubkey_ge` at L598 before the `k` loop (L609-710) and never re-read from caller memory.

### 5. Explicit Distinction from Prior Art

- **Strictly distinct from `FND-241800` (accepted `low`):** `FND-241800` overlaps `generated_outputs[0]` with the *same* recipient `recipients[0]->scan_pubkey`, causing only the post-write re-read at L285 (`current_scan_pubkey = recipients[i]->scan_pubkey`) to observe mutated bytes while `recipients[1]->scan_pubkey` stays intact at `P1` (so L268 still derives the genuine `shared_secret(P1)` and only resets `k = 0`). Applying `FND-241800`'s fix (updating `current_scan_pubkey` before L278 and deleting L285) leaves this cross-iteration defect completely open, as verified by both Witness A and Witness B (`P0 = 185*G` with `packed66(P0) < packed66(P1)`, where `r0` and `r1` are in separate scan-key groups and L285 has zero effect), both deriving an alien ECDH `shared_secret(P2)`.
- **Strictly distinct from `FND-166813` (accepted `low`):** `FND-166813` overlaps `generated_outputs` with `recipients[0]->index` (offset 264), causing out-of-bounds array indexing at L278 and `p521_sp_recipient_restore_order` (L149-152). Here `index` is never overlapped and `restore_order` completes cleanly with `ret = 1`.
- **Strictly distinct from `FND-287703` (accepted `low`), `FND-117061`, and `FND-108602`:** `FND-287703` covers `found_outputs` overlapping `tx_outputs` in `recipient_scan_outputs`; `FND-117061` covers L183 pre-zeroing of `outpoint`, `seckeys`, or `keypairs`; `FND-108602` covers missing output zeroing on early error returns.
- **Distinct from null-result graveyard records `GRV-073116` and `GRV-084389`:** `GRV-073116` examined only full same-type `generated_outputs[i] == &recipients[j]->scan_pubkey` / `spend_pubkey` aliasing, where L183 zeroes all 132 bytes to `0x00^132` and L202/L205 fails closed (`y == 0`); `GRV-084389` examined isolated `p521_sp_create_output_pubkey` `output == spend` aliasing (L112-134) and full-alias L183 zeroing. Neither tested valid-alignment 1-byte tail overlap over a leading-zero `x` key (`P1.data[0] == 0x00`) with `y_out0[65] == 0x01`, which survives L183 and L202 cleanly and mutates `recipients[1]->scan_pubkey` into `P2` at L278.
