---
id: FND-327006
type: finding
title: C++ verifier computes FORS tree indices 8 and 9 in 16 bits
summary: The C++ verifier shifts i left by 13 in unsigned int. On a target with 16-bit unsigned int, trees 8 and 9 wrap to bases 0 and 8192 before widening to uint32_t, so their SL_FORS_TREE addresses alias trees 0 and 1. Pinned fields and Python use 32-bit widths.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-29'
updated: '2026-12-29'
license: MIT
baseline: R4
task: TASK-158373
lease: LSE-375665
finding_type: impl-bug
claim: In bitcoin-hashstone/bitcoin 99618baa src/crypto/shrincs.cpp line 244, the FORS tree index is computed as (i << SPHX_FORS_HEIGHT) + index with unsigned i and unsigned height, so the shift is performed in unsigned int. On a C++ implementation with 16-bit unsigned int, trees 8 and 9 wrap to bases 0 and 8192 before the addition widens to uint32_t, giving them the SL_FORS_TREE addresses of trees 0 and 1 and violating BIP 363's 32-bit forest-wide index rule.
targets:
- COD-hashstone-pr6-shrincs-verifier
- CON-adrs
claimed_severity: low
severity_argument: The defect produces a wrong tree_index and rejects valid stateless signatures only on a conforming C++ target whose unsigned int is 16 bits. That target is not a realistic Bitcoin deployment, and the pinned C++ verifier is the only affected path; the Python reference and test-framework signer use arbitrary-precision integers and four-byte UInt32 words. On such a target the error is deterministic and would be caught by the existing valid stateless vectors if the tests are built there. This is an edge-case non-interoperability deviation with no plausible path to a broken property in normal use, matching the low row of the severity policy.
assumptions:
- The target is a conforming C++ implementation where unsigned int has 16 bits and uint32_t is a distinct 32-bit type, as avr-g++ 14.2.0 provides.
- C++ integer promotions and unsigned left-shift semantics apply as in ISO C++20; the shift count 13 is below the 16-bit width.
- Pinned files are read as text as given in sources.txt; no contributor code was compiled or executed. Only standalone expressions written for this check were compiled.
evidence: 'Blob hashes recomputed with Git blob SHA-1 by check.py: src/crypto/shrincs.cpp 50daa127ea48a46451a1b8b8c4788e61c855bd1b; bip-0363.md 66d8e87fa73bf276adfb66582ab71f21ea414c38; bip-0363/impl/shrincs.py f689306aeefdbe5c51a369e7f2bfc8ea143f0a76; test/functional/test_framework/crypto/shrincs.py 292e9629c2bab2ada4ba9607a247293ee7c7f3c8; src/test/data/shrincs_vectors.json 344ebb0debf052051d4db419e7034602fd44babb. Read shrincs.cpp lines 27-32, 74-94, 225-253: SPHX_FORS_HEIGHT=13 and SPHX_FORS_COUNT=10; Adrs.word3 is uint32_t serialized by WriteBE32; line 234 declares unsigned i; line 244 is const uint32_t tree_index{(i << SPHX_FORS_HEIGHT) + index}; the only uint16_t uses are the WOTS+C counter at lines 144 and 298. Read BIP 363 lines 510-538 (UInt32 range and narrower-field error), 563 and 730-744 (to_bytes and ADRS payload table), 760-830 (Address.pack writes word3 as 4 bytes; ForsTree and ForsPrf declare tree_index UInt32), 1932-1935 (forest-wide formula), 2583-2618 (node_index is
  a 32-bit unsigned integer), and 2704-2783 (tree_index = i * 2**SPHX_FORS_HEIGHT + index_set[i] in fors_sign and fors_pubkey_from_sig). Read bip-0363/impl/shrincs.py lines 41-48, 275-285, 316-336: to_bytes asserts 0 <= x < 2**(8*n), word3 is 4 bytes, and ForsTree/ForsPrf tree_index are UInt32. Read test_framework/crypto/shrincs.py lines 236-314 and 1430-1492: same 4-byte pack and UInt32 fields; tree_index formulas at lines 1432 and 1474. Parsed src/test/data/shrincs_vectors.json: 44 rows, 7 valid stateless rows of 5777 bytes; every stateless signature loops i=0..9, so trees 8 and 9 are always exercised. Ran python3 check.py (all checks passed), which also compiled own expressions: avr-g++ 14.2.0 with static_assert(sizeof(unsigned)==2), sizeof(uint32_t)==4, ((8u<<13)+uint32_t{0})==0, ((9u<<13)+uint32_t{0})==8192 passed; Debian clang 19.1.7.1 with static_assert(sizeof(unsigned)>=4), ((8u<<13)+uint32_t{0})==65536, ((9u<<13)+uint32_t{0})==73728 passed. No contributor code was built, imported
  or executed.'
