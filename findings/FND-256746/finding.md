---
id: "FND-256746"
type: "finding"
title: "libsecp521r1 tests omit bit 527 and bits 522 to 526 in p521_fe_set_bytes_limit"
summary: "Both libsecp521r1 field backends reject top bits 521 to 527 in p521_fe_set_bytes_limit, matching the node parser, but every rejecting high-bit test sets bit 521 (0x02 or 0xff); no test isolates bit 527 (0x80) or bits 522 to 526, so a 0x02 or 0x7e mask passes."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - model: "gemini-4-neon-high"
      tool: "antigravity"
      role: "adversarial-skeptic"
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-958544"
lease: "LSE-296368"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml (severity-4): a concrete, actionable test-coverage defect in a pinned upstream baseline implementation (rbitcoin-org/libsecp521r1) that leaves specified rejection of high bits 522 to 527 (including bit 527 alone, 0x80 || 0x00^65) untested across both field backends. Production p521_fe_impl_set_bytes_limit currently rejects all values >= p = 2^521 - 1 correctly, so there is no runtime flaw today, but a mutant checking only bit 521 (& 0x02) or mistakenly copying the packed66 mask (& 0x7e, ignoring bit 527) passes every shipped unit, constant-time, verification, exhaustive, and standalone fuzz test."
claim: "At PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258, both 9x58 (p521/src/field_9x58_impl.h:262-272) and 21x25 (p521/src/field_21x25_impl.h:191-198) implementations of p521_fe_impl_set_bytes_limit correctly accept exactly [0, p - 1] (matching PIN-R4-net-node src/crypto/p521.cpp:318-332 FeFromBytes), yet across the entire libsecp521r1 test and vector suite (p521/src/tests.c, p521/src/ctime_tests.c, p521/src/test_verify.c, p521/src/test_link.c, p521/src/tests_exhaustive.c, p521/fuzz/fuzz_p521.c, and p521/src/testdata/{secp521r1,roasbeef_vectors,wycheproof_ecdh,wycheproof_ecdsa}.h) zero tests or stored vectors feed p521_fe_set_bytes_limit an input with only bit 527 set (2^527 = 0x80 || 0x00^65) or any of bits 522 to 527 (byte 0 masks 0x04, 0x08, 0x10, 0x20, 0x40, 0x80) without bit 521 (0x02). Every rejecting high-bit input in run_field_tests (tests.c:114-121: 2^528 - 1 = 0xff^66 and 2^521 = 0x02 || 0x00^65) and run_field_scalar_group_ctime_tests (ctime_tests.c:83-85: 0xff^66) sets bit 521, packed66 tests strip bits 1..7 in p521_eckey_pubkey_parse_packed before calling p521_fe_set_bytes_limit, all 662 Wycheproof ECDH and 108 Wycheproof ECDSA public keys have coordinate byte 0 <= 0x01, and fuzz_p521.c case 0 never asserts canonical re-serialization for 67-byte or 133-byte SEC1 inputs. Consequently, mutating p521_fe_impl_set_bytes_limit in either or both backends to check only bit 521 (& 0x02) or only bits 521 to 526 (& 0x7e, dropping bit 527) passes the entire test suite while silently aliasing 2^527 + x (and for & 0x02, all 63 nonzero high-bit combinations k*2^522 + x) to x."
targets:
  - "COD-ext-libsecp521r1-field-safegcd"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "GRV-090804"
    note: "Parent record that raised follow-up LEAD-auto-GRV-090804-2 asking for the derivation, stored vector/test inventory for p - 1, p, 2^521, and bit 527, and comparison with the node's src/crypto/p521.cpp."
  - type: "cites"
    target: "GRV-146020"
    note: "Prior null result establishing runtime equivalence between libsecp521r1 p521_fe_impl_set_bytes_limit and Bitcoin Core FeFromBytes across all 2^528 inputs; this finding identifies the untested bit-522..527 coverage gap in libsecp521r1's own test suite."
  - type: "cites"
    target: "GRV-101539"
    note: "Prior null result confirming constant-time rejection of >= p in both libsecp521r1 field backends."
  - type: "cites"
    target: "FND-075274"
    note: "Accepted vector-gap finding showing the analogous gap in Bitcoin Core's pubkey_validity (src/test/p521_tests.cpp), which tests only 0x02 of the seven unused top bits; this finding establishes the parallel gap in libsecp521r1's p521_fe_set_bytes_limit tests."
  - type: "cites"
    target: "FND-119020"
    note: "Prior finding confirming tests.c:120-121 isolates w[8] bit 9 (2^521); this finding shows the remaining six high bits (bits 522 to 527, including 0x80 || 0x00^65) are never isolated."
  - type: "cites"
    target: "FND-119912"
    note: "Distinct accepted vector-gap finding on fuzz_p521.c and secp521r1_ec_pubkey_parse 67B/133B SEC1 spare bits, which assumed tests.c:102-124 directly covered high-bit rejection in p521_fe_set_bytes_limit; this finding shows tests.c itself leaves bits 522 to 527 unguarded."
  - type: "cites"
    target: "FND-132734"
    note: "Distinct accepted vector-gap finding for missing x = p rejection in packed66 parser tests."
