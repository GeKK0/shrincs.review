---
id: FND-276229
type: finding
title: static_assert for stateful maximum uses truncating index width
summary: The stateful maximum assertion truncates the leaf-index width while SignatureSize rounds up. At 32 bits they agree; with FXMSS_INDEX_BITS at 33-39 all three assertions pass and the header stays 4615, while SignatureSize(0) returns 4616. Informational; current value 32 is unaffected.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-981681
lease: LSE-318709
finding_type: impl-bug
claim: At bitcoin-hashstone/bitcoin 99618baa373ec6071356d464ae70a91950b965db (PIN-EXT-ext-hashstone-crypto), src/crypto/shrincs.cpp line 55 verifies STATEFUL_SIGNATURE_SIZE_MAX against a sum using floor(FXMSS_INDEX_BITS / 8), while SignatureSize at line 339 uses ceil(min(leaf_depth, FXMSS_INDEX_BITS) / 8); the constants agree at FXMSS_INDEX_BITS=32, but changing only line 48 to any value 33 through 39 compiles all three static_asserts and leaves the header maximum at 4615 while SignatureSize(0) returns 4616. BIP 363 lines 464 and 3278/3352 use ceildiv and agree with SignatureSize, so line 55 fails to tie the header maximum to that formula for those parameter values.
targets:
- COD-hashstone-pr6-shrincs-verifier
claimed_severity: informational
assumptions:
- Pinned content is read at PIN-EXT-ext-hashstone-crypto commit 99618baa373ec6071356d464ae70a91950b965db; src/crypto/shrincs.cpp and src/crypto/shrincs.h have the same blobs at PIN-EXT-ext-hashstone-rest commit b469e9c9409301429f46a1fbeda005df702e7ca0.
- The parameter edit changes only FXMSS_INDEX_BITS at src/crypto/shrincs.cpp line 48; the header constants remain 548, 4615 and 5777.
- For the checked range FXMSS_INDEX_BITS=33..39, FXMSS_HEIGHT=255 exceeds FXMSS_INDEX_BITS, so min(leaf_depth, FXMSS_INDEX_BITS) equals FXMSS_INDEX_BITS at the maximum-depth indicator 0; C++ unsigned division truncates.
- The compilation probe copies the pinned shrincs.cpp into the work directory, edits only line 48 in the copy, and compiles it with clang++ 19.1.7 -std=c++20; no pinned file or /data/repo is modified.
evidence: 'Pinned blob hashes recomputed with git hash-object: src/crypto/shrincs.h 8030d288631d7d78cd5c36cb326be894310b757e (L24-41: PUBKEY_SIZE 48, STATEFUL_SIGNATURE_SIZE_MIN 548, STATEFUL_SIGNATURE_SIZE_MAX 4615, STATELESS_SIGNATURE_SIZE 5777, non-constexpr SignatureSize declaration at L41); src/crypto/shrincs.cpp 50daa127ea48a46451a1b8b8c4788e61c855bd1b (L22 N=16, L47 FXMSS_HEIGHT=255, L48 FXMSS_INDEX_BITS=32, L49-51 WOTS_C_CHAIN_COUNT=32 and WOTS_C_CHAINS_SIZE=512; L53 static_assert 1+SPHX_SIGNATURE_SIZE==5777; L54 static_assert 1+N+1+2+WOTS_C_CHAINS_SIZE+N==548; L55 static_assert 1+N+FXMSS_INDEX_BITS/8+2+WOTS_C_CHAINS_SIZE+N*FXMSS_HEIGHT==4615; L335-341 SignatureSize with L339 leaf_index_size=(min(leaf_depth,FXMSS_INDEX_BITS)+7)/8 and L340 sum). At b469e9c9 the shrincs.h and shrincs.cpp blobs are identical; src/test/shrincs_tests.cpp blob 3a19b08443ac488d26941524a088a7ae595e4a2e L104-109 checks SignatureSize at 14 indicators including {0,4615} and against every valid vector, while
  crypto-pin src/test/shrincs_tests.cpp blob d2b5dde8bc2d151844f4f3dad0b270fbb7e20014 L38-39 uses STATEFUL_SIGNATURE_SIZE_MAX only as an upper range check on valid vectors. Pinned BIP 363 bip-0363.md blob 66d8e87fa73bf276adfb66582ab71f21ea414c38: L434 FXMSS_INDEX_BITS=32, L461-464 FXMSS_SIGNATURE_SIZE_MAX=4594 and SHRINCS_SF_SIGNATURE_SIZE_MAX=4615 with expression 1+16+ceildiv(FXMSS_INDEX_BITS,8)+FXMSS_SIGNATURE_SIZE_MAX, L3277-3278 signer leaf_index_bytes with ceildiv(min(leaf_depth,FXMSS_INDEX_BITS),8), L3351-3356 verifier leaf_index_size with ceildiv(min(leaf_depth,FXMSS_INDEX_BITS),8). Commands: python3 check_static_assert_ties.py sweeps single-parameter edits and finds exactly FXMSS_INDEX_BITS=33..39 pass all three static_asserts with header 548/4615/5777 yet SignatureSize(0)=4616 (min 548, stateless 5777); FXMSS_INDEX_BITS=32 gives 4615, and all other single-parameter edits that alter a size fail at least one assert. Compilation probe: clang++ 19.1.7 -std=c++20 compiled a copy of pinned
  src/crypto/shrincs.cpp with only line 48 changed to FXMSS_INDEX_BITS=33, exit 0, no assertion failure; a query binary printed header constants min=548 max=4615 stateless=5777 and SignatureSize(0)=4616, SignatureSize(254)=548, SignatureSize(255)=5777, while the unmodified pinned copy printed SignatureSize(0)=4615. See report.md for the probe output.'