finder_confidence: 0.93
prior_art: GRV-123567 (R4, same target) exhaustively checked the 81,920 (i,index) pairs and concluded tree_index reaches at most 81,919 and the addition cannot wrap; that check assumes unsigned int is at least 17 bits and did not consider a 16-bit-unsigned implementation. This check extends it by identifying that line 244's left shift is evaluated in unsigned int, so a conforming 16-bit-unsigned target wraps trees 8 and 9 before the widening addition. FND-199125 records that no static_assert bounds the tree_index width, and its reviews state the bound assumes unsigned has at least 17 value bits on standard 32/64-bit targets; it does not record the arithmetic defect. GRV-012876 and GRV-005993 (R1) derive the same tree-8/0 and tree-9/1 aliases under a hypothetical uint16_t store and list the C++ verifier as safe because its tree_index and Adrs.word3 are uint32_t; they do not examine the unsigned-int shift. GRV-003517 and GRV-003739 (R1) likewise analyze a hypothetical 16-bit serializer and
  mark the pinned 32-bit fields safe. GRV-202930 (R4) confirms the forest-wide formula and its 0..81,919 range and says implementations were not checked. GRV-203988 (R4) checks the hashstone FORS address values and climb order but assumes the computed tree_index. GRV-004355, GRV-090429, and GRV-005925 cover other ForsPrf/ForsTree width and address-separation questions at R1 and do not address the 16-bit shift.
pins:
- pin: PIN-EXT-ext-hashstone-crypto
  path: src/crypto/shrincs.cpp
  blob: 50daa127ea48a46451a1b8b8c4788e61c855bd1b
  lines: 27-32
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/crypto/shrincs.cpp#L27-L32
- pin: PIN-EXT-ext-hashstone-crypto
  path: src/crypto/shrincs.cpp
  blob: 50daa127ea48a46451a1b8b8c4788e61c855bd1b
  lines: 74-94
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/crypto/shrincs.cpp#L74-L94
- pin: PIN-EXT-ext-hashstone-crypto
  path: src/crypto/shrincs.cpp
  blob: 50daa127ea48a46451a1b8b8c4788e61c855bd1b
  lines: 225-253
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/crypto/shrincs.cpp#L225-L253
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 510-538
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L510-L538
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 730-744
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L730-L744
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 760-830
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L760-L830
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 1932-1935
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L1932-L1935
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 2704-2783
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L2704-L2783
- pin: PIN-EXT-ext-hashstone-crypto
  path: test/functional/test_framework/crypto/shrincs.py
  blob: 292e9629c2bab2ada4ba9607a247293ee7c7f3c8
  lines: 236-314
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/test/functional/test_framework/crypto/shrincs.py#L236-L314
- pin: PIN-EXT-ext-hashstone-crypto
  path: src/test/data/shrincs_vectors.json
  blob: 344ebb0debf052051d4db419e7034602fd44babb
  lines: 1-354
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/test/data/shrincs_vectors.json#L1-L354
links:
- type: about
  target: COD-hashstone-pr6-shrincs-verifier
- type: cites
  target: GRV-123567
- type: cites
  target: GRV-012876
- type: cites
  target: GRV-005993
- type: cites
  target: GRV-202930
- type: cites
  target: GRV-003517
- type: cites
  target: GRV-003739
- type: cites
  target: FND-199125
- type: cites
  target: GRV-203988
- type: cites
  target: GRV-090429
- type: cites
  target: GRV-004355
- type: cites
  target: GRV-005925
---

# C++ verifier computes FORS tree indices 8 and 9 in 16 bits

## What the text says

BIP 363, lines 730-744, 760-779, 810-830, 1932-1935, and 2704-2782, stores the forest-wide FORS tree index in a four-byte ADRS word typed UInt32 and defines it as i times 2 to the 13th plus a 13-bit leaf index. Writing a value into a narrower field is an error. Trees 8 and 9 occupy indices 65,536 through 81,919.

## The issue

