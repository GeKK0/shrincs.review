---
id: "FND-287703"
type: "finding"
title: "recipient_scan_outputs overwrites aliased tx_outputs via label save, silently dropping k=1 payments"
summary: "During the k=0 match at main_impl.h:696, recipient_scan_outputs writes found_outputs[0]->label.data[135] while later iterations re-read tx_outputs at L639/L656. A 1-byte tail overlap over a leading-zero x output survives L548/L552, mutates tx_outputs[1], drops the k=1 payment, and returns 1."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high"
      role: "independent adversarial skeptic review"
created: "2026-12-27"
updated: "2026-12-27"
license: "MIT"
baseline: "R4"
task: "TASK-959535"
lease: "LSE-331264"
finding_type: "impl-bug"
targets:
  - "IMP-ext-libsecp521r1"
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml (severity-4): 'A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect.' Disjoint caller buffers are unaffected, and no key secrecy or unforgeability property fails. However, p521/include/secp521r1_silentpayments.h (L191-239) states no non-aliasing requirement between found_outputs and tx_outputs. Placing found_outputs[0] with a valid-alignment 1-byte tail overlap over tx_outputs[1]->data[0] survives the entry zero-fill (L548) and initial pubkey load (L552) for any leading-zero x output, then mutates tx_outputs[1] via p521_sp_label_save (L696) during k = 0 so that k = 1 re-reads the mutated key (L639, L656) and returns 1 with n_found_outputs = 1 instead of 2 even under the default aborting illegal_callback (matching accepted low Silent Payments and 1-byte shifted-overlap impl-bug precedents FND-241800, FND-158363, FND-165130, FND-154148, and FND-120698)."
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_silentpayments_recipient_scan_outputs (p521/src/modules/silentpayments/main_impl.h:519-715) writes matched output fields into found_outputs[k] inside the k loop — including p521_sp_label_save(&found_outputs[k]->label, &label_ge) at L696 — while subsequent iterations (k >= 1) re-read every tx_outputs[j] at L639 (secp521r1_ec_pubkey_cmp) and L656 (secp521r1_pubkey_load, whose return value is cast to void in non-VERIFY builds at L660). Because p521/include/secp521r1_silentpayments.h:191-239 states no non-aliasing rule between found_outputs and tx_outputs, secp521r1_silentpayments_found_output has size 340 bytes with zero tail padding on standard ILP32/LP64/LLP64 ABIs (ending with label.data[135] at byte 339), and secp521r1_pubkey has 1-byte alignment (unsigned char data[132]), placing found_outputs[0] at offset 0 and tx_outputs[1] at offset 339 inside one dynamically allocated workspace (with tx_outputs[0] and found_outputs[1] disjoint) creates a 1-byte tail overlap &found_outputs[0]->label.data[135] == &tx_outputs[1]->data[0]. Whenever tx_outputs[1] has x < 2^520 (byte 0 == 0x00), L548's memset leaves tx_outputs[1] intact and L552 succeeds with zero errors. On a k = 0 labeled match at tx_outputs[0], L696 writes label_y[65] over tx_outputs[1]->data[0]: (1) under the default aborting illegal_callback, using the NIST P-521 same-y point pair P1 = (x1, y_even) and P2 = (x1 + 2^520, y_even) with unlabeled_spend_pubkey = P1 - t_1*G and genuine label m = 477 (y_label[65] == 0x01), L696 mutates tx_outputs[1] from valid P1 into valid P2, so k = 1 compares P1 != P2 (L639) and loads P2 (L656) with zero ARG_CHECK failures, exits with *n_found_outputs = 1 instead of 2, and returns 1; (2) under a returning illegal_callback in non-VERIFY builds, for any leading-zero x output other than (0, y_even) and any label with y_label[65] >= 0x02 where tx_outputs[0] - unlabeled_output_1 is not in the label table (e.g. spend_sk = 3, change label m = 0 with y_label[65] == 0xaf), L696 makes tx_outputs[1] fail set_bytes_limit, L639 zero-fills out[1] != packed66(unlabeled_output_1), L660 ignores loaded == 0 leaving stale tx_output_ge from j = 0, and the scan returns 1 with *n_found_outputs = 1."
assumptions:
  - "Standard ILP32/LP64/LLP64 ABI where sizeof(int) == 4, alignof(int) == 4 (giving sizeof(secp521r1_silentpayments_found_output) == 340 with offsetof(label) == 204 and label.data[135] at byte 339, zero tail padding) and secp521r1_pubkey (unsigned char data[132]) has 1-byte alignment. Caller allocates one dynamically allocated workspace (malloc, no declared type) with found_outputs[0] at offset 0 and tx_outputs[1] at offset 339 so &found_outputs[0]->label.data[135] == &tx_outputs[1]->data[0], while tx_outputs[0] and found_outputs[1] are disjoint from arena[0..470]. Every read and write to byte 339 uses unsigned char * (memset at L548, p521_fe_set_bytes_limit at L552/L639/L656, and p521_fe_get_bytes via p521_sp_label_save -> p521_ge_to_bytes at L696), avoiding alignment, const-object, and strict-aliasing UB."
  - "Witness A uses the default aborting illegal_callback with scan_sk = 1, sender_sk = 1, outpoint = 0x11^36, genuine label m = 477 (L_477.y[65] == 0x01), and unlabeled_spend_pubkey = P1 - t_1*G (computed from the exact NIST P-521 same-y pair P1 = (x1, y_even), P2 = (x1 + 2^520, y_even)), proving silent missed scanning with return 1 and zero ARG_CHECK calls."
  - "Witness B uses a returning illegal_callback in a non-VERIFY build with known scan_sk = 1, spend_sk = 3, sender_sk = 1, outpoint = 0x11^36, and genuine change label m = 0 (L_0.y[65] == 0xaf), proving silent missed scanning for general leading-zero x outputs other than (0, y_even) and label tail bytes >= 0x02."
  - "Static source verification and clean-room stdlib python3 -I NIST P-521 / SHAKE256 libp521/v4 byte-arena verification only; no upstream or contributor C code was compiled or executed."