finder_confidence: 0.98
prior_art: 'GRV-174604 checked the 4615 constant against BIP 363 at the fixed 32-bit value and verified equality; GRV-124150 noted in passing that a non-multiple-of-8 FXMSS_INDEX_BITS would make integer division differ from ceildiv but reported no defect; GRV-128709 established that SignatureSize is non-constexpr and that L53-55 compare field sums directly; GRV-123369 and GRV-124016 covered the unit-test and Verify/SignatureSize runtime ties. This check extends them by testing the assertion itself under single-parameter edits: FXMSS_INDEX_BITS values 33-39 compile with all three assertions true while the header maximum stays 4615 and SignatureSize(0) becomes 4616. GRV-040850 found the analogous literal-8 hardcode on the net-node sibling, where any index-width change bypassed the assertion; the hashstone line uses FXMSS_INDEX_BITS / 8, which narrows the bypass to bit widths that truncate to the same byte count.'
pins:
- pin: PIN-EXT-ext-hashstone-crypto
  path: src/crypto/shrincs.h
  blob: 8030d288631d7d78cd5c36cb326be894310b757e
  lines: 24-41
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/crypto/shrincs.h#L24-L41
- pin: PIN-EXT-ext-hashstone-crypto
  path: src/crypto/shrincs.cpp
  blob: 50daa127ea48a46451a1b8b8c4788e61c855bd1b
  lines: 46-55
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/crypto/shrincs.cpp#L46-L55
- pin: PIN-EXT-ext-hashstone-crypto
  path: src/crypto/shrincs.cpp
  blob: 50daa127ea48a46451a1b8b8c4788e61c855bd1b
  lines: 335-341
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/crypto/shrincs.cpp#L335-L341
- pin: PIN-EXT-ext-hashstone-crypto
  path: src/test/shrincs_tests.cpp
  blob: d2b5dde8bc2d151844f4f3dad0b270fbb7e20014
  lines: 98-109
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/test/shrincs_tests.cpp#L98-L109
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 461-464
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L461-L464
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 3276-3278
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L3276-L3278
- pin: PIN-EXT-ext-bip363
  path: bip-0363.md
  blob: 66d8e87fa73bf276adfb66582ab71f21ea414c38
  lines: 3349-3356
  permalink: https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L3349-L3356
links:
- type: about
  target: COD-hashstone-pr6-shrincs-verifier
- type: cites
  target: GRV-174604