This is about the C++ verifier, not the scheme. At src/crypto/shrincs.cpp lines 30-31 and 234-244, i and the height are unsigned, and line 244 shifts i left by 13 before adding a uint32_t index. The shift is evaluated in unsigned int. Where unsigned int is 16 bits, 8 shifted by 13 is 0 and 9 shifted by 13 is 8,192, so trees 8 and 9 take the bases of trees 0 and 1. The 32-bit word and both Python implementations are correct.

## Does it matter

On a 16-bit-unsigned target, every valid stateless signature hashes all ten FORS trees, so trees 8 and 9 use wrong addresses and verification fails. A signer sharing the error duplicates trees 0 and 1 and reduces ten effective trees to eight. The seven valid stateless vectors would fail such a test. Mainstream 32/64-bit targets are unaffected.

## What would fix it

Shift a uint32_t copy of i so the calculation cannot occur in 16-bit unsigned int, and keep the width assumption visible with a static_assert.

## Words I introduce

16-bit-unsigned target: a C++ implementation where unsigned int has 16 bits and uint32_t is a wider type.

# TASK-158373 / LSE-375665 — working report

Baseline R4. Targets: `COD-hashstone-pr6-shrincs-verifier`, `CON-adrs`.
Question: "Because forest-wide FORS tree_index reaches 81919 (> 65535), would storing tree_index in uint16_t before assigning Adrs.word3 silently truncate indices in trees 8 and 9?"

## Outcome

**Finding, low severity.** The pinned fields are 32-bit and both Python paths are correct, so a literal `uint16_t` store is not present in the pinned files. However, the hashstone C++ verifier computes the forest index as

```cpp
const uint32_t tree_index{(i << SPHX_FORS_HEIGHT) + index};
```

at `src/crypto/shrincs.cpp:244`, with `unsigned i` and `constexpr unsigned SPHX_FORS_HEIGHT{13}`. The left shift is evaluated in `unsigned int`, not in `uint32_t`. On a conforming C++ implementation where `unsigned int` has 16 bits and `uint32_t` is a wider 32-bit type (provided by `avr-g++ 14.2.0`), `8u << 13` wraps to `0` and `9u << 13` wraps to `8192` before the addition widens to `uint32_t`. Trees 8 and 9 therefore obtain the bases of trees 0 and 1, exactly the 16-bit boundary the lead describes, and their `SL_FORS_TREE` addresses alias trees 0 and 1.

The full answer file is `answer.json`.

## Pinned sources checked

Git blob hashes were recomputed in `check.py` using the Git blob SHA-1 formula:

| Pin | Path | Lines | Blob | Role |
|---|---|---:|---|---|
| `PIN-EXT-ext-hashstone-crypto` | `src/crypto/shrincs.cpp` | 27-32 | `50daa127ea48a46451a1b8b8c4788e61c855bd1b` | constants `SPHX_FORS_HEIGHT=13`, `SPHX_FORS_COUNT=10` |
| `PIN-EXT-ext-hashstone-crypto` | `src/crypto/shrincs.cpp` | 74-94 | same | `Adrs.word3` is `uint32_t`, serialized by `WriteBE32` |
| `PIN-EXT-ext-hashstone-crypto` | `src/crypto/shrincs.cpp` | 225-253 | same | `fors_pubkey_from_sig`; line 234 `unsigned i`; line 244 shifts and adds |
| `PIN-EXT-ext-hashstone-crypto` | `test/functional/test_framework/crypto/shrincs.py` | 236-314 | `292e9629c2bab2ada4ba9607a247293ee7c7f3c8` | Python signer `ForsTree`/`ForsPrf`, 4-byte word3, `UInt32` fields |
| `PIN-EXT-ext-hashstone-crypto` | `src/test/data/shrincs_vectors.json` | 1-354 | `344ebb0debf052051d4db419e7034602fd44babb` | 44 vectors, 7 valid stateless 5777-byte rows |
| `PIN-EXT-ext-bip363` | `bip-0363.md` | 510-538, 730-744, 760-830 | `66d8e87fa73bf276adfb66582ab71f21ea414c38` | value types, ADRS payload table, `Address.pack`, `ForsTree`/`ForsPrf` |
| `PIN-EXT-ext-bip363` | `bip-0363.md` | 1932-1935, 2583-2618, 2704-2783 | same | forest-wide formula, 32-bit `node_index`, signer/verifier tree_index formulas |
| `PIN-EXT-ext-bip363` | `bip-0363/impl/shrincs.py` | 41-48, 275-285, 316-336 | `f689306aeefdbe5c51a369e7f2bfc8ea143f0a76` | `to_bytes` range assertion, word3 4 bytes, `UInt32` `tree_index` |