assumptions:
  - "Static read-only inspection of rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 (PIN-EXT-ext-libsecp521r1) and shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node), plus isolated clean-room python3 -I modeling of both backends, Bitcoin Core FeFromBytes/LiftX, and both high-bit mutants. No upstream code was compiled or executed."
  - "Companion test files p521/src/test_link.c, p521/src/testdata/wycheproof_ecdh.h, and p521/src/testdata/wycheproof_ecdsa.h were also inspected read-only at pinned commit 5576d1da62415864b2046e0e208ad63f89d95258 to confirm completeness of the test-coverage census, and are omitted from pins: because they are outside the PIN-EXT-ext-libsecp521r1 path manifest."
  - "Production p521_fe_impl_set_bytes_limit currently enforces v < p = 2^521 - 1 accurately on both backends; this finding is strictly a test-coverage and mutation-detection gap."
evidence: "Exhaustive read-only inspection of all callers and test inputs to p521_fe_set_bytes_limit across p521/src/tests.c, p521/src/ctime_tests.c, p521/src/test_verify.c, p521/src/test_link.c, p521/src/tests_exhaustive.c, p521/fuzz/fuzz_p521.c, and p521/src/testdata/{secp521r1,roasbeef_vectors,wycheproof_ecdh,wycheproof_ecdsa}.h, paired with isolated python3 -I verification of the exact 9x58 and 21x25 overflow expressions, Bitcoin Core FeFromBytes/LiftX, and the two surviving mutants (& 0x02 and & 0x7e)."
finder_confidence: 0.97
prior_art: "Directly answers TASK-958544 / LEAD-auto-GRV-090804-2 (from GRV-090804). Extends GRV-146020 and GRV-101539 (which confirmed runtime [0, p-1] equivalence) by auditing the pinned test and vector inventory for p - 1, p, 2^521, and bit 527. Differs from FND-075274 (which covered Bitcoin Core src/test/p521_tests.cpp), FND-119020 (which verified that tests.c:120-121 isolates bit 521 / w[8] bit 9), FND-119912 (which audited fuzz_p521.c and SEC1 67B/133B pubkey parsing while treating tests.c:102-124 as already covering p521_fe_set_bytes_limit), and FND-132734 (packed66 x = p). Checked /work/repo/findings/ and MCP duplicate_check (duplicate: false, max similarity 0.333)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests.c"
    blob: "d6e5dcc2728174aebed50d5a26c335980b8f4d4a"
    lines: "101-125"
    symbol: "run_field_tests"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests.c#L101-L125"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "262-272"
    symbol: "p521_fe_impl_set_bytes_limit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L262-L272"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "191-198"
    symbol: "p521_fe_impl_set_bytes_limit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L191-L198"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "73-90"
    symbol: "run_field_scalar_group_ctime_tests"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L73-L90"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "118-142"
    symbol: "test_wycheproof_ecdh"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L118-L142"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/eckey_impl.h"
    blob: "ffa2d7c46d333bc5c2ac4d9864092369fae28f3c"
    lines: "23-80"
    symbol: "p521_eckey_pubkey_parse_packed, p521_eckey_pubkey_parse"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/eckey_impl.h#L23-L80"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/fuzz/fuzz_p521.c"
    blob: "6c75db8d26b8f794849b686633cebd1f22950f40"
    lines: "71-93"
    symbol: "LLVMFuzzerTestOneInput"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/fuzz/fuzz_p521.c#L71-L93"
  - pin: "PIN-R4-net-node"
    path: "src/crypto/p521.cpp"
    blob: "bb13073c6608fbb56b3ed24eea569e7374ad8bae"
    lines: "318-332"
    symbol: "FeFromBytes"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/crypto/p521.cpp#L318-L332"
