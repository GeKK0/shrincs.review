---
id: "FND-241800"
type: "finding"
title: "sender_create_outputs re-reads aliased scan_pubkey after write, resetting k to 0 and returning 1"
summary: "After writing output i at main_impl.h:278, sender_create_outputs re-reads recipients[i]->scan_pubkey into current_scan_pubkey at L285. A 1-byte overlap with a leading-zero x scan key survives L183/L202, mutates scan_pubkey to a distinct valid curve point, resets k to 0 at L269, and returns 1."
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
task: "TASK-959129"
lease: "LSE-280880"
finding_type: "impl-bug"
targets:
  - "IMP-ext-libsecp521r1"
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml (severity-4): 'A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect.' Disjoint caller buffers are unaffected, but secp521r1_silentpayments.h states no non-aliasing requirement between generated_outputs and recipients. Placing generated_outputs[0] with a valid-alignment 1-byte tail overlap over recipients[0]->scan_pubkey.data[0] causes L285 to copy the overwritten scan key, resetting k = 0 for the next same-scan-key recipient and returning 1 with duplicate or unfindable outputs even under the default aborting illegal_callback (matching accepted low aliasing impl-bug precedents FND-166813, FND-159850, FND-165130, and FND-117061)."
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_silentpayments_sender_create_outputs (p521/src/modules/silentpayments/main_impl.h:157-292) writes each 132-byte output to generated_outputs[recipients[i]->index] at L278 and then unconditionally re-reads current_scan_pubkey = recipients[i]->scan_pubkey at L285 before L259 compares current_scan_pubkey with recipients[i+1]->scan_pubkey on the next iteration. Because p521/include/secp521r1_silentpayments.h:55-88 states no non-aliasing restriction and secp521r1_pubkey has 1-byte alignment (unsigned char data[132]) on standard ILP32/LP64/LLP64 ABIs, when generated_outputs[0] overlaps only byte 0 of recipients[0]->scan_pubkey inside a dynamically allocated workspace and two recipients share a scan_pubkey with byte 0 == 0x00, L183's memset leaves byte 0 unchanged at 0x00 and L202's pubkey_load succeeds. When L278 writes output_0 with y[65] == 0x01 for the NIST P-521 same-y point pair P1 = (x1, y_even) and P2 = (x1 + 2^520, y_even), L278 mutates recipients[0]->scan_pubkey into valid curve point P2, L285 copies P2 into current_scan_pubkey, L259 compares valid P2 != P1 with zero ARG_CHECK failures (even under the default aborting illegal_callback), L269 resets k = 0, L278 generates output_1 with k = 0 instead of k = 1 (producing a colliding output when spend keys match or a k = 0 output instead of k = 1 when spend keys differ), and the function returns 1. Under a returning illegal_callback, the same L285 re-read resets k = 0 and returns 1 for any leading-zero-x scan key other than (0, y_even) (such as generator G) whenever y_out0[65] != 0x00."
assumptions:
  - "Standard ILP32/LP64/LLP64 ABI where secp521r1_pubkey (unsigned char data[132]) has 1-byte alignment and alignof(size_t) <= 8; the caller places recipients[0] at 8-byte aligned offset 136 and generated_outputs[0] at offset 5 inside one dynamically allocated (malloc, no declared type) workspace so &generated_outputs[0]->data[131] == &recipients[0]->scan_pubkey.data[0]. Writes through generated_outputs[0] use unsigned char * (memset at L183, p521_fe_get_bytes via p521_ge_to_bytes at L130), avoiding const-object and strict-aliasing UB."
  - "Witness A uses the default aborting illegal_callback and the exact NIST P-521 curve-point pair P1 = (x1, y_even) and P2 = (x1 + 2^520, y_even) whose 132-byte internal encodings differ exclusively in byte 0 (0x00 vs 0x01). Because P1's discrete log is unknown, Witness A proves the API-level k = 0 reset and duplicate/wrong output with return 1 under the default aborting callback."
  - "Witness B uses a custom returning illegal_callback with known scan_sk = 1 (scan_pubkey = G, byte 0 == 0x00) and spend_sk = 2 with label m = 1, proving end-to-end missed scanning in recipient_scan_outputs."
  - "Static source inspection and clean-room stdlib python3 -I NIST P-521 / SHAKE256 libp521/v4 byte-arena verification only; no upstream or contributor C code was compiled or executed."