- type: cites
  target: GRV-124150
- type: cites
  target: GRV-128709
- type: cites
  target: GRV-123369
- type: cites
  target: GRV-124016
- type: cites
  target: GRV-040850
---

# static_assert for stateful maximum uses truncating index width

## What the text says

src/crypto/shrincs.h, lines 26-41, declares the size constants 548, 4615 and 5777 and says SignatureSize returns the exact size for each indicator byte. src/crypto/shrincs.cpp, lines 47-55, sets FXMSS_INDEX_BITS to 32 and static_asserts those constants against sums of component sizes; lines 335-341 implement SignatureSize, rounding up the smaller of leaf depth and FXMSS_INDEX_BITS to whole bytes.

## The issue

This is about the C++ implementation, not the SHRINCS scheme. The maximum assertion at src/crypto/shrincs.cpp, line 55, uses FXMSS_INDEX_BITS / 8, which rounds down, while SignatureSize at line 339 rounds up. At 32 both give four bytes and 4615 is correct. If only FXMSS_INDEX_BITS changes to 33 through 39, all three static_asserts pass, the header keeps 4615, and SignatureSize(0) returns 4616, so the check no longer ties the header maximum to SignatureSize.

## Does it matter

At the current value no size is wrong and the script caller computes SignatureSize directly, so current behaviour is unchanged; only the unit test range check uses the exported maximum. Under a 33-39 edit the build accepts an understated public maximum, caught only at runtime. Informational: a latent guard weakness, not a current consensus deviation.

## What would fix it

Compute the leaf-index byte count once with a constexpr helper using the smaller of leaf depth and FXMSS_INDEX_BITS, rounded up, and use it in the assertions and SignatureSize. At minimum, replace line 55's FXMSS_INDEX_BITS / 8 with line 339's rounded-up expression; edits in 33 through 39 would then fail compilation.

## Words I introduce

None.

# TASK-981681 / ASK-023402 — working notes (lease LSE-318709)

## Question

Are the inline `constexpr` size bounds in `src/crypto/shrincs.h` verified at compile time against `SignatureSize`? Because `SignatureSize(uint8_t indicator)` at `src/crypto/shrincs.h` line 41 is declared non-`constexpr`, do any `static_assert`s tie the header constants `548`, `4615`, `5777` to the `SignatureSize` formula, or could a parameter edit let them silently diverge until runtime?

Target: `COD-hashstone-pr6-shrincs-verifier`; stratum core-consensus; baseline R4.

## Answer

Yes, there are compile-time assertions for the three constants, but they do not call `SignatureSize`. At the pinned parameters all three constants match the `SignatureSize` endpoints. One narrow parameter-edit path is nevertheless unchecked by the assertions: changing only `FXMSS_INDEX_BITS` from `32` to any value `33..39` passes all three `static_assert`s while `SignatureSize(0)` becomes `4616` and `STATEFUL_SIGNATURE_SIZE_MAX` remains `4615`. The cause is that line 55 uses floor division `FXMSS_INDEX_BITS / 8`, whereas `SignatureSize` line 339 uses ceiling division `(std::min(leaf_depth, FXMSS_INDEX_BITS) + 7) / 8`. This is a latent implementation-guard defect (informational), not a current mismatch at 32 bits.

## Pinned files and blobs (verified with `git hash-object`)