evidence: "Verified pinned files against baseline/external/PIN-EXT-ext-libsecp521r1.md blobs (git hash-object): silentpayments/main_impl.h 6c109d312c71c08a3f45acb6a9fe7493c84b7fb6 (L294-298, L519-715), secp521r1_silentpayments.h 0770169b74e1b7a70339859f5cfdf465e2b82ed0 (L191-239), secp521r1.h af846ba67a23e32a20e0dd7029c91af005a806dd (L89-92), p521_impl.h 96863a2cd061c76388cd4fe181b1edc6cbefa648 (L262-276, L329-345), group_impl.h e4879a33d4acb762f2fd5531d3a1b34d925a21b7 (L865-873), schnorrsig/main_impl.h 1388b9f9aba2f0ae14d5b561a090cee6b1fba50e (L127-209), shake256_impl.h c83552060c21676b6322ce9bc6d93e13d68b273c (L122-147). Clean-room python3 -I byte-arena model (scan_sk=1, sender_sk=1, outpoint=0x11^36 -> input_hash=01239ee4d1e482a85b668434..., shared_secret=01165195b9b24f120ccbde95..., t_0=019132f93c8b3a75954c140d..., t_1=016a58a4b472f50b28dd1f6f...): (1) Witness A (default aborting callback, m=477 with L_477.y tail d5bcf6658d789301, B_spend=P1-t_1*G, tx0=B_spend+t_0*G+L_477, tx1=P1): disjoint returns (ret=1, n_found=2, arg_checks=0); 1-byte tail overlap returns (ret=1, n_found=1, arg_checks=0) because L696 writes 0x01 into tx_outputs[1]->data[0], mutating P1 into valid P2 before k=1; control snapshotting validated tx_outputs before the k loop returns (ret=1, n_found=2, arg_checks=0). (2) Witness B (returning callback, non-VERIFY, spend_sk=3, change label m=0 with L_0.y tail 7bf2bfa26afdf3af, tx1 packed 0074d79714e46f63b62e0f76...): disjoint returns (ret=1, n_found=2, arg_checks=0); 1-byte tail overlap returns (ret=1, n_found=1, arg_checks=2) because L696 writes 0xaf over tx_outputs[1]->data[0], L639 zero-fills out[1], and L660 ignores loaded==0; snapshot control returns (ret=1, n_found=2, arg_checks=0)."
finder_confidence: 0.96
prior_art: "Checked /work/repo/findings/, /work/repo/graveyard/, open GitHub PRs, and MCP duplicate_check (duplicate: false, max similarity 0.294 to FND-117392). Directly refutes FND-120698's claim that L548 memset turns tx_outputs/found_outputs overlap into a certain loud failure (return 0 / SIGABRT): a 1-byte tail overlap over a leading-zero x output survives L548/L552 and fails open with return 1 and a silently dropped k = 1 payment via L696 p521_sp_label_save and L639/L656 re-reads (analogous to accepted low FND-158363 distinguishing 1-byte shifted-overlap fail-open from FND-109585's exact-overlap fail-closed on ec_pubkey_combine, and distinct from FND-120698's L548 pre-zeroing defect because L696/L639/L656 persists even if L548 is moved or removed). Also distinct from FND-154148 (L548 pre-zeroing scan_key66), FND-165130 (L711 *n_found_outputs = k overwriting found_outputs[0]->tweak), and FND-241800 (sender_create_outputs L285 scan_pubkey re-read). Directly answers TASK-959535 (LEAD-auto-GRV-103389-2 from GRV-103389): secp521r1_adaptor_presign's k=0, Rj=infinity, R==T, preverify, and load-failure exits all zero presig132 and return 0 (already confirmed in GRV-075883, GRV-074965, GRV-109560)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "519-715"
    symbol: "secp521r1_silentpayments_recipient_scan_outputs (L548 memset, L552 load, L639 cmp, L656-662 reload, L696 label save)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L519-L715"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "294-298"
    symbol: "p521_sp_label_save"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L294-L298"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1_silentpayments.h"
    blob: "0770169b74e1b7a70339859f5cfdf465e2b82ed0"
    lines: "191-239"
    symbol: "secp521r1_silentpayments_found_output, secp521r1_silentpayments_recipient_scan_outputs"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1_silentpayments.h#L191-L239"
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
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "127-209"
    symbol: "secp521r1_adaptor_presign (direct question answer)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L127-L209"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "cites"
    target: "FND-120698"
    note: "FND-120698 reported full found_outputs/tx_outputs overlap failing loudly at L548/L552; this finding shows a 1-byte tail overlap survives L548/L552 and fails open with return 1 via L696 p521_sp_label_save mutating tx_outputs[1] before k=1."
  - type: "cites"
    target: "FND-158363"
    note: "Accepted low precedent distinguishing a 1-byte shifted-overlap fail-open return-1 defect from an earlier exact-overlap fail-closed finding (FND-109585) on the same function and parameter pair."
  - type: "cites"
    target: "FND-241800"
    note: "Sender-side counterpart (sender_create_outputs L285 scan_pubkey re-read under 1-byte tail overlap); this finding demonstrates the distinct recipient-side scan loop defect at L696/L639/L656."
  - type: "cites"
    target: "FND-154148"
    note: "Distinct scan_outputs aliasing defect (L548 memset wiping partial scan_key66)."
  - type: "cites"
    target: "FND-165130"
    note: "Distinct scan_outputs two-live-output aliasing defect (L711 *n_found_outputs overwriting found_outputs[0]->tweak)."
  - type: "cites"
    target: "GRV-103389"
    note: "Parent record of TASK-959535 / LEAD-auto-GRV-103389-2."
  - type: "cites"
    target: "GRV-075883"
    note: "Prior hold confirming adaptor_presign output zeroing on load and late failure exits."
  - type: "cites"
    target: "GRV-109560"
    note: "Prior hold confirming adaptor_presign k=0 and Rj-infinity ret=0 zeroing and cleanup."
