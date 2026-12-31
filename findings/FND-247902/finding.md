---
id: "FND-247902"
type: "finding"
title: "No shipped test exercises p521_shake256_finalize at the 135-byte single-byte padding boundary"
summary: "In rbitcoin-org/libsecp521r1, p521_shake256_finalize correctly XORs 0x1f and 0x80 into byte 135 (0x9f) at st->pos == 135, but no shipped test or known-answer vector reaches absorbed length congruent to 135 modulo 136, leaving single-byte pad10*1 regressions undetected."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high"
      role: "adversarial skeptic"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-959873"
lease: "LSE-287123"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Matches the informational row of policy/severity.yaml (severity-4): a concrete, actionable test-coverage defect in a pinned baseline implementation that leaves a specified FIPS 202 requirement untested. The pinned p521_shake256_finalize implementation itself handles st->pos == 135 correctly; the defect is that no shipped test or known-answer vector exercises st->pos == 135 against an oracle."
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, p521_shake256_finalize (p521/src/shake256_impl.h:95-103) correctly combines 0x1f and 0x80 into byte 135 (0x9f) when st->pos == 135 (P521_SHAKE256_RATE - 1), but across all shipped deterministic tests (p521_selftest_passes in p521/src/p521_impl.h:89-118, p521/src/test_verify.c, p521/src/ctime_tests.c, p521/src/tests.c, p521/src/tests_exhaustive.c, p521/src/tests_exhaustive_order_impl.h, and p521/src/test_link.c), zero p521_shake256_finalize invocations reach st->pos == 135 (total absorbed bytes congruent to 135 mod 136), and p521/fuzz/fuzz_p521.c compares no SHAKE256 digest against an oracle."
targets:
  - "COD-ext-libsecp521r1-shake256-hash-sizing"
assumptions:
  - "Static read-only inspection of rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 and clean-room Python 3 (python3 -I) modeling against stdlib hashlib.shake_256; no repository C code was built or executed."
  - "Absorbed byte counts sum every p521_shake256_write call reached before p521_shake256_finalize under P521_SHAKE256_RATE = 136 (p521/src/shake256_impl.h:14) and libp521/v4 framing overhead 50 + len(tag) bytes plus 8 + len(x) per input frame (p521/src/shake256_impl.h:122-141)."
evidence: "Static census of all 46 distinct SHAKE256 finalize call shapes across p521_selftest_passes, test_verify.c, ctime_tests.c, tests.c, tests_exhaustive.c, tests_exhaustive_order_impl.h, and test_link.c shows all 39 distinct absorbed lengths mod 136 lie in {0, 3, 8, 15, 21, 22, 25, 28, 36, 40, 41, 53, 58, 59, 61, 62, 64, 71, 72, 75, 78, 81, 83, 87, 90, 91, 94, 101, 103, 105, 114, 115, 119, 120, 122, 128, 129, 131, 132} — never 135. Clean-room Python model of p521_shake256_{write,finalize,squeeze} confirms exact agreement with hashlib.shake_256 for lengths 0..519 (with xor into s[16] bits 56..63 equal to 0x9f and s[17] unchanged at lengths 135, 271, 407), and shows two single-line finalize mutants (flushing when writing 0x1f hits pos == 136, or omitting 0x80 when pos == 135) match FIPS 202 at all 517 lengths not congruent to 135 mod 136 and diverge exclusively at {135, 271, 407}."
finder_confidence: 0.98
prior_art: "Answers terminal follow-up TASK-959873 (LEAD-auto-GRV-115828-1 from GRV-115828). Prior records GRV-072430, GRV-073129, GRV-075776, and GRV-077849 confirmed p521_shake256_finalize handles st->pos == 135 accurately via inspection and external Python, without checking whether the repository's own test suite exercises st->pos == 135. Distinct from FND-164644 and FND-183703 (untested p521_schnorr_challenge messages at 49/50 bytes, i.e. pos == 0 / pos == 1 across block 2 — whose recommended 49/50-byte vectors still miss st->pos == 135 at msg = 48 and do not catch either finalize mutant), FND-154255 (untested multi-block squeeze outlen >= 137), and FND-112165 (untested zero-length frames). MCP duplicate_check returned duplicate: false (nearest 0.444 is closed TASK-091945)."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/shake256_impl.h"
    blob: "c83552060c21676b6322ce9bc6d93e13d68b273c"
    lines: "14-141"
    symbol: "P521_SHAKE256_RATE, p521_shake256_write, p521_shake256_finalize, p521_shake256_v4_init"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/shake256_impl.h#L14-L141"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "89-118"
    symbol: "p521_selftest_passes"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L89-L118"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "163-462"
    symbol: "test_roasbeef_vectors"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L163-L462"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "887-1055"
    symbol: "tagged_shake256 and MuSig2 negative-path tests"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L887-L1055"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "222-355"
    symbol: "Constant-time Schnorr, adaptor, HD, and MuSig2 checks"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L222-L355"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/tests_exhaustive_order_impl.h"
    blob: "f66c556771aa63c1215aeb5dbdfcb329b3af4a5f"
    lines: "191-365"
    symbol: "ex_test_ecdsa_schnorr and exhaustive adaptor/MuSig loops"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L191-L365"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/fuzz/fuzz_p521.c"
    blob: "6c75db8d26b8f794849b686633cebd1f22950f40"
    lines: "123-203"
    symbol: "LLVMFuzzerTestOneInput cases 2 and 5"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/fuzz/fuzz_p521.c#L123-L203"