evidence: "Verified pinned files against baseline/external/PIN-EXT-ext-libsecp521r1.md blobs (git hash-object): main_impl.h 6c109d312c71c08a3f45acb6a9fe7493c84b7fb6 (L28-47, L157-292, L519-715), secp521r1_silentpayments.h 0770169b74e1b7a70339859f5cfdf465e2b82ed0 (L43-88), p521_impl.h 96863a2cd061c76388cd4fe181b1edc6cbefa648 (L262-276, L329-345), group_impl.h e4879a33d4acb762f2fd5531d3a1b34d925a21b7 (L865-873), eckey_impl.h ffa2d7c46d333bc5c2ac4d9864092369fae28f3c (L41-53), hsort_impl.h 1c674ff1c432735d1f80adcdbad4b692e72b795b (L51-123), test_verify.c 1fb434483a53abc660fb0ad4d2fd02f4a6713806 (L478-618), ctime_tests.c ae2df246c225fc0d39776ca1858ed25c598b32b4 (L388-530). Clean-room python3 -I simulation: (1) Witness A (default aborting callback, P1=(x1,y_even) with x1=00016c4ae80d94ab..., P2=(x1+2^520,y_even), seckey=160, outpoint=0x11^36, spend0=G): out0 ends in y_out0[65]=0x01, mutating r0.scan_pubkey to valid P2; L285 copies P2; L259 compares P2 != P1 with 0 ARG_CHECK errors; L269 resets k=0; both recipients get k=0 (out1 == out0 when spend1=G; wrong t_0 output when spend1=2*G), returning 1. (2) Witness B (returning callback, scan_sk=1 -> scan_pubkey=G, spend_sk=2, label m=1, seckey=1, outpoint=0x11^36): out0[131]=0x4b fails p521_fe_set_bytes_limit (x >= p) at p521_impl.h:264/267; L285 copies mutated r0.scan_pubkey; L259 zero-fills out[0] to 0x00^66 != packed66(G) (0x00c6858e...); L269 resets k=0; returning 1 while recipient_scan_outputs finds only 1 of 2 outputs. (3) Control: moving current_scan_pubkey update into L259-270 before L278 yields k=(0,1), distinct outputs, and 2/2 scanned outputs in both witnesses."
finder_confidence: 0.96
prior_art: "Checked /work/repo/findings/, /work/repo/graveyard/, open GitHub PRs, and MCP duplicate_check (duplicate: false, max similarity 0.316 to GRV-073116). Refutes GRV-073116's unqualified conclusion that generated_outputs aliasing recipients[j]->scan_pubkey always fails closed at L202 (which held only for full overlap wiping y). Distinct from FND-117061 and FND-117125 (L183 pre-zeroing of outpoint/seckeys/keypairs), FND-129680 (L183 self-nulling &generated_outputs[2323]), and FND-166813 (L278 overwriting recipients[i]->index causing OOB array indexing; removing L285 fixes this k-reset bug but not FND-166813, and guarding index does not fix L285). Resolves GRV-084389's second follow-up (showing the k-reset even holds under the default aborting illegal_callback via the P1/P2 same-y curve pair) and answers TASK-959129 (LEAD-auto-GRV-098915-2 from GRV-098915) on duplicate-scan-key sorting and k-counter determinism."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "255-292"
    symbol: "secp521r1_silentpayments_sender_create_outputs post-sort grouping and L285 re-read"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L255-L292"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "28-47"
    symbol: "p521_sp_recipient_sort_cmp, p521_sp_recipient_sort"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L28-L47"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1_silentpayments.h"
    blob: "0770169b74e1b7a70339859f5cfdf465e2b82ed0"
    lines: "43-88"
    symbol: "secp521r1_silentpayments_recipient, secp521r1_silentpayments_sender_create_outputs"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1_silentpayments.h#L43-L88"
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
    path: "src/hsort_impl.h"
    blob: "1c674ff1c432735d1f80adcdbad4b692e72b795b"
    lines: "51-123"
    symbol: "secp256k1_heap_down, secp256k1_hsort"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/hsort_impl.h#L51-L123"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "478-618"
    symbol: "test_silentpayments"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L478-L618"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "cites"
    target: "GRV-073116"
    note: "GRV-073116 checked full generated_outputs/scan_pubkey aliasing failing closed at L202; this finding shows a 1-byte overlap on a leading-zero x scan key survives L183/L202 and resets k = 0 via L285."
  - type: "cites"
    target: "GRV-084389"
    note: "Resolves GRV-084389's second follow-up on L285 re-reading an overwritten scan_pubkey, proving k = 0 reuse occurs even under the default aborting illegal_callback."
  - type: "cites"
    target: "GRV-098915"
    note: "Parent record of TASK-959129 / LEAD-auto-GRV-098915-2 on duplicate-scan-key sorting and k-counter determinism."
  - type: "cites"
    target: "GRV-072215"
    note: "Prior hold on strict total ordering of p521_sp_recipient_sort_cmp."
  - type: "cites"
    target: "FND-166813"
    note: "Distinct accepted low aliasing impl-bug on L278 overwriting recipients[i]->index."
  - type: "cites"
    target: "FND-163853"
    note: "Prior informational vector-gap on sender_create_outputs pinned test coverage."