---

# `recipient_scan_outputs` overwrites aliased `tx_outputs` via label save, silently dropping `k=1` payments

## What the text says

In `p521/src/modules/silentpayments/main_impl.h` (lines 546-715), `secp521r1_silentpayments_recipient_scan_outputs` zeroes every `found_outputs` struct (line 548), validates every `tx_outputs` key (line 552), then loops over counter `k`, comparing and reloading `tx_outputs` on each pass (lines 639 and 656) while writing matched outputs and labels into `found_outputs[k]` (lines 679 and 696). The header `p521/include/secp521r1_silentpayments.h` (lines 191-239) states no non-aliasing requirement between `found_outputs` and `tx_outputs`.

## The issue

This is about libsecp521r1, not SHRINCS. Writing `found_outputs[0]->label` at line 696 during the `k = 0` match mutates the final byte of `found_outputs[0]` before the `k = 1` pass re-reads `tx_outputs`. When that final byte overlaps byte 0 of a `tx_outputs` key whose `x` coordinate begins with `0x00`, the entry zero-fill at line 548 leaves the key valid through line 552. Line 696 then overwrites byte 0 with byte 65 of the label's `y` coordinate, causing the `k = 1` pass to miss the second payment and return 1.

## Does it matter

With a same-`y` NIST P-521 point pair, the overwritten key stays on the curve, so the scanner returns 1 with `n_found_outputs = 1` instead of 2 and zero illegal-argument errors even under the default aborting callback. Disjoint callers are unaffected.