---

## What the text says

In rbitcoin-org/libsecp521r1, p521_fe_impl_set_bytes_limit (p521/src/field_9x58_impl.h, lines 262-272, and p521/src/field_21x25_impl.h, lines 191-198) rejects any 66-byte field encoding where any of the top seven bits of byte 0 is nonzero or where the low 521 bits equal p. Boundary rejection is checked in run_field_tests (p521/src/tests.c, lines 101-125) and run_field_scalar_group_ctime_tests (p521/src/ctime_tests.c, lines 73-90).

## The issue

This finding is about the libsecp521r1 P-521 field test suite, not SHRINCS itself. Both field backends accept 0 to p minus 1 today, matching src/crypto/p521.cpp (lines 318-332). However, across all unit, constant-time, verification, exhaustive, and fuzz tests in libsecp521r1, no test passes p521_fe_set_bytes_limit an encoding with only bit 527 set (0x80) or bits 522 to 526 set without bit 521; every rejecting high-bit test sets bit 521.

## Does it matter

Yes for canonical field-parsing regression coverage. If either backend's overflow check were narrowed to bit 521 alone, or copied the packed66 0x7e mask that ignores bit 527, every shipped test in libsecp521r1 would still pass while non-canonical bit-527 encodings silently aliased to canonical field elements.

## What would fix it

In run_field_tests (p521/src/tests.c, lines 101-125), loop over each single bit 1 to 7 of byte 0 (0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80) on both all-zero and p minus 1 tails, asserting p521_fe_set_bytes_limit returns 0 on both backends. No production parser code needs to change.

## Words I introduce

- packed66: the 66-byte P-521 public-key encoding where bit 7 of byte 0 carries y parity and bits 6 to 1 must be zero.

## Detailed Technical Analysis

This analysis answers `TASK-958544` (`LEAD-auto-GRV-090804-2`, raised in `GRV-090804`) in full: (1) exact derivation of the overflow expressions in both `libsecp521r1` field backends, (2) complete census of stored vectors and tests for `p - 1`, `p`, `2^521`, and `2^527` (`0x80 || 0x00^65`), (3) comparison with `PIN-R4-net-node` `src/crypto/p521.cpp` when parsing an x-coordinate, and (4) the concrete mutation-blindness gap uncovered in `libsecp521r1`'s test suite.

### 1. Derivation that both `p521_fe_impl_set_bytes_limit` backends accept exactly `[0, p - 1]`

Let `a[0..65]` be an arbitrary 66-byte big-endian unsigned integer `V = sum_{j=0}^{65} a[65 - j] * 2^(8j) in [0, 2^528 - 1]`, with prime `p = 2^521 - 1`. Write `V = H * 2^521 + L`, where `H = a[0] >> 1 in [0, 127]` holds bits `521..527` and `L = V mod 2^521 in [0, 2^521 - 1]` holds bits `0..520` (with bit 520 equal to `a[0] & 1`). Then `V < p` holds if and only if `H == 0` and `L != 2^521 - 1`.