evidence_receipts:
  - claim: "p521_shake256_finalize (L98-99) XORs 0x1f at st->pos and 0x80 at byte 135, combining into 0x9f in lane 16 bits 56..63 at st->pos == 135."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static code inspection of shake256_impl.h:82-103; verified against clean-room Python model and hashlib.shake_256 for lengths 0..519."
  - claim: "Zero deterministic tests in test_verify.c, ctime_tests.c, tests.c, tests_exhaustive.c, tests_exhaustive_order_impl.h, or p521_selftest_passes absorb a length congruent to 135 mod 136."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static byte-count census across all shipped test files; no C binaries were compiled or executed."
  - claim: "fuzz_p521.c cases 2 (L123-133) and 5 (L170-203) only assert boolean return codes (0 or 1) and never compare SHAKE256 outputs against an independent oracle."
    pin_index: 6
    method: "source"
    result: "supports"
    limitations: "Static inspection of fuzz_p521.c; standalone mode also checks no digest values."
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-shake256-hash-sizing"
  - type: "cites"
    target: "GRV-115828"
    note: "Source record that spawned terminal follow-up TASK-959873."
  - type: "cites"
    target: "GRV-072430"
    note: "Prior verification that p521_shake256_finalize produces 0x9f at st->pos == 135; this finding identifies that no shipped test exercises that boundary."
  - type: "cites"
    target: "FND-164644"
    note: "Prior test-coverage finding on p521_schnorr_challenge past block 2 (pos == 0/1 at 49/50-byte messages); this finding covers the distinct st->pos == 135 single-byte padding collision across all shipped tests."
  - type: "cites"
    target: "FND-183703"
    note: "Prior test-coverage finding on p521_schnorr_challenge 49-byte block-aligned absorb (pos == 0); distinct from the st->pos == 135 single-byte padding collision."
  - type: "cites"
    target: "FND-154255"
    note: "Prior test-coverage finding on multi-block SHAKE256 squeezing (outlen >= 137); this finding covers the distinct st->pos == 135 finalize padding boundary."
---

## What the text says

In `p521/src/shake256_impl.h` lines 14 and 95-103, `p521_shake256_finalize` pads a 136-byte SHAKE256 block by XORing `0x1f` at byte `st->pos` and `0x80` at byte 135 (`P521_SHAKE256_RATE - 1`) before calling `p521_keccak_f1600`. When `st->pos` equals 135, both XORs hit byte 135 and yield `0x9f`, matching FIPS 202 `pad10*1`.

## The issue

This finding is about the external NIST P-521 reference library `rbitcoin-org/libsecp521r1` rather than SHRINCS itself: no shipped deterministic test or known-answer vector drives `p521_shake256_finalize` with `st->pos` equal to 135. Across `p521_selftest_passes` (`p521/src/p521_impl.h` lines 89-118), `p521/src/test_verify.c`, `p521/src/ctime_tests.c`, `p521/src/tests.c`, `p521/src/tests_exhaustive.c`, `p521/src/tests_exhaustive_order_impl.h`, and `p521/src/test_link.c`, every absorbed input length has remainder 0..132 modulo 136, never 135. Meanwhile `p521/fuzz/fuzz_p521.c` checks only boolean return codes and never checks a digest against an oracle.

## Does it matter

The code handles `st->pos == 135` correctly, but the shipped tests cannot catch regressions at that single-byte padding boundary. Flushing an extra block after writing `0x1f`, or omitting `0x80` when `st->pos == 135`, leaves all other input lengths unchanged so every shipped test passes while lengths congruent to 135 modulo 136 diverge from FIPS 202.

## What would fix it

Add a known-answer check in `p521/src/test_verify.c` calling `secp521r1_tagged_shake256` with a 1-byte tag and 76-byte message (135 absorbed bytes) or `secp521r1_schnorrsig_verify` with a 48-byte message (271 absorbed bytes) against an independent FIPS 202 SHAKE256 oracle.