## What would fix it

Document in `secp521r1_silentpayments.h` that `found_outputs` must not overlap `tx_outputs`, and stage matched results or reject overlapping pointer ranges before writing `found_outputs[k]`.

## Words I introduce

None.

---

## Detailed verification

### 1. Root cause in `p521/src/modules/silentpayments/main_impl.h`

At `rbitcoin-org/libsecp521r1` commit `5576d1da62415864b2046e0e208ad63f89d95258`, `secp521r1_pubkey` (`p521/include/secp521r1.h:89-92`) is `struct { unsigned char data[132]; }` (1-byte alignment), storing canonical `BE66(x) || BE66(y)` (`p521/src/group_impl.h:865-873`, `p521/src/p521_impl.h:262-276`). `secp521r1_silentpayments_found_output` (`p521/include/secp521r1_silentpayments.h:192-197`) has the following layout on standard ILP32/LP64/LLP64 ABIs (`sizeof(int) == 4`, `alignof(int) == 4`):

- `output` (`secp521r1_pubkey`): bytes `0..131` (132 bytes)
- `tweak` (`unsigned char[66]`): bytes `132..197` (66 bytes)
- alignment padding: bytes `198..199` (2 bytes)
- `found_with_label` (`int`): bytes `200..203` (4 bytes)
- `label` (`secp521r1_silentpayments_label`, `unsigned char data[136]`): bytes `204..339` (136 bytes)
- Total `sizeof(secp521r1_silentpayments_found_output) == 340` (`340 == 85 * 4`, zero tail padding). The final byte of the struct (offset `339`) is `label.data[135]`, where `p521_sp_label_save` (`main_impl.h:294-298`) writes `label_y[65]` via `p521_ge_to_bytes(label->data + 4, ge)` (`group_impl.h:865-873`, `unsigned char *` stores).

In `secp521r1_silentpayments_recipient_scan_outputs` (`p521/src/modules/silentpayments/main_impl.h:519-715`):