1. **9x58 backend (`p521/src/field_9x58_impl.h:220-230, 244-250, 262-272`; `p521/src/field_9x58.h:13-14`):**
   - `p521_bytes_to_words` maps bytes `a[2..65]` big-endian into `w[0..7]` (64 bits each, covering bits `0..511` of `V`) and `w[8] = ((uint64_t)a[0] << 8) | a[1]` (covering bits `512..527`). Thus `w[8] >> 9 == a[0] >> 1 == H`, and `w[8] & 0x1ff` holds bits `512..520` (9 bits).
   - `p521_fe_unpack_words` partitions bits `0..520` into eight 58-bit limbs `r->n[0..7]` masked by `P521_FE_M = 0x03ffffffffffffffULL = 2^58 - 1` (covering `8 * 58 = 464` bits) and one 57-bit top limb `r->n[8] = (w[7] >> 16) | ((w[8] & 0x1ffULL) << 48)` (covering `48 + 9 = 57` bits, with `0 <= r->n[8] <= 2^57 - 1 = P521_FE_TOPM`).
   - Because `r->n[0..7]` are masked to 58 bits, `all = r->n[0] & ... & r->n[7]` equals `P521_FE_M` iff every bit in positions `0..463` is `1`. Similarly `r->n[8] == P521_FE_TOPM` iff every bit in positions `464..520` is `1`.
   - Therefore, at line 269, `overflow = (int)((w[8] >> 9) != 0) | ((int)(all == P521_FE_M) & (int)(r->n[8] == P521_FE_TOPM))` is `1` iff `H != 0` or `L == 2^521 - 1`, i.e., iff `V >= p`. Returning `!overflow` accepts `V in [0, p - 1]` and rejects `V in [p, 2^528 - 1]`.

2. **21x25 backend (`p521/src/field_21x25_impl.h:166-183, 191-198`; `p521/src/field_21x25.h:13-14`):**
   - `p521_fe32_unpack_bytes` consumes `a[65]` down to `a[0]` into a bit accumulator, extracting twenty 25-bit limbs `r->n[0..19]` masked by `P521_FE_M = 0x01ffffffUL = 2^25 - 1` (covering `20 * 25 = 500` bits, positions `0..499`) and then draining the remaining bytes (`bits` reaching `28`) and masking `r->n[20] = (uint32_t)(acc & P521_FE_TOPM)` where `P521_FE_TOPM = 0x001fffffUL = 2^21 - 1` (covering bits `500..520`, dropping bits `521..527`).
   - `all` starts at `P521_FE_M` and is ANDed with `r->n[0..19]`, so `all == P521_FE_M` iff bits `0..499` are all `1`; `r->n[20] == P521_FE_TOPM` iff bits `500..520` are all `1`.
   - At line 196, `overflow = (int)((a[0] >> 1) != 0) | ((int)(all == P521_FE_M) & (int)(r->n[20] == P521_FE_TOPM))` is `1` iff `H != 0` or `L == 2^521 - 1`, i.e., iff `V >= p`. Returning `!overflow` accepts exactly `[0, p - 1]`, matching the 9x58 backend identically on all `2^528` inputs.

### 2. Comparison with Bitcoin Core `src/crypto/p521.cpp` (`PIN-R4-net-node`)

In `shrincsnet/bitcoin-dev` (`d8b78453361927175ce9c3c4465bd9294659f26a`), `p521::FeFromBytes` (`src/crypto/p521.cpp:318-332`) checks:
- `if (be[0] > 1) return std::nullopt;` (line 322): equivalent to `(be[0] >> 1) != 0`, rejecting every encoding with `H != 0` (`V >= 2^521`).
- Loops `i = 0..520` (`BITS = 521`), unpacking bit `i` via `GetBit(be, i)` into nine 58-bit limbs and accumulating `all_ones &= bit`, then `if (all_ones) return std::nullopt;` (line 330): rejects `L == 2^521 - 1 = p`.

When parsing an x-coordinate via `LiftX(x_bytes)` (`src/crypto/p521.cpp:420-431`), `IsValidPubKey` (lines 454-457), or `VerifySchnorr` (lines 459-494, which calls `LiftX(pubkey)` at line 462 and `FeFromBytes(r_bytes)` at line 467):