- `PIN-EXT-ext-hashstone-crypto` (`bitcoin-hashstone/bitcoin` `99618baa373ec6071356d464ae70a91950b965db`):
  - `src/crypto/shrincs.h` — `8030d288631d7d78cd5c36cb326be894310b757e`
    - L25 `PUBKEY_SIZE{48}`
    - L27 `STATEFUL_SIGNATURE_SIZE_MIN{548}`
    - L28 `STATEFUL_SIGNATURE_SIZE_MAX{4615}`
    - L30 `STATELESS_SIGNATURE_SIZE{5777}`
    - L32 `SIGNATURE_SIZE_MAX{STATELESS_SIGNATURE_SIZE}`
    - L41 `size_t SignatureSize(uint8_t indicator);` (no `constexpr`)
  - `src/crypto/shrincs.cpp` — `50daa127ea48a46451a1b8b8c4788e61c855bd1b`
    - L22 `N{16}`; L47 `FXMSS_HEIGHT{255}`; L48 `FXMSS_INDEX_BITS{32}`; L49 `WOTS_C_CHAIN_COUNT{32}`; L51 `WOTS_C_CHAINS_SIZE{512}`
    - L53 `static_assert(1 + SPHX_SIGNATURE_SIZE == STATELESS_SIGNATURE_SIZE);`
    - L54 `static_assert(1 + N + 1 + 2 + WOTS_C_CHAINS_SIZE + N == STATEFUL_SIGNATURE_SIZE_MIN);`
    - L55 `static_assert(1 + N + FXMSS_INDEX_BITS / 8 + 2 + WOTS_C_CHAINS_SIZE + N * FXMSS_HEIGHT == STATEFUL_SIGNATURE_SIZE_MAX);`
    - L335–341 `SignatureSize`: L337 returns `STATELESS_SIGNATURE_SIZE` for indicator 255; L338 `leaf_depth = FXMSS_HEIGHT - indicator`; L339 `leaf_index_size{(std::min(leaf_depth, FXMSS_INDEX_BITS) + 7) / 8}`; L340 sums `1 + N + leaf_index_size + 2 + WOTS_C_CHAINS_SIZE + size_t{leaf_depth} * N`.
  - `src/test/shrincs_tests.cpp` — `d2b5dde8bc2d151844f4f3dad0b270fbb7e20014`
    - L38–39 range-checks valid vectors against `STATEFUL_SIGNATURE_SIZE_MIN`/`MAX`.
    - L100–109 `signature_size` checks `SignatureSize` at 14 literal pairs including `{254,548}`, `{0,4615}`, `{255,5777}`, and every valid vector.
- `PIN-EXT-ext-hashstone-rest` (`bitcoin-hashstone/bitcoin` `b469e9c9409301429f46a1fbeda005df702e7ca0`):
  - `src/crypto/shrincs.h` and `src/crypto/shrincs.cpp` have the same blobs as above.
  - `src/test/shrincs_tests.cpp` — `3a19b08443ac488d26941524a088a7ae595e4a2e`, same L98–110 test; L44–45 range check.
  - In the rest pin, grep for `STATEFUL_SIGNATURE_SIZE_MIN|MAX` hits only `shrincs.h`, `shrincs.cpp` L54–55, and `shrincs_tests.cpp` L45. Policy uses `SIGNATURE_SIZE_MAX` (stateless 5777) only: `src/policy/policy.h` L62 `MAX_STANDARD_TAPSCRIPT_C2_STACK_ITEM_SIZE{5778}`, `src/policy/policy.cpp` L266 `static_assert(MAX_STANDARD_TAPSCRIPT_C2_STACK_ITEM_SIZE == shrincs::SIGNATURE_SIZE_MAX + 1)`. `src/script/interpreter.cpp` L1913 uses `SignatureSize(sig[0])`, not the stateful header maximum.
- `PIN-EXT-ext-bip363` (`SHRINCS/bips` `19e39029f73ff8a1b096ec67798d8d9675955406`):
  - `bip-0363.md` — `66d8e87fa73bf276adfb66582ab71f21ea414c38`
    - L434 `FXMSS_INDEX_BITS` 32.
    - L461–464: `FXMSS_SIGNATURE_SIZE_MAX` 4594; `SHRINCS_SF_SIGNATURE_SIZE_MAX` 4615 = `1 + 16 + ceildiv(FXMSS_INDEX_BITS, 8) + FXMSS_SIGNATURE_SIZE_MAX`.
    - L3277–3278 signer index width `ceildiv(min(leaf_depth, FXMSS_INDEX_BITS), 8)`.
    - L3351–3356 verifier index width `ceildiv(min(leaf_depth, FXMSS_INDEX_BITS), 8)`.

## Static analysis

At `FXMSS_INDEX_BITS=32`, `FXMSS_HEIGHT=255`:

- L53: `1 + SPHX_SIGNATURE_SIZE` = `1 + 5776` = `5777`, equals `STATELESS_SIGNATURE_SIZE`.
- L54: `1 + 16 + 1 + 2 + 512 + 16` = `548`, equals `STATEFUL_SIGNATURE_SIZE_MIN`; this equals `SignatureSize(254)` (depth 1, 1 index byte).
- L55: `1 + 16 + 4 + 2 + 512 + 4080` = `4615`, equals `STATEFUL_SIGNATURE_SIZE_MAX`; this equals `SignatureSize(0)` (depth 255, `ceil(32/8)=4` bytes).
- No `static_assert` calls `SignatureSize`; L53–55 use hand-written field sums. GRV-128709 records why the non-`constexpr` function cannot be used directly in an assertion from another translation unit.

The discrepancy is L55's `FXMSS_INDEX_BITS / 8` (floor) vs L339's `(std::min(leaf_depth, FXMSS_INDEX_BITS) + 7) / 8` (ceil of capped width). Also L55 omits the `min(FXMSS_HEIGHT, ...)` cap. At bit width 32 both widths are 4, so the current value is correct. For `FXMSS_INDEX_BITS=33..39`, floor gives 4 and ceil gives 5; a maximum-depth signature adds 5 index bytes, so `SignatureSize(0) = 4616`, while L55 still computes `4615` and passes `STATEFUL_SIGNATURE_SIZE_MAX == 4615`.

## Parameter sweep (script `check_static_assert_ties.py`)

`python3 check_static_assert_ties.py` recomputes the three assertion expressions and `SignatureSize` for all 256 indicator bytes while editing each size-related parameter alone over ranges (`N` 1..32, chain counts, SPHX parameters, `FXMSS_HEIGHT` 1..255, `FXMSS_INDEX_BITS` 0..128, `WOTS_C_CHAIN_COUNT` 1..64). Results:

- Base 32: asserts `(True, True, True)`; endpoints min 548, max 4615, stateless 5777.
- Single-parameter edits that pass all three asserts but mismatch a header endpoint: exactly `FXMSS_INDEX_BITS = 33,34,35,36,37,38,39`, each with min 548, max 4616, stateless 5777.
- All other single-parameter edits that pass the asserts (`WOTS_CHAIN_BITS` 1,2,3,5,6,7,8) do not change any size used by `SignatureSize` or the constants.
- `FXMSS_INDEX_BITS` 28..31 and 40..44 fail the L55 assertion (floor width 3 or 5), while 33..39 pass with stale 4615.

Because `FXMSS_INDEX_BITS` is a compile-time constant, no runtime input can trigger this; it requires a source parameter edit. The existing runtime `signature_size` test (line 103) checks `SignatureSize(0)==4615` and would fail at runtime after such an edit, but compilation and `static_assert` verification succeed.

## Compilation and execution probe

Copied the pinned `src/crypto/shrincs.cpp` to a working copy and changed only line 48 `FXMSS_INDEX_BITS{32}` to `FXMSS_INDEX_BITS{33}` (no writes under `/data` or `/tmp`). Built with `clang++ 19.1.7 -std=c++20` using the pinned `src` include path:

- `clang++ -std=c++20 -ffunction-sections -fdata-sections -I <pin>/src -c <modified copy of pinned src/crypto/shrincs.cpp> -o <object file>` — exit 0, all three `static_assert`s passed.
- Linked a small driver that includes the pinned `src/crypto/shrincs.h`, static_asserts header constants 548/4615/5777 and calls `SignatureSize`, against the 33-bit object with `--gc-sections`; output:
  - `header constants: min=548 max=4615 stateless=5777`
  - `SignatureSize(0)=4616`, `SignatureSize(1)=4600`, `SignatureSize(222)=1064`, `SignatureSize(254)=548`, `SignatureSize(255)=5777`.
- Same query against a copy of the unmodified pinned `shrincs.cpp` (32 bits) printed `header constants: min=548 max=4615 stateless=5777`, `SignatureSize(0)=4615`, `SignatureSize(1)=4599`, `SignatureSize(222)=1063`, `SignatureSize(254)=548`, `SignatureSize(255)=5777`.