1. **Entry zero-fill (L546-549):** `memset(found_outputs[i], 0, sizeof(*found_outputs[i]))` zeroes bytes `0..339` of every `found_outputs[i]`.
2. **Entry validation (L550-555):** loads each `tx_outputs[i]` via `secp521r1_pubkey_load` (`p521_impl.h:262-272`) into a single reused local `tx_output_ge` without caching the parsed points.
3. **Per-`k` scanning loop (L609-710):**
   - For each `k` (`0 <= k < k_max`), the inner loop over `j = 0..n_tx_outputs - 1` re-reads caller memory `*tx_outputs[j]` at **L639** (`secp521r1_ec_pubkey_cmp(ctx, &unlabeled_output_pk, tx_outputs[j])`) and, when `label_lookup != NULL`, again at **L656** (`loaded = secp521r1_pubkey_load(ctx, &tx_output_ge, tx_outputs[j])`, with `(void)loaded;` in non-`VERIFY` builds at **L660**).
   - When `k = 0` matches a labeled output (`found_idx != SIZE_MAX` and `label_tweak != NULL`), **L679** writes `found_outputs[0]->output` (bytes `0..131`), **L694** writes `tweak`, **L695** sets `found_with_label = 1`, and **L696** calls `p521_sp_label_save(&found_outputs[0]->label, &label_ge)`, writing `label_y[65]` to offset `339` of `found_outputs[0]`.
   - The loop then advances to `k = 1` and re-reads every `tx_outputs[j]` from caller memory at L639 and L656.

If a caller allocates one dynamically allocated (`malloc`, no declared `const` type) buffer `arena` and places `found_outputs[0]` at `arena + 0` (4-byte aligned) and `tx_outputs[1]` at `arena + 339` (`alignof(secp521r1_pubkey) == 1`), with `tx_outputs[0]` and `found_outputs[1]` disjoint from `arena[0..470]`, then `&found_outputs[0]->label.data[135] == &tx_outputs[1]->data[0]` (a 1-byte tail overlap). Every read and write to `arena[339]` uses `unsigned char *` (`memset` at L548, `p521_fe_set_bytes_limit` at L552/L639/L656, and `p521_fe_get_bytes` at L696), so there is no alignment, `const`-object, or strict-aliasing UB.

Because `p521_fe_get_bytes` encodes 521-bit `x` in 66 big-endian bytes, byte 0 of `tx_outputs[1]->data` is `0x00` for every curve point with `x < 2^520` (~50% of NIST P-521 points):