| Encoding (66 bytes big-endian) | `libsecp521r1` 9x58 `set_bytes_limit` | `libsecp521r1` 21x25 `set_bytes_limit` | Node `FeFromBytes` (`p521.cpp:318-332`) | Node `LiftX` / `IsValidPubKey` (`p521.cpp:420,454`) |
| --- | --- | --- | --- | --- |
| `p - 1` (`0x01 \|\| 0xff*64 \|\| 0xfe`) | Accept (`1`) | Accept (`1`) | Accept (`Fe`) | Accept: `x = -1 mod p` gives `rhs = b + 2`, which is a quadratic residue mod `p` (`root^2 == b + 2 mod p`), returning `(-1, even y)` |
| `p` (`0x01 \|\| 0xff*65`) | Reject (`0`) | Reject (`0`) | Reject (`nullopt` at L330 `all_ones`) | Reject (`nullopt` / `false`) |
| `2^521` (`0x02 \|\| 0x00*65`) | Reject (`0`) | Reject (`0`) | Reject (`nullopt` at L322 `be[0] > 1`) | Reject (`nullopt` / `false`) |
| `2^527` (`0x80 \|\| 0x00*65`, bit 527 only) | Reject (`0`) | Reject (`0`) | Reject (`nullopt` at L322 `be[0] > 1`) | Reject (`nullopt` / `false`) |

**Wire-format distinction at the public-key layer (not raw field parsing):** Both libraries agree identically on raw 66-byte field decoding (`set_bytes_limit` vs `FeFromBytes`) and SEC1 compressed/uncompressed coordinates (`p521_eckey_pubkey_parse` lines 60, 66, 69). However, for 66-byte public keys, `libsecp521r1` uses `packed66` (`p521/src/eckey_impl.h:23-39`), which assigns bit 527 (`pub66[0] & 0x80`) as the y-parity flag (`y_odd = (pub66[0] >> 7) & 1`), clears it (`xbuf[0] = pub66[0] & 0x01U`) before calling `p521_fe_set_bytes_limit`, and therefore decodes `0x80 || 0x00*65` as the valid odd-y point `(0, -sqrt(b))`. By contrast, Bitcoin Core's x-only P-521 Schnorr public keys always use even `y` and pass `pubkey` directly into `LiftX` -> `FeFromBytes`, rejecting `0x80 || 0x00*65`.

### 3. Complete inventory of stored vectors and tests for the four encodings

Auditing every test source and stored vector table in both pinned repositories:

| Encoding | `libsecp521r1` (both 9x58 and 21x25 backends) | `bitcoin-dev` (`PIN-R4-net-node`) |
| --- | --- | --- |
| `p - 1` (`0x01 \|\| 0xff*64 \|\| 0xfe`) | **Tested:** `p521/src/tests.c:109-110` (`run_field_tests`); `p521/src/testdata/secp521r1.h` (`p521_fe_vecs[1].b`, `p521_fe_vecs[2].a`, `p521_fe_vecs[2].b` loaded at `tests.c:53-54`); `p521/src/testdata/wycheproof_ecdh.h` (11 coordinate entries across 10 vectors `tc_id` 48, 90, 501, 636, 640, 642, 643, 644, 645, 648 loaded via `secp521r1_ec_pubkey_parse` at `test_verify.c:127`). | **Not tested** in `src/test/p521_tests.cpp` or `src/test/data/p521_schnorr_vectors.json` (previously reported in `FND-058418`). |
| `p` (`0x01 \|\| 0xff*65`) | **Tested:** `p521/src/tests.c:102-104` (`run_field_tests`) and `tests.c:516-520` (`p521_ge_from_bytes`/`_ext`); `p521/src/testdata/wycheproof_ecdh.h` (8 coordinate entries across 7 invalid uncompressed vectors `tc_id` 637, 641, 645, 646, 647, 648, 649 via `test_verify.c:127`). | **Tested:** `src/test/p521_tests.cpp:55-57` (`pubkey_validity`); `src/test/data/p521_schnorr_vectors.json` row 50 (`r = p`) and row 58 (`pubkey = p`). |
| `2^521` (`0x02 \|\| 0x00*65`) | **Tested:** `p521/src/tests.c:120-121` (`run_field_tests`). (Also `2^528 - 1 = 0xff*66` at `tests.c:114-115` and `ctime_tests.c:83-85`.) | **Tested:** `src/test/p521_tests.cpp:58-59` (`pubkey_validity`: `pubkey = 0x02 \|\| 0x00*65`); `p521_schnorr_vectors.json` row 59 (`pubkey + 2^521`, byte 0 `0x02`) and row 51 (`r = 2^528 - 1`, byte 0 `0xff`). |
| **`2^527` (`0x80 \|\| 0x00*65`, only bit 527 set)** | **NEVER TESTED** anywhere in `p521_fe_set_bytes_limit` (neither directly nor via SEC1/group/module callers). Nor is any encoding with bits `522..527` set and bit `521` clear (`byte 0` in `{0x04, 0x08, 0x10, 0x20, 0x40, 0x80}`). | **NEVER TESTED** in `p521_tests.cpp` or `p521_schnorr_vectors.json` (previously reported for the node in `FND-075274`). |