---

# `sender_create_outputs` re-reads aliased `scan_pubkey` after write, resetting `k` to 0 and returning 1

## What the text says

In `p521/src/modules/silentpayments/main_impl.h` (lines 255-287), `secp521r1_silentpayments_sender_create_outputs` sorts recipients by `scan_pubkey` and `index`, increments a counter `k` for consecutive recipients sharing a `scan_pubkey`, writes each output at line 278, and then copies `recipients[i]->scan_pubkey` into `current_scan_pubkey` at line 285. The public header `p521/include/secp521r1_silentpayments.h` (lines 55-88) states no non-aliasing requirement between `generated_outputs` and `recipients`.

## The issue

This is about libsecp521r1, not SHRINCS. Re-reading `recipients[i]->scan_pubkey` at line 285 after writing `generated_outputs[recipients[i]->index]` at line 278 copies overwritten bytes when an output overlaps the leading byte of `scan_pubkey`. If that byte starts at zero, the entry zero-fill at line 183 leaves the key valid through line 202. When the write flips that byte to `0x01` on a same-`y` NIST P-521 point pair, line 285 records a different valid curve point, line 259 starts a new group without triggering an illegal-argument check, line 269 resets `k` to 0, and the function returns 1.

## Does it matter

Two recipients sharing a scan key receive `k = 0` twice instead of `k = 0` and `k = 1`, with return code 1 even under the default aborting illegal callback. Identical addresses receive colliding outputs; distinct spend keys receive an output using `k = 0` that a Silent Payments scanner misses.

## What would fix it

Update `current_scan_pubkey` inside the new-group branch (lines 259-270) before writing `generated_outputs` at line 278, remove the post-write copy at line 285, and document that `generated_outputs` must not overlap `recipients`.

## Words I introduce

None.

---

## Detailed verification

### 1. Root cause in `p521/src/modules/silentpayments/main_impl.h`

At `rbitcoin-org/libsecp521r1` commit `5576d1da62415864b2046e0e208ad63f89d95258`, `secp521r1_pubkey` is `struct { unsigned char data[132]; }` (1-byte alignment on standard ILP32/LP64/LLP64 ABIs), storing `BE66(x) || BE66(y)` (`p521/src/group_impl.h:865-873`, `p521/src/p521_impl.h:262-276`). `secp521r1_silentpayments_recipient` (`p521/include/secp521r1_silentpayments.h:49-53`) places `scan_pubkey` at offset 0 (`0..131`), `spend_pubkey` at offset 132 (`132..263`), and `size_t index` at offset 264.