## Prior art and how this differs

Records read: `GRV-174604` (answered ASK-021762: BIP 363 L464 equals 4615 and L55 sum at 32 bits), `GRV-124150` (same check plus sweep of all indicators; noted non-multiple-of-8 index width would make integer division differ from ceildiv but reported no defect), `GRV-128709` (SignatureSize non-constexpr; L53–55 compare field sums; making it constexpr in test TU needs changes), `GRV-123369` (equality transitive through literals/asserts/tests), `GRV-124016` (runtime tests catch formula drift between Verify and SignatureSize), `GRV-040850` (net-node sibling had literal 8 in L55, so index-width change could bypass assertion). Required target record cited: `GRV-174604`.

This check extends those records by testing single-parameter edits against the actual hashstone assertions and compiling the actual pinned translation unit with `FXMSS_INDEX_BITS=33`: the assertions pass while the header maximum stays 4615 and `SignatureSize(0)` is 4616. It identifies the remaining 33–39 truncation hole after the net-node literal 8 was replaced by `FXMSS_INDEX_BITS / 8`.

## Fixed expression

Use the same capped ceiling width as L339 in L55 (and ideally in a shared `constexpr` helper used by both L54/L55 and `SignatureSize`):

`1 + N + (std::min<unsigned>(FXMSS_HEIGHT, FXMSS_INDEX_BITS) + 7) / 8 + 2 + WOTS_C_CHAINS_SIZE + N * FXMSS_HEIGHT == STATEFUL_SIGNATURE_SIZE_MAX`

With that expression, `FXMSS_INDEX_BITS=33..39` would evaluate to 4616 against 4615 and fail compilation. At the pinned 32-bit value it remains 4615 and matches `SignatureSize(0)`.

## Limits

Static reading plus own Python arithmetic and a `clang++` compile/run of the single pinned translation unit (with only line 48 changed in the copy). No full Bitcoin build, no test binary, no network. The full source tree was not modified.


## Script check_static_assert_ties.py