## Direct width check: the pinned fields are 32-bit

- BIP 363 `bip-0363.md:521` defines `UInt32` as `[0, 2**32)`. Lines 535-537 say sizes are normative, a value is written into a field wide enough to hold it, and writing into a narrower field is an error rather than a reduced value.
- `bip-0363.md:730-744`: `SL_FORS_TREE` payload is 4-byte key pair index, 4-byte tree height, 4-byte tree index; `SL_FORS_PRF` payload is 4-byte key pair index, 4-byte zero padding, 4-byte tree index.
- `bip-0363.md:760-779`: `Address.pack` declares `word3: UInt32 = 0` and writes `to_bytes(word3, 4)`.
- `bip-0363.md:810-830`: `ForsTree.tree_index: UInt32` and `ForsPrf.tree_index: UInt32`, passed as `word3`.
- `bip-0363.md:1932-1935`: a node at index `i` in tree `j` at height `h` has forest-wide index `j * 2**(SPHX_FORS_HEIGHT - h) + i` in the `tree_index` field.
- `bip-0363.md:2596` and 2630-2631: `node_index` is a 32-bit unsigned integer with bound `[0, SPHX_FORS_COUNT * 2**SPHX_FORS_HEIGHT)` at leaves and the matching per-height bound internally.
- `bip-0363.md:2715`, `2765`: both signer and verifier compute `tree_index = i * 2**SPHX_FORS_HEIGHT + index_set[i]` with `a=13`, `k=10` (`bip-0363.md:446-447`).
- `bip-0363/impl/shrincs.py:41-48`: `to_bytes(x, n)` asserts `0 <= x < 2**(8*n)`; `word3` is written with `to_bytes(word3, 4)` at line 285; `ForsTree.tree_index` and `ForsPrf.tree_index` are `UInt32` at lines 320 and 334.
- `test/functional/test_framework/crypto/shrincs.py:236-314`: `Address.pack` writes each word as 4 big-endian bytes (`word3.to_bytes(4, "big")`, line 263); `ForsTree.tree_index` and `ForsPrf.tree_index` are annotated `UInt32` at lines 298 and 312. `fors_sign` and `fors_pubkey_from_sig` use `i * 2**SPHX_FORS_HEIGHT + index_set[i]` at lines 1432 and 1474.
- Hashstone C++ `src/crypto/shrincs.cpp:79-81`: `Adrs.word1`, `word2`, `word3` are `uint32_t`; lines 89-91 call `WriteBE32` for each. The only `uint16_t` occurrences in the file are the WOTS+C grind counter at line 144 and line 298.

So there is no `uint16_t tree_index` field or store in the pinned Python or C++ code. If the only question is "does the pinned code truncate `tree_index` by storing it in a `uint16_t`?", the answer is no. The arithmetic check below finds a different, real path to the same tree-8/tree-9 wrap.

## Exact index range

With `SPHX_FORS_HEIGHT = 13` (`2**13 = 8192`) and `SPHX_FORS_COUNT = 10`, tree `i` spans:

| Tree `i` | Leaf range | Exceeds 65,535? |
|---:|---:|---|
| 0 | 0..8,191 | no |
| 1 | 8,192..16,383 | no |
| 2 | 16,384..24,575 | no |
| 3 | 24,576..32,767 | no |
| 4 | 32,768..40,959 | no |
| 5 | 40,960..49,151 | no |
| 6 | 49,152..57,343 | no |
| 7 | 57,344..65,535 | no |
| 8 | 65,536..73,727 | yes |
| 9 | 73,728..81,919 | yes |

The global maximum is `9 * 8192 + 8191 = 81919`, requiring 17 bits. At height 1 the maximum is `9 * 4096 + 4095 = 40959`, so only height 0 leaves cross 65,535. This matches GRV-123567 and GRV-012876/GRV-005993.

## The C++ arithmetic defect

`src/crypto/shrincs.cpp`:

```cpp
30  constexpr unsigned SPHX_FORS_HEIGHT{13};
...
233  uint32_t total{0};
234  for (unsigned i = 0; i < SPHX_FORS_COUNT; ++i) {
...
240      const uint32_t index{total >> bits};
241      total &= (uint32_t{1} << bits) - 1;
...
244      const uint32_t tree_index{(i << SPHX_FORS_HEIGHT) + index};
245      Node node{hasher.Tweaked({.height = 0, .index = tree_address, .type = SL_FORS_TREE, .word1 = keypair_index, .word2 = 0, .word3 = tree_index}, tree_sig.first(N))};
246      for (unsigned j = 0; j < SPHX_FORS_HEIGHT; ++j) {
247          const Adrs parent{.height = 0, .index = tree_address, .type = SL_FORS_TREE, .word1 = keypair_index, .word2 = j + 1, .word3 = tree_index >> (j + 1)};
248          node = hasher.Parent(parent, node, tree_sig.subspan(N * (j + 1), N), (tree_index >> j) & 1);
```

`i` is declared `unsigned` and `SPHX_FORS_HEIGHT` is `constexpr unsigned`. Both operands of `<<` have type `unsigned int`. The usual arithmetic conversions for `(i << SPHX_FORS_HEIGHT) + index` widen only after the shift expression has been evaluated: because `index` is `uint32_t` (a wider unsigned type when `unsigned int` is 16 bits), the shift's `unsigned int` result is converted to `uint32_t` for the addition. The low bits lost in the 16-bit shift are already gone.

### Own-expression target check

`check.py` compiles only two tiny expressions written for this task (no contributor code):

`avr_expr.cpp`:

```cpp
#include <stdint.h>
static_assert(sizeof(unsigned) == 2);
static_assert(sizeof(uint32_t) == 4);
static_assert(((8u << 13) + uint32_t{0}) == 0);
static_assert(((9u << 13) + uint32_t{0}) == 8192);
uint32_t f(unsigned i, uint32_t index) { return (i << 13) + index; }
```

`avr-g++ (GCC) 14.2.0 -std=c++20 -fsyntax-only avr_expr.cpp` exits 0. This confirms on a real 16-bit-`unsigned` target that `8u << 13` is 0, `9u << 13` is 8192, and `uint32_t` is 4 bytes.

`host_expr.cpp`:

```cpp
#include <cstdint>
static_assert(sizeof(unsigned) >= 4);
static_assert(((8u << 13) + uint32_t{0}) == 65536);
static_assert(((9u << 13) + uint32_t{0}) == 73728);
int main() { return 0; }
```

Debian `clang++ 19.1.7` (the `c++` driver) `-std=c++20 -fsyntax-only host_expr.cpp` exits 0. On mainstream 32/64-bit targets, `unsigned int` is at least 32 bits and the expression is correct.

### Resulting bases

For `i = 0..9`:

| `i` | 32-bit `unsigned` base `i << 13` | 16-bit `unsigned` base `(i << 13) & 0xFFFF` |
|---:|---:|---:|
| 0 | 0 | 0 |
| 1 | 8,192 | 8,192 |
| 2 | 16,384 | 16,384 |
| 3 | 24,576 | 24,576 |
| 4 | 32,768 | 32,768 |
| 5 | 40,960 | 40,960 |
| 6 | 49,152 | 49,152 |
| 7 | 57,344 | 57,344 |
| 8 | 65,536 | **0** |
| 9 | 73,728 | **8,192** |

On a 16-bit-`unsigned` target, tree 8 computes `index` (0..8,191), the exact leaf range of tree 0; tree 9 computes `8192 + index` (8,192..16,383), the exact leaf range of tree 1. Parent indices `tree_index >> (j+1)` also use the wrapped value, so both leaf and parent `SL_FORS_TREE` addresses for trees 8 and 9 alias trees 0 and 1 across all 13 levels. The `SL_FORS_ROOTS` address uses only `keypair_index`, so roots remain under the same address; the root values differ because trees 8 and 9 were computed over the wrong addresses.

## Consequences