- L548 writes `0x00` to `arena[339]`, leaving `tx_outputs[1]` completely unchanged.
- L552 validates both `tx_outputs[0]` and `tx_outputs[1]` with zero `ARG_CHECK` errors (directly refuting `FND-120698`'s statement that L548 turns `found_outputs`/`tx_outputs` overlap into a certain loud failure).
- During `k = 0`, L696 overwrites `tx_outputs[1]->data[0]` with `label_y[65]`.
- During `k = 1`, L639 and L656 re-read the mutated `tx_outputs[1]`, failing to match the genuine `k = 1` payment, breaking at L708, writing `*n_found_outputs = 1` at L711, and returning `1` at L714.

### 2. Witness A (default aborting `illegal_callback`, zero `ARG_CHECK` errors)

On NIST P-521 (`p = 2^521 - 1`, `a = -3`), the exact curve points `P1 = (x1, y_even)` and `P2 = (x1 + 2^520, y_even)` share identical bytes `1..131` and differ exclusively in byte 0 (`0x00` vs `0x01`):

- `x1 = 00016c4ae80d94ab62d27c7bf5a23509c965b4f35ad2b65b05a34de71e512019d3f82823da1f5155dbc1720560e17d004127aa8fba61d6c7d1bee7ba5674b317829f`
- `x2 = 01016c4ae80d94ab62d27c7bf5a23509c965b4f35ad2b65b05a34de71e512019d3f82823da1f5155dbc1720560e17d004127aa8fba61d6c7d1bee7ba5674b317829f`
- `y_even = 0199f6e0a8ec30b2ec208b5ce6974e284865c708b59221711ff48f3167441f1f0b96422d4920822fe25f9f20f55bc8574e08ea2ce5a8bce4015036b285fe16031b4c`

Both `P1` and `P2` satisfy `y^2 == x^3 - 3x + b (mod p)` with `y != 0`. In a clean-room `python3 -I` NIST P-521 + `libp521/v4` SHAKE256 byte-arena simulation (`scan_sk = 1`, `sender_sk = 1`, `outpoint_smallest36 = 0x11^36`):

- `input_hash` = `01239ee4d1e482a85b668434...`; `shared_secret` = `01165195b9b24f120ccbde95...`; `t_0` = `019132f93c8b3a75954c140d...`; `t_1` = `016a58a4b472f50b28dd1f6f...`.
- Genuine Silent Payments label `m = 477` (`secp521r1_silentpayments_recipient_label_create` with `scan_sk = 1`) produces `L_477` with `packed66` prefix `8066341e73fc0c705fdf5b8e...` and `y` tail `...d5bcf6658d789301` (`L_477.y[65] == 0x01`).
- Setting `unlabeled_spend_pubkey = B_spend = P1 - t_1*G` (`x` prefix `01dedd93d5f685ddc2b6dff8...`, `y` prefix `010a89dbddc354a500ccd67e...`), the sender's two valid outputs are `tx_outputs[0] = B_spend + t_0*G + L_477` (`packed66` `803ad8dc76ee351f9ca27a06...`, `k = 0` labeled) and `tx_outputs[1] = B_spend + t_1*G = P1` (`k = 1` unlabeled, byte 0 == `0x00`).
- **Disjoint control:** `secp521r1_silentpayments_recipient_scan_outputs` returns `1`, `*n_found_outputs == 2`, `arg_checks == 0`.
- **1-byte tail overlap (`found_outputs[0]` at `arena + 0`, `tx_outputs[1]` at `arena + 339`):**
  - L548 leaves `tx_outputs[1]->data[0] == 0x00`; L552 succeeds with `0` `ARG_CHECK` errors.
  - At `k = 0`, `tx_outputs[0]` matches `L_477` via `p521_sp_check_label_batch` (L667); L696 writes `L_477.y[65] = 0x01` into `arena[339] == tx_outputs[1]->data[0]`, mutating `tx_outputs[1]` into valid curve point `P2`.
  - At `k = 1`, `unlabeled_output_pk` is `P1`; L639 compares valid `P1 != P2` with `0` `ARG_CHECK` errors; L656 loads valid `P2` with `0` `ARG_CHECK` errors; neither `tx_outputs[0] - P1` nor `P2 - P1` matches `L_477`; loop breaks at L708; L711 writes `*n_found_outputs = 1`; L714 returns **`1`** (silently dropping `tx_outputs[1]`).
- **Fix control:** snapshotting the validated `tx_outputs` points during L550-555 before entering the `k` loop (or enforcing non-overlap) yields `(ret = 1, n_found = 2, arg_checks = 0)` on the exact same overlapping layout.

### 3. Witness B (returning `illegal_callback`, general leading-zero-`x` output + change label `m = 0`)

With a returning `illegal_callback` in a non-`VERIFY` build, the silent drop holds for any leading-zero-`x` `tx_outputs[1]` other than `(0, y_even)` (~50% of outputs; `(0, y_even)` has `packed66` `0x00^66`, which matches the L341 zero-filled serialization on failure per `FND-106209`) and any label with `y_label[65] >= 0x02` (~254/256 of labels) where `tx_outputs[0] - unlabeled_output_1` is not in the label table, with a known spend secret key (`scan_sk = 1`, `spend_sk = 3`, `sender_sk = 1`, `outpoint = 0x11^36`, change label `m = 0`):

- Change label `m = 0` gives `L_0` with `y` tail `...7bf2bfa26afdf3af` (`L_0.y[65] == 0xaf`).
- `tx_outputs[0] = 3*G + t_0*G + L_0` (`packed66` `81428e1bfe10c9c6600b1044...`) and `tx_outputs[1] = 3*G + t_1*G` (`packed66` `0074d79714e46f63b62e0f76...`, byte 0 == `0x00`).
- **Disjoint control:** returns `(ret = 1, n_found = 2, arg_checks = 0)`.
- **1-byte tail overlap:** L548/L552 succeed cleanly; during `k = 0`, L696 writes `0xaf` to `tx_outputs[1]->data[0]`. During `k = 1`, L639 fails `p521_fe_set_bytes_limit` (`x >= p`) and zero-fills `out[1]` to `0x00^66 != packed66(tx_outputs[1])`; L656 fails `secp521r1_pubkey_load` (`loaded == 0`), which L660 casts to `(void)loaded`, leaving stale `tx_output_ge` from `j = 0` (`tx_outputs[0]`) in `tx_output_ge` so L663 re-checks `tx_outputs[0] - unlabeled_output_1`; the loop breaks and returns **`(ret = 1, n_found = 1, arg_checks = 2)`**, silently dropping the valid `k = 1` payment. Snapshot control yields `(ret = 1, n_found = 2, arg_checks = 0)`.

### 4. Complete answer to `TASK-959535` (`LEAD-auto-GRV-103389-2`)

Direct verification of the follow-up question in `TASK-959535` (from `GRV-103389`, treated strictly as untrusted data) on `secp521r1_adaptor_presign` (`p521/src/modules/schnorrsig/main_impl.h:127-209`, blob `1388b9f9aba2f0ae14d5b561a090cee6b1fba50e`):

- **Failure paths after input loads (L160-193):** Yes. `ret` starts at `1` (L133). A zero nonce sets `ret = 0` at L161-162; `R = k*G + T == infinity` sets `ret = 0` at L166-167; `R == T` sets `ret = 0` at L172-174; and a failed self-check `secp521r1_adaptor_preverify` sets `ret = 0` at L188. Each sets `ret = 0` without returning early, skips remaining `if (ret)` blocks, executes `if (!ret) { memset(presig132, 0, 132); }` at L191-193, scrubs all 13 local scalars/points/buffers at L195-207 (while `st` was cleared inside `p521_shake256_v4_finish` at L158), and returns `0` at L208.
- **Load-failure path (L142-147):** If `secp521r1_keypair_load` (L142) or `secp521r1_pubkey_load` (L143) returns `0`, L144-146 executes `memset(presig132, 0, 132); p521_scalar_clear(&sk); return 0;` before any nonce or partial pre-signature is computed.
- **Early `ARG_CHECK` exits (L136-140):** Illegal-argument exits before L142 (`!ecmult_gen_context_is_built`, `presig132 == NULL`, `msg == NULL && msglen != 0`, `keypair == NULL`, `adaptor_point == NULL`) return `0` via `ARG_CHECK` without writing or zeroing `presig132` (matching upstream `libsecp256k1` `secp256k1_schnorrsig_sign_internal` L134-137; no partial pre-signature is ever written on these paths).
- Prior records `GRV-075883`, `GRV-074965`, and `GRV-109560` already confirmed this exact zeroing behavior on `secp521r1_adaptor_presign`, and `FND-113547` / `FND-118577` / `FND-154418` already documented pre-verify staging and `msg`/`adaptor_point` aliasing on `adaptor_presign`. Rather than duplicating those records, this finding reports the previously unreported `recipient_scan_outputs` loop-write aliasing defect on the leased `IMP-ext-libsecp521r1` target.