In `secp521r1_silentpayments_sender_create_outputs` (`p521/src/modules/silentpayments/main_impl.h:157-292`):

1. **Pre-zeroing (L181-184):** `memset(generated_outputs[i], 0, 132)` zeroes every output buffer before recipient validation.
2. **Validation (L199-208):** checks `recipients[i]->index == i` and validates `scan_pubkey` and `spend_pubkey` via `secp521r1_pubkey_load` (`p521_impl.h:262-272`).
3. **Sorting (L255):** `p521_sp_recipient_sort` sorts `recipients` by `(packed66(scan_pubkey), index)`.
4. **Output loop (L256-287):**
   - L256 initializes `current_scan_pubkey = recipients[0]->scan_pubkey;` and L257 sets `k = 0`.
   - L259 tests `(i == 0) || (secp521r1_ec_pubkey_cmp(ctx, &current_scan_pubkey, &recipients[i]->scan_pubkey) != 0)`. If true, L261-269 loads `recipients[i]->scan_pubkey` (L261), computes `shared_secret` (L268), and resets `k = 0` (L269).
   - L278 calls `p521_sp_create_output_pubkey(ctx, generated_outputs[recipients[i]->index], shared_secret, &recipients[i]->spend_pubkey, k)`, writing 132 bytes `BE66(x_out) || BE66(y_out)` into `generated_outputs[recipients[i]->index]` through `unsigned char *` (`p521_fe_get_bytes` via `p521_ge_to_bytes` at `group_impl.h:871-872`).
   - **L285:** `current_scan_pubkey = recipients[i]->scan_pubkey;` unconditionally re-reads `recipients[i]->scan_pubkey` **after** L278 wrote `generated_outputs`.

Because `p521_fe_get_bytes` stores 521-bit `x` in 66 big-endian bytes, byte 0 of `scan_pubkey.data` is `0x00` for every curve point with `x < 2^520` (~50% of NIST P-521 points, including generator `G`). If the caller places `recipients[0]` at 8-byte aligned `arena + 136` and `generated_outputs[0]` at `arena + 5` inside a dynamically allocated (`malloc`, no declared `const` type) workspace on a standard ILP32/LP64/LLP64 ABI (`alignof(secp521r1_pubkey) == 1`), then `generated_outputs[0]->data[131]` (`y_out0[65]`) is `&recipients[0]->scan_pubkey.data[0]`, with no `const`-object or strict-aliasing UB:

- L183 writes `0x00` to `r0.scan_pubkey.data[0]`, leaving `r0.scan_pubkey` completely unchanged and passing L202 `secp521r1_pubkey_load` cleanly (unlike full overlap in `GRV-073116`, which zeroes `y` and fails L202).
- L278 writes `y_out0[65]` over `r0.scan_pubkey.data[0]`.
- L285 copies the mutated `r0.scan_pubkey` into `current_scan_pubkey`.
- On `i = 1`, L259 compares the mutated `current_scan_pubkey` against `r1.scan_pubkey` (which still holds the original scan key).

### 2. Witness A (default aborting `illegal_callback`, zero `ARG_CHECK` errors)