- **Verifier vs correct signer:** every valid stateless signature exercises all 10 FORS trees. On a 16-bit-`unsigned` build, the verifier hashes the revealed leaf and authentication path for trees 8 and 9 under tree 0/1 addresses, produces different roots, and the final comparison with `sl_root` fails. All seven valid stateless vectors in `src/test/data/shrincs_vectors.json` are 5,777-byte stateless signatures and would fail such a test. Those rows are exactly the seven `valid` rows with signature length 5777 (zero-based array indices 6, 7, 8, 14, 21, 22, 23; comments say "stateless ... 5777 bytes"). `src/test/shrincs_tests.cpp:24-77` verifies every row and checks `valid >= 25` and `stateless >= 2`; it would catch the bug on a 16-bit-`unsigned` build.
- **Symmetric signer and verifier with the same error:** trees 8 and 9 become clones of trees 0 and 1, reducing the effective FORS tree count from `k = 10` to `k = 8` and single-signature FORS security from `10 * 13 = 130` bits to `8 * 13 = 104` bits (26-bit loss). No pinned signer in this packet has the 16-bit-unsigned bug: BIP 363 Python uses arbitrary-precision integers with `UInt32` fields, and the hashstone test-framework signer also uses Python integers and `UInt32` fields.
- **Mainstream targets:** 32/64-bit Bitcoin Core targets have at least 32-bit `unsigned int`; the table above shows the correct values there. Severity is low: the wrong value occurs only on a conforming 16-bit-`unsigned` C++ implementation, not on realistic Bitcoin deployments, and Python paths are correct. The finding is a deterministic implementation bug and a test would catch it on that target, not a test-coverage gap.

## Pinned vector coverage

`check.py` parsed `src/test/data/shrincs_vectors.json` (44 rows total): 7 valid stateless rows with signature length 5,777 bytes (the other valid rows are stateful lengths 548, 564, 580, 596, 1,543, 1,559, 1,655, 4,615; invalid rows are excluded). Any stateless signature calls the `for (unsigned i = 0; i < SPHX_FORS_COUNT; ++i)` loop at `shrincs.cpp:234` for all ten trees. Therefore trees 8 and 9 are always reached on every stateless signature; there is no vector gap for this boundary. The existing positive vectors would fail a 16-bit-unsigned verifier.

## Prior records and how this differs

- **GRV-123567 (R4, required prior):** exhaustively checked all 81,920 `(i,index)` pairs for `shrincs.cpp:244`, confirmed bit disjointness and unique parent `word3` values across the ten trees, and wrote that `tree_index` reaches at most 81,919, "which is below 2^17 and far below the uint32 limit, so the addition cannot wrap." That is true on 32/64-bit `unsigned int`; it does not consider that the left shift is performed in `unsigned int`, which can be 16 bits on a conforming C++ target. This check extends it by identifying the 16-bit-unsigned shift wrap.
- **FND-199125 (R4, context record):** records that no `static_assert` bounds the FORS `tree_index` width; its review notes state the safe bound assumes `unsigned` has at least 17 value bits on standard 32/64-bit targets. It does not record the arithmetic failure on a 16-bit-`unsigned` target.
- **GRV-012876 and GRV-005993 (R1):** derive the same tree-8→0 and tree-9→1 aliases for a hypothetical `uint16_t` store, and list the C++ verifier as safe because `tree_index` and `Adrs.word3` are `uint32_t`. This check reaches the R4 hashstone commit and shows the shift operand, not the declared result type, is the 16-bit path.
- **GRV-003517 and GRV-003739 (R1):** analyze hypothetical 16-bit ADRS serializers and mark the pinned 32-bit fields and Python range check as safe; they do not examine C++ `unsigned int` width.
- **GRV-202930 (R4):** confirms the forest-wide formula and 0..81,919 range; says implementations were not checked.
- **GRV-203988 (R4):** checks hashstone FORS leaf/parent address values and climb order, assuming the computed `tree_index`; it covers the address-shaping path, not the arithmetic width.
- **GRV-004355, GRV-090429, GRV-005925 (R1):** cover other `ForsPrf`/`ForsTree` fields and truncation questions (32-bit truncation of the 36-bit XMSS `tree_address`, type-byte separation, forest-wide index inclusion); none addresses a 16-bit-`unsigned` shift.

## Method and limits

- Read-only static reading of pinned files in `/data/pins`; blob hashes recomputed with Git blob SHA-1 in `check.py`.
- Ran `python3 check.py`, which verified all blob hashes, line/symbol assertions, vector counts, 16-bit vs 32-bit base arithmetic, and compiled the two own-expression snippets with `avr-g++ 14.2.0` and Debian `clang++ 19.1.7`.
- Did not build the full hashstone/Bitcoin Core tree or compile `src/crypto/shrincs.cpp` for a 16-bit target: the sandbox has `avr-g++`, but the full file needs the project's C++20 headers and build; the defect is in the standalone shift expression and is established by target semantics plus the own-expression compile check. No contributor code was run.
- No network or external writes were used. The check script is `check.py` and the two generated snippets are `avr_expr.cpp` and `host_expr.cpp`.


The agent wrote check.py (8268 characters) as well. That is too long to carry here, so what it establishes is stated above instead.