Why no other test in `libsecp521r1` reaches `p521_fe_set_bytes_limit` with bits `522..527` isolated:
- `p521/src/tests.c:20-26` (`random_fe`) masks `bin[0] &= 0x01;` before calling `p521_fe_set_bytes_limit`; all `p521_fe_vecs` (16 entries), `hi_divsteps_p` (L233), `p521_ge_vecs`, `p521_x0_*`, and `p521_deg_*` have `byte[0] <= 0x01`.
- `p521/src/ctime_tests.c:39, 69-70, 83-85` masks valid buffers with `buf[0] &= 0x01` (L39, L69) and `buf2[0] &= 0x01` (L70) and tests only `over_buf = 0xff^66` (L83-85, which has bit 521 set).
- `p521/src/test_verify.c`: scanning all 662 vectors in `wycheproof_ecdh.h` and all 108 public keys in `wycheproof_ecdsa.h` yields **0** coordinates with `byte[0] > 0x01`. The single-bit loop at `test_verify.c:857-862` (and `test_link.c:120-125`) tests 66-byte `packed66` inputs (`bad66[0] |= 1U << i` for `i = 1..6`), which are rejected at `eckey_impl.h:29` (`(pub66[0] & 0x7eU) != 0`) before `p521_fe_set_bytes_limit` is ever called; and `eckey_impl.h:33` masks `xbuf[0] = pub66[0] & 0x01U` before calling `p521_fe_set_bytes_limit`. `test_verify.c:798-799` (`bad_keys[3..4]`) passes `2^521` and `2^528 - 1` to scalar APIs, not `p521_fe_set_bytes_limit`.
- `p521/src/tests_exhaustive.c` never passes any `byte[0] > 0x01` encoding to `p521_fe_set_bytes_limit` (L303 calls `p521_eckey_pubkey_parse_packed` on `z66 = 0x00^66`).
- `p521/fuzz/fuzz_p521.c:71-93` (`case 0`): only asserts canonical round-trip `memcmp(buf, ser66, 66) == 0` when `len == 66` (L87-90, after `parse_packed` strips bits 1..7), never comparing `ser67`/`ser133` against `buf` for SEC1 inputs (and as established in `FND-119912`, the 4,000-iteration standalone runner reaches SEC1 67B/133B parsing zero times).

### 4. Concrete mutation-blindness verification (isolated `python3 -I` model)

Modeling `p521_fe_impl_set_bytes_limit` for both `field_9x58_impl.h:262-272` and `field_21x25_impl.h:191-198` under two concrete single-expression mutations:
- **Mutant A (bit-521-only guard):** replacing `(w[8] >> 9) != 0` with `((w[8] >> 9) & 1ULL) != 0` (9x58) and `(a[0] >> 1) != 0` with `(a[0] & 0x02U) != 0` (21x25).
- **Mutant B (packed66 6-bit mask copied into field parser, ignoring bit 527):** replacing `(w[8] >> 9) != 0` with `((w[8] >> 9) & 0x3fULL) != 0` (9x58) and `(a[0] >> 1) != 0` with `(a[0] & 0x7eU) != 0` (21x25).