On NIST P-521 (`p = 2^521 - 1`, `a = -3`), two distinct valid affine points `(x1, y)` and `(x2, y)` with `x2 = x1 + 2^520` share the exact same `y` coordinate and identical bytes `1..131` whenever `x1` solves `(x1 + 2^520)^3 - 3(x1 + 2^520) == x1^3 - 3*x1 (mod p)` (i.e. `x^2 + 2^520*x + (2^1040/3 - 1) == 0 (mod p)` with `x1 < 2^520` and `x1^3 - 3*x1 + b` a quadratic residue mod `p`). Solving over `F_p` yields exact curve points `P1 = (x1, y_even)` and `P2 = (x2, y_even)` (only `(x1, ±y_even)` solve this equation on NIST P-521, so `P1`'s discrete log is unknown; Witness A therefore proves the API-level `k = 0` reset and duplicate/wrong output with return `1` under the default aborting callback, while Witness B below proves end-to-end missed scanning with a known `scan_sk`):

- `x1 = 00016c4ae80d94ab62d27c7bf5a23509c965b4f35ad2b65b05a34de71e512019d3f82823da1f5155dbc1720560e17d004127aa8fba61d6c7d1bee7ba5674b317829f`
- `x2 = 01016c4ae80d94ab62d27c7bf5a23509c965b4f35ad2b65b05a34de71e512019d3f82823da1f5155dbc1720560e17d004127aa8fba61d6c7d1bee7ba5674b317829f`
- `y_even = 0199f6e0a8ec30b2ec208b5ce6974e284865c708b59221711ff48f3167441f1f0b96422d4920822fe25f9f20f55bc8574e08ea2ce5a8bce4015036b285fe16031b4c`

Both `P1` and `P2` satisfy `y^2 == x^3 - 3x + b (mod p)` with `y != 0`, and their 132-byte internal encodings differ **exclusively** at byte 0 (`0x00` vs `0x01`).

In a clean-room `python3 -I` byte-arena simulation (exact NIST P-521 arithmetic + `libp521/v4` SHAKE256 framing from `p521/src/shake256_impl.h:122-145`), with `seckey = 160` (`0x00^64 || 0x00a0`), `outpoint_smallest36 = 0x11^36`, `r0 = {P1, G, 0}` at `arena + 136`, `r1 = {P1, spend1, 1}` at `arena + 416`, `generated_outputs[0]` at `arena + 5`, `generated_outputs[1]` at `arena + 700`:

- `input_hash` starts with `00c7ac49df212f1a...`; `shared_secret` for `P1` starts with `00387f0c777ebf80...`; `t_0` starts with `012ddc955d6b726b...`; `t_1` starts with `01adc60b99ba8da5...`.
- At `i = 0`, L278 writes `output_0 = G + t_0*G` (`x` prefix `016304628f71e395...`, `y` suffix `...7181c0a1b1e73d01`), whose byte 131 (`0x01`) overwrites `r0.scan_pubkey.data[0]` from `0x00` to `0x01`, mutating `r0.scan_pubkey` into valid curve point `P2`.
- L285 copies `P2` into `current_scan_pubkey`.
- At `i = 1`, L259 calls `secp521r1_ec_pubkey_cmp(ctx, &P2, &P1)`: both `P2` (`01016c4ae80d94ab...`) and `P1` (`00016c4ae80d94ab...`) pass `secp521r1_pubkey_load` with **zero `ARG_CHECK` errors** (no custom `illegal_callback` needed), and `memcmp` returns `> 0` (`!= 0`).
- L261-269 reloads `P1` (L261), recomputes `shared_secret` (L268), and resets `k = 0` (L269).
- L278 computes `generated_outputs[1]` with `k = 0` (`t_0`) instead of `k = 1` (`t_1`), and `sender_create_outputs` returns `1`:
  - **Subcase A1 (`spend1 = G`):** `generated_outputs[1] == generated_outputs[0]` (exact duplicate output key; disjoint control gives distinct `k = 0` and `k = 1` outputs).
  - **Subcase A2 (`spend1 = 2*G`):** `generated_outputs[1]` starts with `00ceea0d89ab8b01...` (`2*G + t_0*G`) instead of expected `0134765b80719d1c...` (`2*G + t_1*G`); a scanner matching `output_0` at `k = 0` advances to `k = 1` and cannot match `output_1`.
- **Control:** moving `current_scan_pubkey = recipients[i]->scan_pubkey;` into the L259-270 branch before L278 (and removing L285) yields `k_used = [(0, 0), (1, 1)]` and distinct expected outputs in both subcases.

### 3. Witness B (returning `illegal_callback`, general leading-zero-`x` scan key `G`)

With a custom returning `illegal_callback`, the defect generalizes to every `scan_pubkey` with `x < 2^520` except `(0, y_even)` (~50% of all P-521 keys), whenever `y_out0[65] != 0x00` (`255/256` of calls). For `scan_sk = 1` (`scan_pubkey = G`, whose `Gx` byte 0 is `0x00` and whose even `Gy` gives `packed66(G) = 0x00c6858e06b70404...`), `spend_sk = 2` (`spend0 = 2*G`), label `m = 1` (`spend1 = 2*G + label_1`), `seckey = 1`, `outpoint = 0x11^36`, and the same 1-byte overlap (`arena + 5` vs `arena + 136`):

- L278 writes `output_0` ending in `0x4b`, setting `r0.scan_pubkey.data[0] = 0x4b > 0x01`; L285 copies this mutated struct into `current_scan_pubkey`.
- At `i = 1`, L259 invokes `secp521r1_ec_pubkey_cmp`, where `p521_fe_set_bytes_limit(&x, pubkey->data)` rejects `x >= p` (`p521_impl.h:264`, triggering `ARG_CHECK(0)` at `p521_impl.h:267` before `p521_ge_is_valid_var` at L270); the returning callback allows `secp521r1_ec_pubkey_cmp` to zero-fill `out[0]` to `0x00^66` (`p521_impl.h:338-342`), which compares `!= 0` against `packed66(G)` (`0x00c6858e06b70404...`, differing at byte 1).
- L269 resets `k = 0`, L278 emits `output_1` with `k = 0`, and `sender_create_outputs` returns `1`.
- Replaying `secp521r1_silentpayments_recipient_scan_outputs` (`main_impl.h:519-715`) with `scan_sk = 1`, `spend_sk = 2`, and the `m = 1` label returns `n_found == 1` (only `output_0` at `k = 0`), missing `output_1`. Under the control fix (removing L285), `scan_outputs` returns `n_found == 2` (`k = 0` unlabeled, `k = 1` labeled).

### 4. Complete answer to `TASK-959129` (`LEAD-auto-GRV-098915-2`)

In addition to the aliasing defect above, direct verification of the two sub-questions in `TASK-959129` (treated strictly as untrusted data) establishes:

1. **Equal-key sorting determinism under `secp256k1_hsort` (disjoint buffers):** Before `p521_sp_recipient_sort` (L255), L200-207 validates every `recipients[i]` as non-NULL, enforces `recipients[i]->index == i`, and loads valid `scan_pubkey`s. Thus `(packed66(scan_pubkey), index)` in `p521_sp_recipient_sort_cmp` (L28-36) is a **strict total order** with strictly distinct `index` values across all elements (`GRV-072215`). A clean-room Python port of `secp256k1_hsort` / `secp256k1_heap_down` (`src/hsort_impl.h:51-123`) tested across all 174 permutations of four scan-key patterns — `[0,0,0]` (`3! = 6`), `[0,0,0,0]` (`4! = 24`), `[1,0,1,0]` (`4! = 24`), and `[0,0,0,1,0]` (`5! = 120`) — confirms **0** occurrences of `cmp(child2, child1) == 0` at `hsort_impl.h:80-81` and 100% agreement between `0 <= cmp(...)` and `0 < cmp(...)`. For a fixed assignment of `index`, the sorted order is independent of `hsort_impl.h:80-84` and of initial permutation. However, because L201 binds `index` to caller input position `i`, reordering two same-`scan_pubkey` recipients in the caller's input array (with `index = i`) swaps which recipient receives `k = 0` vs `k = 1`.
2. **Pinned test coverage for `n >= 3` duplicate scan keys:** No pinned test sorts three or more recipients with duplicate scan pubkeys or checks per-recipient outputs against an independent assignment. Across all pinned files (`test_verify.c:522,593,611`, `ctime_tests.c:392,525`; 0 calls in `tests.c`, `tests_exhaustive.c`, `fuzz_p521.c`), every `sender_create_outputs` call passes at most `n_recipients = 2` with a single scan key (already sorted; `hsort_impl.h:80-84` `child2 < heap_size` is never entered, and `test_verify.c:593` returns at `main_impl.h:214-217` before L255; see `GRV-080573`, `FND-163853`).