## Words I introduce

- `pad10*1`: The FIPS 202 multi-rate padding rule that appends a `1` bit, zero or more `0` bits, and a final `1` bit to fill the 1088-bit rate block.
- `known-answer vector`: A fixed input and expected output pair checked by a test against an independent specification.
- `oracle`: An independent FIPS 202 SHAKE256 implementation used to compute expected digests.
- `regression`: A future code change that breaks previously correct behaviour.

## Detailed Technical Analysis

### 1. Direct Answer to `TASK-959873` (`LEAD-auto-GRV-115828-1`)

In `p521/src/shake256_impl.h:82-103`, `P521_SHAKE256_RATE` is `136` (`L14`). `p521_shake256_write` (`L82-93`) permutes via `p521_keccak_f1600(st->s)` and resets `st->pos = 0` immediately whenever `st->pos` reaches `136`, preserving the invariant `0 <= st->pos <= 135`. In `p521_shake256_finalize` (`L95-103`):

```c
st->s[st->pos >> 3] ^= ((uint64_t)0x1fU) << ((st->pos & 7U) << 3);
st->s[(P521_SHAKE256_RATE - 1) >> 3] ^= ((uint64_t)0x80U) << (((P521_SHAKE256_RATE - 1) & 7U) << 3);
```

When `st->pos == 135`:
- Line 98 targets lane `135 >> 3 == 16`, bit offset `(135 & 7U) << 3 == 56`, XORing `0x1fULL << 56`.
- Line 99 targets lane `(136 - 1) >> 3 == 16`, bit offset `((136 - 1) & 7U) << 3 == 56`, XORing `0x80ULL << 56`.
- Neither line increments `st->pos` or touches capacity lane `st->s[17]`. The net XOR into byte 135 is `0x1f ^ 0x80 == 0x9f`, matching FIPS 202 `SHAKE256` suffix `1111` followed by `pad10*1(1088, 135*8 + 4) = 1001` in LSB-first lane bit order (`11111001_2` LSB-first = `0x9f`).

A clean-room Python 3 (`python3 -I`) model of `p521_keccak_f1600` and `p521_shake256_{write,finalize,squeeze}` matches `hashlib.shake_256` bit-for-bit across all 520 lengths `0..519`, confirming net lane-16 top-byte XOR `0x9f` and zero mutation of `s[17]` at lengths `135, 271, 407`. This confirms the prior verifications in `GRV-072430`, `GRV-073129`, `GRV-075776`, and `GRV-077849`.

### 2. Complete Test-Suite Census of Absorbed Lengths Modulo 136

Under `p521_shake256_v4_init` (`p521/src/shake256_impl.h:131-141`) and `p521_shake256_v4_write_frame` (`L122-129`), the domain header absorbs:
- `F("libp521/v4")` (`8 + 10 = 18` bytes),
- `F("SHAKE256")` (`8 + 8 = 16` bytes),
- `F(tag)` (`8 + len(tag)` bytes), and
- `U64_BE(out_len)` (`8` bytes),

for a fixed prefix of `50 + len(tag)` bytes, plus `8 + len(frame)` bytes per subsequent `v4_write_frame`.

Every deterministic SHAKE256 finalize call reachable across `p521_selftest_passes` (`p521_impl.h:112-115`), `p521/src/test_verify.c`, `p521/src/ctime_tests.c`, `p521/src/tests.c` (zero SHAKE256 calls), `p521/src/tests_exhaustive.c` (full-order mode invokes only `p521_selftest_passes`, 0 bytes), `p521/src/tests_exhaustive_order_impl.h` (uses `msg[32]` and `n_pubkeys = 2`), and `p521/src/test_link.c` (`secp521r1_context_create` -> `p521_selftest_passes` 0 bytes, and `secp521r1_context_randomize` 114 bytes) has absorbed length and `st->pos = total % 136` as follows:

| Call site / tag | Test input lengths | Total absorbed | `st->pos` (`mod 136`) |
|---|---|---:|---:|
| `p521_selftest_passes` (`p521_impl.h:112-115`) | empty | 0 | 0 |
| `p521_ecmult_gen_blind` (`ecmult_gen_impl.h:141-145`) | 16 + 66 + 32 | 114 | 114 |
| `tagged_shake256` (`test_verify.c:890-892`) | `tag=0,msg=0`; `tag=1,msg=0` | 58; 59 | 58; 59 |
| `schnorr/aux` (`schnorrsig/main_impl.h:19-21`) | 32 | 101 | 101 |
| `schnorr/nonce` (`schnorrsig/main_impl.h:51-55`) | `msg=7`; `msg=32` | 226; 251 | 90; 115 |
| `schnorr/challenge` (`p521_impl.h:847-851`) | `msg=0, 4, 7, 32` | 223, 227, 230, 255 | 87, 91, 94, 119 |
| `schnorr/adaptor/nonce` (`schnorrsig/main_impl.h:153-158`) | `msg=7`; `msg=32` | 308; 333 | 36; 61 |
| `hd/id` (`hd/main_impl.h:29-31`) | 66 | 129 | 129 |
| `hd/master` (`hd/main_impl.h:61-63`, `seedlen` in 32..64) | `seed=64` (any valid 32..64 -> 99..131) | 131 | 131 |
| `hd/hardened` / `hd/normal` (`hd/main_impl.h:169-179,230-234`) | 64, 66, 4 | 219; 217 | 83; 81 |
| `sp/inputs` / `sp/sharedsecret` / `sp/label` (`silentpayments/main_impl.h`) | fixed (36,66; 66,4; 66,4) | 177; 151; 144 | 41; 15; 8 |
| `ecdh` (`ecdh/main_impl.h:20-22`) | 66 | 128 | 128 |
| `ellsq/encode`, `ellsq/create` (`NULL`/`aux32`), `ellsq/bip324`, `ellsq_xdh_prefix` | fixed | 176, 136 / 176, 416, 394 | 40, 0 / 40, 8, 122 |
| `musig/list` (`n=2`), `musig/weight`, `musig/secnonce-mac`, `musig/pre-ctx`, `musig/pre/nonce*`, `musig/early/nonce*`, `musig/counter/rand` | fixed (`cache=398`) | 200, 208, 377, 469, 400, 256, 158, 198 | 64, 72, 105, 61, 128, 120, 22, 62 |
| `musig/bound-ctx`, `musig/nonce1/2`, `musig/binding` (`test_verify.c`, `ctime_tests.c`, `tests_exhaustive_order_impl.h`) | `msg=0, 4, 7, 32` | 479..511; 404..436; 293..325 | 71, 75, 78, 103; 132, 0, 3, 28; 21, 25, 28, 53 |

No deterministic test invocation reaches `st->pos == 135`. In `p521/fuzz/fuzz_p521.c`, case 2 (`L123-133`) passes `len - 198` bytes to `secp521r1_schnorrsig_verify` and `secp521r1_adaptor_preverify` and case 5 (`L170-203`; call at `L199-200`) passes `len - 132` bytes to `secp521r1_musig_nonce_process`, but both assert only `(ok == 0 || ok == 1)` without comparing any digest or signature against an oracle.

### 3. Mutant-Blindness Demonstration and Candidate Oracle Vector

In clean-room Python (`python3 -I`) over all 520 lengths `0..519`:
1. **Mutant 1 (extra permutation at `pos == 135`)**: Writing `0x1f` through `p521_shake256_write` (which increments `st->pos` and runs `p521_keccak_f1600` when `st->pos == 136`) before XORing `0x80` at byte 135 produces outputs bit-for-bit identical to FIPS 202 on all 517 lengths `len % 136 != 135` and diverges exclusively at `{135, 271, 407}`.
2. **Mutant 2 (omitted `0x80` at `pos == 135`)**: Guarding line 99 with `if (st->pos < P521_SHAKE256_RATE - 1)` leaves byte 135 equal to `0x1f` instead of `0x9f`, matching FIPS 202 on all 517 lengths `len % 136 != 135` and diverging exclusively at `{135, 271, 407}`.

Minimal known-answer test vector for `secp521r1_tagged_shake256(ctx, out32, 32, (const unsigned char *)"t", 1, zeros76, 76)` (absorbed length `18 + 16 + 9 + 8 + 84 = 135` bytes, `st->pos == 135`):
- Expected FIPS 202 SHAKE256 (32 bytes): `5997944c78f4cb6a4caa94e936c0cbe3565cc2cd7c0b3ab3e4bd6744065c1685`
- Mutant 1 output: `8798b8f2748b63faaae9aa2d9f53dbdc07e77ba2e36da74e07e72c3fcaa80989`
- Mutant 2 output: `c1c219f589ec85b04c1d77f36c33edd71f575f4a05c036c675559f545b185b36`

### Attribution

- `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258`, `p521/src/shake256_impl.h`, `p521/src/p521_impl.h`, `p521/src/test_verify.c`, `p521/src/ctime_tests.c`, `p521/src/tests.c`, `p521/src/tests_exhaustive.c`, `p521/src/tests_exhaustive_order_impl.h`, `p521/src/test_link.c`, and `p521/fuzz/fuzz_p521.c`, https://github.com/rbitcoin-org/libsecp521r1/tree/5576d1da62415864b2046e0e208ad63f89d95258, MIT license. Not copied into this repository.

## Live-network testing

not-applicable: no network used.