Model results across all shipped test inputs and isolated high-bit encodings:

| Input | Original 9x58 / 21x25 | Mutant A (`& 0x02`) | Mutant B (`& 0x7e`, drops bit 527) | Unpacked limb value (`V mod 2^521`) |
| --- | --- | --- | --- | --- |
| `0`, `p - 1` (shipped) | `1` / `1` | `1` / `1` (matches suite) | `1` / `1` (matches suite) | `0`, `p - 1` |
| `p` (shipped) | `0` / `0` | `0` / `0` (matches suite) | `0` / `0` (matches suite) | `p` (rejected by all-ones) |
| `2^521` (shipped) | `0` / `0` | `0` / `0` (matches suite) | `0` / `0` (matches suite) | `0` |
| `2^528 - 1` (shipped) | `0` / `0` | `0` / `0` (matches suite) | `0` / `0` (matches suite) | `p` |
| `2^522`, `2^523`, `2^524`, `2^525`, `2^526` (untested) | `0` / `0` | **`1` / `1` (false accept!)** | `0` / `0` | `0` |
| **`2^527` (`0x80 \|\| 0x00^65`, untested)** | `0` / `0` | **`1` / `1` (false accept!)** | **`1` / `1` (false accept!)** | **`0`** |
| **`2^527 + p - 1` (`0x81 \|\| 0xff*64 \|\| 0xfe`, untested)** | `0` / `0` | **`1` / `1` (false accept!)** | **`1` / `1` (false accept!)** | **`p - 1`** |

Both mutants pass 100% of shipped `libsecp521r1` tests on both backends while accepting non-canonical 66-byte field encodings (`2^527 + x` for any `x < p`, silently aliasing them to `x` in `p521_fe_set_bytes_limit` and all non-packed66 callers such as SEC1 67B/133B `p521_eckey_pubkey_parse`, `p521_ge_from_bytes`/`_ext`, `secp521r1_pubkey_load` at `p521/src/p521_impl.h:264-265`, and Silent Payments internal loaders).

### 5. Recommended fix

In `p521/src/tests.c` (`run_field_tests`, lines 101-125), add an explicit loop over `bit = 1..7` testing both `a[0] = (unsigned char)(1U << bit)` with zero tail (covering `2^521` through `2^527` individually) and `a[0] = (unsigned char)((1U << bit) | 1U)` with `p - 1` tail (`0xff*64 || 0xfe`), asserting `CHECK(p521_fe_set_bytes_limit(&a, buf) == 0)` on every case. This guarantees every single high bit `521..527` is individually guarded on both the 9x58 and 21x25 backends.

## Method

Static read-only analysis of `rbitcoin-org/libsecp521r1` (`5576d1da62415864b2046e0e208ad63f89d95258`) and `shrincsnet/bitcoin-dev` (`d8b78453361927175ce9c3c4465bd9294659f26a`), paired with an isolated `python3 -I` model of both field backends, `FeFromBytes`/`LiftX`, and Mutants A and B; no upstream code was compiled or executed. One fresh-context `antigravity` / `gemini-4-neon-high` adversarial-skeptic subagent was given the draft, pinned source trees, `/work/repo/findings/`, and `policy/severity.yaml`; it independently verified all blob SHAs, vector counts, mutation blindness, non-duplication, and scope, and returned `NARROW` flagging four polish items (expanding `## What would fix it` above 40 words, correcting `ctime_tests.c` line `70` to `69-70`, replacing out-of-scope MuSig loaders with `secp521r1_pubkey_load`, and documenting read-only inspection of `test_link.c` and `wycheproof_*.h` outside the pin manifest). All four items were verified directly against the pinned source and applied before committing.
