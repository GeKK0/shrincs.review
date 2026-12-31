---
id: "FND-242114"
type: "finding"
title: "Silent Payments tests check only round-trip self-consistency, leaving sp/* SHAKE256 tags unpinned"
summary: "No test or vector ties p521_shake256_v4_init out_len to p521_shake256_v4_finish, and unlike HD, Schnorr, and Adaptor, all three Silent Payments v4 hash sites (sp/inputs, sp/sharedsecret, sp/label) lack independent known-answer vectors; unilateral out_len or tag edits pass every shipped test."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-959623"
lease: "LSE-281240"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Matches the informational row of policy/severity.yaml (severity-4): a concrete, actionable test-coverage defect in a pinned upstream baseline implementation that leaves a specified requirement untested. p521/doc/silentpayments.md (lines 7-15) specifies three libp521/v4 SHAKE256 derivations (sp/inputs, sp/sharedsecret, and sp/label with D(66, tag, ...) and top-7-bit masking), while p521_shake256_v4_init and v4_finish accept out_len separately with no runtime parity check. Because every shipped Silent Payments test only round-trips sender, scanner, and label lookup through the same internal helpers, changing out_len in v4_init alone (e.g., 66 to 64 while keeping v4_finish at 66) or altering domain tags or framing passes every test while silently breaking wire interoperability with independent implementations."
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 (PIN-EXT-ext-libsecp521r1), all three in-scope Silent Payments libp521/v4 SHAKE256 hash derivations in p521/src/modules/silentpayments/main_impl.h — sp/inputs (L50-66, v4_init L57 / v4_finish L60), sp/sharedsecret (L90-110, v4_init L97 / v4_finish L100), and sp/label (L341-377, v4_init L359 / v4_finish L362), specified in p521/doc/silentpayments.md:7-15 — have zero independent known-answer vectors anywhere in p521/src/test_verify.c, p521/src/tests.c, p521/src/tests_exhaustive.c, p521/src/ctime_tests.c, p521/fuzz/fuzz_p521.c, p521/src/testdata/roasbeef_vectors.h, p521/vectors/roasbeef_packed66/*, or p521/tools/reference.py. Furthermore, no runtime check (p521/src/shake256.h:12-17, p521/src/shake256_impl.h:131-147), unit test, or vector asserts that the out_len passed to p521_shake256_v4_init equals the out_len passed to p521_shake256_v4_finish. Unlike HD, Schnorr, and Adaptor (which are pinned against external Roasbeef vectors in test_verify.c:168-274), test_silentpayments (test_verify.c:478-618) checks only round-trip self-consistency across sender, scanner, and label lookup using the same internal helpers, so a unilateral edit changing out_len in v4_init (e.g., 66 to 64 while leaving v4_finish at 66), changing a domain tag, or altering framing at any of the three Silent Payments sites still passes every shipped test while diverging from the documented specification."
targets:
  - "COD-ext-libsecp521r1-shake256-hash-sizing"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-shake256-hash-sizing"
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "cites"
    target: "GRV-106509"
    note: "Source record that raised LEAD-auto-GRV-106509-2 asking whether tests or vectors tie v4_init and v4_finish out_len; this finding answers no and identifies the concrete Silent Payments known-answer vector gap where even vector mismatch fails to catch a one-sided edit."
  - type: "cites"
    target: "GRV-072923"
    note: "Prior null result establishing that no runtime check enforces out_len parity between v4_init and v4_finish and all 27 in-tree sites match today."
  - type: "cites"
    target: "GRV-103456"
    note: "Prior null result cataloging v4 transcript coverage across vector files and noting no vector covers sp/*."
  - type: "cites"
    target: "GRV-141479"
    note: "Prior null result observing that Silent Payments tests only round-trip sender and receiver without fixing sp/* out_len 66; this finding formalizes the actionable vector-gap defect with independent known-answer reference values and a mutation-blindness demonstration."
  - type: "cites"
    target: "FND-112165"
    note: "Prior accepted vector-gap finding on zero-length v4 frames; this finding covers the distinct absence of independent known-answer vectors for all three Silent Payments v4 hash tags."
  - type: "cites"
    target: "FND-154255"
    note: "Prior accepted vector-gap finding on secp521r1_tagged_shake256 multi-block squeezes; distinct from the Silent Payments sp/* hash sites."
assumptions:
  - "Static read-only inspection of rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 (PIN-EXT-ext-libsecp521r1); all cited file blobs verified via git hash-object. No upstream C or Python code was compiled or executed."
  - "Independent pure-Python (python3 -I) FIPS 202 SHAKE256 and NIST P-521 group-law model used to derive reference digests/outputs and test unilateral v4_init out_len mutations on the exact test_verify.c:497-522 inputs."
evidence: "Verified exact blob SHAs at commit 5576d1da62415864b2046e0e208ad63f89d95258: p521/src/shake256.h (9a9e80e5357f84a2b8967fd8b6b833bd68625ecf, 34 lines), p521/src/shake256_impl.h (c83552060c21676b6322ce9bc6d93e13d68b273c, 149 lines), p521/src/p521_impl.h (96863a2cd061c76388cd4fe181b1edc6cbefa648, 911 lines), p521/src/modules/silentpayments/main_impl.h (6c109d312c71c08a3f45acb6a9fe7493c84b7fb6), p521/doc/silentpayments.md (28fca25dbfb66ed748d91e17e01faf407d6100d3), p521/src/tests.c (d6e5dcc2728174aebed50d5a26c335980b8f4d4a, 662 lines), p521/src/test_verify.c (1fb434483a53abc660fb0ad4d2fd02f4a6713806, 1101 lines), p521/src/ctime_tests.c (ae2df246c225fc0d39776ca1858ed25c598b32b4, 550 lines), p521/fuzz/fuzz_p521.c (6c75db8d26b8f794849b686633cebd1f22950f40, 315 lines), p521/src/testdata/roasbeef_vectors.h (bee12590f11a62b276cabf98b4e6bbd0adffbe6b, 551 lines), p521/tools/reference.py (4dd44db5c391bfacae057644829274447fe477a5, 492 lines), p521/vectors/roasbeef_packed66/{shake256,hd,adaptor}.txt. p521_shake256 holds only {s[25], pos, finalized}; v4_init (shake256_impl.h:131-141) absorbs BE64(out_len) unsaved and v4_finish (L143-147) squeezes its own out_len without comparison. tests.c has zero SHAKE256 or Silent Payments calls; roasbeef_vectors.h has 57 arrays covering only HD, Schnorr, Adaptor, and MuSig2 (all 3 hd.txt .input transcripts verified to embed BE64(130) matching 130-byte .stream); tools/reference.py has no Silent Payments module. test_verify.c:478-618 (test_silentpayments), ctime_tests.c:362-409,474,521-531, and fuzz_p521.c:231-255 never compare any sp/inputs, sp/sharedsecret, or sp/label digest, tweak, label, or output pubkey against an external constant. In a clean-room Python model of test_verify.c:497-522 (sk_in1=0x11111, sk_in2=0x22222, scan_sk=0x33333, spend_sk=0x44444, outpoint=0xab*36, m=1), specified D(66,...) yields input_hash prefix 01cea1617f7dbfa62b40463cc82f4ea0, label_tweak prefix 01f4059238dfe24f718824ec5bb4267b, out0 prefix 0000a345be45e32bf893d315d6aea36f, out1 prefix 809edf064536f89dc74a8753db2c7e65; mutating v4_init out_len to 64 (leaving v4_finish at 66) at sp/inputs, sp/sharedsecret, or sp/label changes out0/out1 prefixes (out0 -> 802b54443a9c4cb3d6ef67c04ceb6dca or 0026786606355830e2e873ab0566a520; out1 -> 80cddf2511168e3b9170b72b4aa01d0c) while preserving every sender-scanner and spend-key invariant checked in test_silentpayments."
finder_confidence: 0.94
prior_art: "Checked /work/repo/findings/, /work/repo/graveyard/, open PRs, and MCP duplicate_check (duplicate: false, max similarity 0.294). No prior finding (FND-*) reports the missing external known-answer test vectors for Silent Payments sp/inputs, sp/sharedsecret, and sp/label. Earlier findings FND-112165, FND-154255, and FND-164644 cover distinct SHAKE256 test-coverage gaps (zero-length frames, tagged_shake256 multi-block squeezes, and long-message Schnorr challenges). Earlier null-result graveyard records GRV-072923, GRV-097755, and GRV-106509 established that v4_init and v4_finish lack runtime out_len parity checks while all 27 call sites match today; GRV-103456, GRV-109397, and GRV-141479 noted as null results that no vector file covers sp/* and Silent Payments tests only round-trip sender and scanner. This finding directly answers TASK-959623 (LEAD-auto-GRV-106509-2) and records the concrete Silent Payments known-answer vector gap with independent reference values and mutation-blindness verification."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/shake256.h"
    blob: "9a9e80e5357f84a2b8967fd8b6b833bd68625ecf"
    lines: "12-32"
    symbol: "p521_shake256 struct and v4_init/v4_finish declarations"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/shake256.h#L12-L32"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/shake256_impl.h"
    blob: "c83552060c21676b6322ce9bc6d93e13d68b273c"
    lines: "131-147"
    symbol: "p521_shake256_v4_init and p521_shake256_v4_finish"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/shake256_impl.h#L131-L147"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "50-66"
    symbol: "p521_sp_calculate_input_hash_scalar"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L50-L66"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "90-110"
    symbol: "p521_sp_create_output_tweak"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L90-L110"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "341-377"
    symbol: "secp521r1_silentpayments_recipient_label_create"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L341-L377"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/doc/silentpayments.md"
    blob: "28fca25dbfb66ed748d91e17e01faf407d6100d3"
    lines: "7-15"
    symbol: "Domain-Separated Hashes specification"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/doc/silentpayments.md#L7-L15"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "478-618"
    symbol: "test_silentpayments"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L478-L618"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests.c"
    blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
    lines: "648-662"
    symbol: "main (field, scalar, and group tests only)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L648-L662"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/testdata/roasbeef_vectors.h"
    blob: "bee12590f11a62b276cabf98b4e6bbd0adffbe6b"
    lines: "1-20"
    symbol: "Roasbeef packed66 vector table (HD, Schnorr, Adaptor, MuSig2 only)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/testdata/roasbeef_vectors.h#L1-L20"
follow_ups: []
---

# Silent Payments tests check only round-trip self-consistency, leaving sp/* SHAKE256 tags unpinned

## What the text says

In `rbitcoin-org/libsecp521r1`, `p521_shake256_v4_init` (`p521/src/shake256_impl.h`, lines 131–141) absorbs the 8-byte big-endian `out_len` without storing it in `p521_shake256`, and `p521_shake256_v4_finish` (lines 143–147) squeezes a separate `out_len` argument. `p521/doc/silentpayments.md` (lines 7–15) specifies three framed SHAKE256 derivations — `sp/inputs`, `sp/sharedsecret`, and `sp/label` — each using `D(66, tag, ...)` with top-7-bit masking.

## The issue

No runtime check, unit test, or vector ties `v4_init` and `v4_finish` lengths together. Unlike HD, Schnorr, and Adaptor — which are guarded by external known-answer vectors in `p521/src/test_verify.c` — none of the three Silent Payments hash sites (`sp/inputs`, `sp/sharedsecret`, `sp/label`) has an independent known-answer vector anywhere in the repository. `test_silentpayments` (`test_verify.c`, lines 478–618) checks only round-trip self-consistency through the same internal hash helpers.

## Does it matter

Yes for test coverage and cross-implementation interoperability. Because sender, scanner, and label creation share the same helpers, changing `out_len` in `v4_init` alone (for example `66` to `64`), altering a domain tag, or changing framing at any Silent Payments site still passes every shipped test while silently diverging from the documented specification.

## What would fix it

Add independently computed known-answer vectors to `test_silentpayments` in `p521/src/test_verify.c` checking exact bytes for the `sp/label` tweak and serialized label, the `sp/inputs` scalar in `prevouts_summary`, and the generated unlabeled and labeled output public keys (`out0`, `out1`).

## Words I introduce

None.

## Prior work

This directly answers `TASK-959623` (`LEAD-auto-GRV-106509-2`, raised in `GRV-106509`). Earlier null-result records `GRV-072923` and `GRV-097755` established that `p521_shake256` stores no expected length and all 27 in-tree `v4_init` sites match their `v4_finish` (or XOF) counterparts today. `GRV-103456`, `GRV-109397`, and `GRV-141479` noted as null results that no vector file covers `sp/*` and that Silent Payments tests only round-trip sender and scanner. Earlier accepted `vector-gap` findings `FND-112165`, `FND-154255`, and `FND-164644` cover distinct SHAKE256 test-coverage gaps (zero-length frames, `secp521r1_tagged_shake256` multi-block squeezes, and long-message Schnorr challenges). No prior `FND-*` finding covers the missing external known-answer vectors for Silent Payments `sp/inputs`, `sp/sharedsecret`, and `sp/label`.

## Detailed analysis

### 1. Direct answer to `TASK-959623` (`out_len` parity checks and vectors)

Static inspection across the pinned `rbitcoin-org/libsecp521r1` tree at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`) confirms that **no** runtime assertion, test, or vector ties `p521_shake256_v4_init`'s `out_len` to `p521_shake256_v4_finish`'s `out_len`:

- **Implementation (`p521/src/shake256.h:12-32`, `p521/src/shake256_impl.h:131-147`):** `p521_shake256` contains only `uint64_t s[25]`, `size_t pos`, and `int finalized`. `p521_shake256_v4_init` absorbs `BE64(out_len)` and discards it; `p521_shake256_v4_finish` finalizes, squeezes its own `out_len`, and clears `st` with no `VERIFY_CHECK`. Both helpers have `static` internal linkage. The sole public v4 wrapper, `secp521r1_tagged_shake256` (`p521/src/p521_impl.h:787-798`), passes a single `outlen` to both calls, so mismatched lengths cannot be requested through the public API.
- **Core unit tests (`p521/src/tests.c:1-662`):** Contains only `run_field_tests`, `run_scalar_tests`, and `run_group_tests` (`main` at lines 648–662). Zero references to `shake256`, `v4_init`, `v4_finish`, `tagged_shake256`, or Silent Payments.
- **Verification suite (`p521/src/test_verify.c:1-1101`):**
  - `secp521r1_selftest()` (called at line 1084; defined at `p521/src/p521_impl.h:142-146`) delegates to `p521_selftest_passes()` (`L89-118`), which checks GCC `memcmp`, `SHA-512("abc")`, generator validity, and — on the SHAKE256 side — only raw unframed empty `SHAKE256("", 32)` (`L112-115`).
  - `secp521r1_tagged_shake256` is invoked only three times (lines 890–892) with `outlen` 0, 16, and 16, checking only return value `== 1` (never output bytes).
  - `test_roasbeef_vectors` (lines 163–462) exercises 46 of 57 arrays from `p521/src/testdata/roasbeef_vectors.h` across HD, Schnorr, Adaptor, and MuSig2; every vector is a matched-length protocol output.
- **Vector files & reference script (`p521/vectors/roasbeef_packed66/{shake256,hd,adaptor}.txt`, `p521/src/testdata/roasbeef_vectors.h`, `p521/tools/reference.py`):** All 57 arrays cover HD, Schnorr, Adaptor, and MuSig2 only. Pure-Python parsing of all three `hd.txt` `.input` transcripts (`hd/master`, `hd/hardened`, `hd/normal`) verifies that each embeds `BE64(130)` matching its 130-byte `.stream` digest. `reference.py` `derive(size, tag, parts)` (lines 170–179; `_frame` at lines 166–167) uses one `size` parameter for both `struct.pack(">Q", size)` and `h.digest(size)` and implements no Silent Payments functions.
- **Other test binaries (`p521/src/tests_exhaustive.c`, `p521/src/ctime_tests.c`, `p521/fuzz/fuzz_p521.c`):** None directly checks `v4_init`/`v4_finish` length parity or compares Silent Payments outputs against external vectors (`ctime_tests.c:362-409` and `474, 521-531` check constant-time taint propagation; `fuzz_p521.c:231-255` checks label parse/serialize round-trip and scan crash freedom).

### 2. Concrete vector gap on all three Silent Payments `v4` SHAKE256 sites

For in-scope HD (`p521/src/modules/hd/main_impl.h`, 5 `v4_init` sites across 4 tags `hd/id`, `hd/master`, `hd/hardened`, and `hd/normal` in both `derive_priv` and `derive_pub`), Schnorr (`schnorr/aux`, `schnorr/nonce`, `schnorr/challenge`), and Adaptor (`schnorr/adaptor/nonce`), external Roasbeef vectors in `test_verify.c:168-274` would immediately fail if a future edit changed `out_len` in `v4_init` alone.

By contrast, all three in-scope Silent Payments `v4_init`/`v4_finish` call sites in `p521/src/modules/silentpayments/main_impl.h` have **zero** external known-answer vectors:

1. `"sp/inputs"` (`p521_sp_calculate_input_hash_scalar`, `main_impl.h:50-66`, `v4_init` L57 / `v4_finish` L60, `out_len = 66`): called by both `secp521r1_silentpayments_sender_create_outputs` (L249) and `secp521r1_silentpayments_recipient_prevouts_summary_create` (L448).
2. `"sp/sharedsecret"` (`p521_sp_create_output_tweak`, `main_impl.h:90-110`, `v4_init` L97 / `v4_finish` L100, `out_len = 66`): called by both `p521_sp_create_output_pubkey` (sender, L116) and `secp521r1_silentpayments_recipient_scan_outputs` (scanner, L620).
3. `"sp/label"` (`secp521r1_silentpayments_recipient_label_create`, `main_impl.h:341-377`, `v4_init` L359 / `v4_finish` L362, `out_len = 66`): its output is fed back into `test_silentpayments` as both the sender's `labeled_spend_pk` (L514) and the scanner's lookup table `lcache` (L510–511, L530).

Every assertion in `test_silentpayments` (`test_verify.c:478-618`) checks only internal self-consistency: label serialize/parse round-trip (L510–513), sender-to-scanner output matching (L522–532, L549–568, L598–615), spending-key consistency `spend_sk + fo.tweak` against `fo.output` (L535–546), and negative rejection of tampered `prevouts_summary` / invalid sender keys (L570–595). No expected digest, tweak, label, or output public key byte is compared against an external constant.

### 3. Independent reference verification and mutation-blindness demonstration

Using an isolated read-only pure-Python (`python3 -I`) implementation of NIST P-521 arithmetic and FIPS 202 `hashlib.shake_256` on the exact inputs constructed in `test_verify.c:497-522` (`sk_in1 = 0x11111`, `sk_in2 = 0x22222`, `scan_sk = 0x33333`, `spend_sk = 0x44444`, `outpoint = 0xab * 36`, label `m = 1`, with `r0` unlabeled at `k = 0` and `r1` labeled at `k = 1` per tie-breaking on `index` in `p521_sp_recipient_sort_cmp` L35):

| Variant (`v4_init` `out_len` for `sp/inputs`, `sp/sharedsecret`, `sp/label`; `v4_finish` fixed at 66) | `input_hash` (first 16 B) | `label_tweak` (first 16 B) | `packed66(out0)` (first 16 B) | `packed66(out1)` (first 16 B) | `test_silentpayments` round-trip invariants |
|---|---|---|---|---|---|
| Spec `D(66, ...)` (`66, 66, 66`) | `01cea1617f7dbfa62b40463cc82f4ea0` | `01f4059238dfe24f718824ec5bb4267b` | `0000a345be45e32bf893d315d6aea36f` | `809edf064536f89dc74a8753db2c7e65` | Pass |
| Mutate `sp/inputs` (`64, 66, 66`) | `00a2fca05478cfc39fd209085722bafd` | `01f4059238dfe24f718824ec5bb4267b` | `802b54443a9c4cb3d6ef67c04ceb6dca` | `00ef73da993a8e1441e2246065bd9920` | Pass (diverges from spec) |
| Mutate `sp/sharedsecret` (`66, 64, 66`) | `01cea1617f7dbfa62b40463cc82f4ea0` | `01f4059238dfe24f718824ec5bb4267b` | `0026786606355830e2e873ab0566a520` | `011e7cd943ef0f34d0b72983c6d81d26` | Pass (diverges from spec) |
| Mutate `sp/label` (`66, 66, 64`) | `01cea1617f7dbfa62b40463cc82f4ea0` | `00d8a6bd7610f63b021d5ee95b786249` | `0000a345be45e32bf893d315d6aea36f` | `80cddf2511168e3b9170b72b4aa01d0c` | Pass (diverges from spec) |

In all three mutated rows, the `v4_init` length disagrees with `v4_finish`'s 66-byte squeeze and violates `p521/doc/silentpayments.md:7-15`, changing the derived tweaks and payment public keys completely while leaving every assertion in `test_silentpayments` satisfied.

### 4. Scope and limits

All source files were inspected statically at `PIN-EXT-ext-libsecp521r1` commit `5576d1da62415864b2046e0e208ad63f89d95258`; no repository C or Python code was compiled or executed. Out-of-scope modules (`musig`, `ecdh`, `ellsq`) are excluded from `PIN-EXT-ext-libsecp521r1` and not part of this claim. No implementation bug in the current Silent Payments hash calls is claimed — all three currently pass `66` to both `v4_init` and `v4_finish`; the finding is strictly the absence of independent known-answer vectors covering these three specified derivations.