```python
#!/usr/bin/env python3
"""Sweep single-parameter edits of the pinned hashstone SHRINCS size parameters.

At PIN-EXT-ext-hashstone-crypto src/crypto/shrincs.cpp blob
50daa127ea48a46451a1b8b8c4788e61c855bd1b and src/crypto/shrincs.h blob
8030d288631d7d78cd5c36cb326be894310b757e.
The three static_asserts use manual endpoint expressions; SignatureSize uses
(min(depth, FXMSS_INDEX_BITS) + 7) / 8. Report single-parameter edits that
pass all three asserts but make a header endpoint disagree with SignatureSize.
No pinned code is compiled or executed.
"""
from math import ceil

BASE = dict(
    N=16, WOTS_CHAIN_BITS=4,
    SPHX_LAYER_COUNT=5, SPHX_XMSS_HEIGHT=9, SPHX_FORS_HEIGHT=13,
    SPHX_FORS_COUNT=10, WOTS_TW_CHAIN_COUNT1=32, WOTS_TW_CHAIN_COUNT2=3,
    FXMSS_HEIGHT=255, FXMSS_INDEX_BITS=32,
    WOTS_C_CHAIN_COUNT=32,
)
HDR = dict(STATEFUL_MIN=548, STATEFUL_MAX=4615, STATELESS=5777)

def derive(p):
    N = p['N']
    wtc = p['WOTS_TW_CHAIN_COUNT1'] + p['WOTS_TW_CHAIN_COUNT2']
    wots_tw = wtc * N
    sphx_xmss = wots_tw + N * p['SPHX_XMSS_HEIGHT']
    hypertree = p['SPHX_LAYER_COUNT'] * sphx_xmss
    fors = N * p['SPHX_FORS_COUNT'] * (p['SPHX_FORS_HEIGHT'] + 1)
    sphx = N + fors + hypertree
    wots_c = p['WOTS_C_CHAIN_COUNT'] * N
    return N, sphx, wots_c

def asserts(p):
    N, sphx, wots_c = derive(p)
    return (
        1 + sphx == HDR['STATELESS'],
        1 + N + 1 + 2 + wots_c + N == HDR['STATEFUL_MIN'],
        1 + N + p['FXMSS_INDEX_BITS'] // 8 + 2 + wots_c + N * p['FXMSS_HEIGHT'] == HDR['STATEFUL_MAX'],
    )

def sig_size(indicator, p):
    N, sphx, wots_c = derive(p)
    H = p['FXMSS_HEIGHT']
    if indicator == H:
        return HDR['STATELESS']
    depth = (H - indicator) & 0xffffffff  # unsigned arithmetic like C++ unsigned H - promoted indicator
    width = (min(depth, p['FXMSS_INDEX_BITS']) + 7) // 8
    return 1 + N + width + 2 + wots_c + depth * N

def endpoints(p):
    # all indicators 0..255; for H<=255, H is the stateless branch.
    vals = [sig_size(i, p) for i in range(256)]
    stateful = [sig_size(i, p) for i in range(256) if i != p['FXMSS_HEIGHT']]
    return dict(
        min=min(stateful) if stateful else None,
        max=max(stateful) if stateful else None,
        stateless=sig_size(p['FXMSS_HEIGHT'], p),
        all_min=min(vals), all_max=max(vals),
    )

base_asserts = asserts(BASE)
base_end = endpoints(BASE)
print('base asserts (stateless, min, max):', base_asserts)
print('base endpoints:', base_end, 'header:', HDR)
assert all(base_asserts)
assert base_end['min'] == HDR['STATEFUL_MIN']
assert base_end['max'] == HDR['STATEFUL_MAX']
assert base_end['stateless'] == HDR['STATELESS']

# Plausible single-parameter edit ranges (kept modest to finish instantly).
RANGES = {
    'N': range(1, 33),
    'WOTS_CHAIN_BITS': range(1, 9),
    'SPHX_LAYER_COUNT': range(1, 13),
    'SPHX_XMSS_HEIGHT': range(1, 17),
    'SPHX_FORS_HEIGHT': range(1, 21),
    'SPHX_FORS_COUNT': range(1, 21),
    'WOTS_TW_CHAIN_COUNT1': range(1, 65),
    'WOTS_TW_CHAIN_COUNT2': range(1, 17),
    'FXMSS_HEIGHT': range(1, 256),
    'FXMSS_INDEX_BITS': range(0, 129),
    'WOTS_C_CHAIN_COUNT': range(1, 65),
}

silent = []
uncaught_any = []
for name, vals in RANGES.items():
    for v in vals:
        if v == BASE[name]:
            continue
        p = dict(BASE); p[name] = v
        a = asserts(p)
        end = endpoints(p)
        mismatch = (end['min'] != HDR['STATEFUL_MIN'] or
                    end['max'] != HDR['STATEFUL_MAX'] or
                    end['stateless'] != HDR['STATELESS'])
        if all(a) and mismatch:
            silent.append((name, v, end))
        # compile passes but a size differs (includes changes that legitimately need header update)
        if all(a):
            uncaught_any.append((name, v, end))

print(f'\nSingle-parameter edits that pass all three static_asserts but mismatch an endpoint ({len(silent)}):')
for name, v, end in silent:
    print(f'  {name}={v}: min={end["min"]} max={end["max"]} stateless={end["stateless"]}')

print(f'\nAll single-parameter edits passing the asserts ({len(uncaught_any)}):')
for name, v, end in uncaught_any:
    print(f'  {name}={v}: min={end["min"]} max={end["max"]} stateless={end["stateless"]}')

# Focused table for FXMSS_INDEX_BITS around 32.
print('\nFXMSS_INDEX_BITS sweep 28..44 (fixed header constants):')
print(' bits  assert(MIN,MAX,SL)  SignatureSize(0)  header_max_match')
for w in range(28, 45):
    p = dict(BASE); p['FXMSS_INDEX_BITS'] = w
    a = asserts(p)
    end = endpoints(p)
    print(f' {w:4d}  {str(a):<18} {end["max"]:16d}  {end["max"] == HDR["STATEFUL_MAX"]}')
```
