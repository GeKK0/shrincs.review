---
id: FND-272571
type: finding
title: Cuckoo epoch size wraps above 95,443,718 slots and ages entries early
summary: At -maxsigcachesize=5826, each Cuckoo cache gets 95,453,184 slots; (45 * size) / 100 wraps modulo 2^32 to 4,259 instead of 42,953,932. The stated 45% epoch size becomes 0.0045%, so a full-table scan runs about every 4,259 inserts and entries age thousands of times sooner.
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
task: TASK-979467
lease: LSE-314533
finding_type: impl-bug
claim: At bitcoin-hashstone/bitcoin commit b469e9c9409301429f46a1fbeda005df702e7ca0, SignatureCache::SignatureCache passes max_size_bytes to CuckooCache::setup_bytes (src/script/sigcache.cpp L43), and CuckooCache::setup computes epoch_size = max(1, (45 * size) / 100) in uint32_t (src/cuckoocache.h L347). With -maxsigcachesize=5826 each cache receives 95,453,184 slots and the 32-bit product 45 * size wraps modulo 2^32 to 425,984, giving epoch_size 4,259 instead of 42,953,932, contrary to the 45% epoch size stated at src/cuckoocache.h L189-196 and L346.
targets:
- COD-hashstone-pr7-sigcache
claimed_severity: low
severity_argument: 'Low under policy/severity.yaml (a deviation with no plausible path to a broken property, with an edge-case consequence and no security effect). It is above informational because a concrete consequence follows at -maxsigcachesize=5826: each cache''s epoch_size is 4,259 instead of 42,953,932 (0.0045% of 95,453,184 slots instead of 45%), so epoch_check scans all 95,453,184 slots about every 4,259 inserts and only about 8,518 entries stay in the non-discardable living/dying epochs instead of about 85.9 million. The 45% load contract at src/cuckoocache.h L189-196 is broken, and validation repeatedly re-verifies P-521 and SHRINCS results that the operator allocated gigabytes to cache. Consensus validity, cache soundness and termination are unchanged.'
assumptions:
- Target files are read at bitcoin-hashstone/bitcoin commit b469e9c9409301429f46a1fbeda005df702e7ca0; src/cuckoocache.h (blob 86a3fc55373e07dc28974c634f1d132919106b34), src/node/chainstatemanager_args.cpp (blob b44314908d86c1d2e5d65dc1dbdf4fbcfae4561d) and src/init.cpp (blob 6e9472e5b09b9400e1c393d8f4c6d4ddd3812fab) exist at that commit but are not among the pin's 93 listed paths, so they are cited in prose with blobs rather than in pins.
- src/cuckoocache.h at b469e9c9 differs from net-node d8b7845 only in the five-line copyright header (blob a0646075 vs 86a3fc55), so setup is line 346 there and 347 at PR7; src/node/chainstatemanager_args.cpp is byte-identical at both commits (blob b4431490). No SHRINCS fork change alters CuckooCache sizing.
- uint32_t is a 32-bit unsigned integer; in (45 * size) / 100, int 45 converts to unsigned int, so the product is reduced modulo 2^32 with defined unsigned behaviour, not undefined behaviour.
- For -maxsigcachesize=5826, src/node/chainstatemanager_args.cpp L75 computes size_t(std::max<int64_t>(5826, 0) * 1_MiB / 2) = 3,054,501,888 bytes per cache; 1_MiB is uint64_t (src/util/byte_units.h L26-29), so the intermediate does not overflow. src/validation.cpp L2030 and L2040 pass that budget to the signature cache and the equal script-execution cache budget to its CuckooCache.
- Severity covers cache efficiency and validation cost only; consensus validity, cache soundness and termination are unaffected.
evidence: 'All line numbers are at PIN-EXT-ext-hashstone-rest (bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0) unless noted; blobs recomputed with git hash-object.


  Pinned files: src/script/sigcache.h blob ffb13df3e43093859f67051fc9bbb22eed55452b, L48-53 (map_type = CuckooCache::cache<uint256, SignatureCacheHasher> at L48, setValid at L49, SignatureCache(size_t max_size_bytes) declared at L53); src/script/sigcache.cpp blob 97e351b85fd6b2c5f683f785d6c9e34c6cf34f75, L23-46 (constructor L43 calls setValid.setup_bytes(max_size_bytes), L44-45 logs approx_size_bytes >> 20 and num_elems); src/validation.cpp blob 616cda9f587e724789f6bfb419216575eb89798f, L2029-2043 (L2030 initialises m_signature_cache with signature_cache_bytes; L2040 calls m_script_execution_cache.setup_bytes(script_execution_cache_bytes)).


  Unpinned-path files at the same commit: src/cuckoocache.h blob 86a3fc55373e07dc28974c634f1d132919106b34, L169-197 (size uint32_t L170, epoch_size uint32_t L197; comment L189-196: epoch_size is 45% of size, three epochs, ~90% load), L288-320 (epoch_check scans i=0..size-1 at L297, and if epoch_unused_count >= epoch_size ages epochs and allow_erases the old epoch at L304-310, resetting epoch_heuristic_counter = epoch_size at L310; otherwise resets to max(1, max(epoch_size/16, epoch_size-epoch_unused_count)) at L318-319), L338-351 (setup: size = max<uint32_t>(2,new_size) L341; epoch_size = max(uint32_t{1}, (45 * size) / 100) L347; epoch_heuristic_counter = epoch_size L349), L366-375 (setup_bytes: requested_num_elems = min<size_t>(bytes / sizeof(Element), UINT32_MAX) L368-370, setup L372), L399-446 (insert calls epoch_check at L401 and places in collection_flags.bit_is_set slots at L416-421). src/node/chainstatemanager_args.cpp blob b44314908d86c1d2e5d65dc1dbdf4fbcfae4561d, L70-78 (GetIntArg
  L70; clamped_size_each = size_t(std::max<int64_t>(*max_size,0) * 1_MiB / 2) L75; assigns both cache budgets L76-77). src/init.cpp blob 6e9472e5b09b9400e1c393d8f4c6d4ddd3812fab, L685 registers -maxsigcachesize=<n> with ALLOW_ANY | DEBUG_ONLY. src/util/byte_units.h blob 27d13b08dd9b7ef82bd7e97d2a6ca7c4e97207a7, L26-29 (operator""_MiB returns uint64_t).


  Comparison: net-node d8b7845 src/cuckoocache.h blob a064607537cf07b1dbd44401833d63f2c67bea93 is identical except the copyright header (setup formula at L346); src/node/chainstatemanager_args.cpp is identical (blob b4431490); src/script/sigcache.cpp blob 6319a2b97e14b7704b5197384759b321e2e286c3 has the same setup_bytes call at L41.


  Arithmetic and kept script: ran python3 check_epoch.py in the work folder. It prints: 2^32 = 4,294,967,296; first wrapping size = 95,443,718 with 45*size mod 2^32 = 14; 95,443,718 * 32 bytes = 3,054,198,976 bytes = 2,912.711 MiB per cache; total = 5,825.422 MiB; first integer -maxsigcachesize that wraps = 5,826. At 5,824 MiB epoch_size = 42,939,187 and at 5,825 MiB epoch_size = 42,946,560 (both intended 45%, no wrap). At 5,826 MiB per-cache bytes = 3,054,501,888, size = 95,453,184, 45*size = 4,295,393,280, wrapped product = 425,984, epoch_size = 4,259 vs intended 42,953,932 (4.46187e-05 of size). At 5,827 MiB epoch_size = 11,632; at 6,000 MiB epoch_size = 1,287,127. At the first wrapping size 95,443,718, epoch_size = 1. Amortized epoch scan: 95,453,184 / 4,259 = 22,412.11 slot checks per insert (two scans when aging, L297 and L305-309); second epoch change (marking first-epoch entries discardable) = 2*4,259 = 8,518 inserts vs 2*42,953,932 = 85,907,864 intended.


  No compilation was needed: the claim is arithmetic on the pinned source''s uint32_t formula, and the Python script reproduces it exactly.'
finder_confidence: 0.95
prior_art: 'Required records on the target: GRV-155397 (hashstone PR 7 sigcache) checks ComputeEntryShrincs key framing and found no ambiguity; FND-189921 (hashstone PR 7 sigcache) records the P-521 caching override asserting malformed lengths where the base verifier returns false. Neither concerns the constructor''s CuckooCache epoch sizing. On the wrap itself, GRV-005712 (R1 net-node, src/cuckoocache.h L346 blob a0646075) noted in ''What this does not establish'' that 45 * size is 32-bit, wraps from about 95.4 million slots (-maxsigcachesize 5,826 MiB or more), ''only shrinks epoch_size, which stays at least 1'', and dismissed it as not a P2MR issue; GRV-109253 (R4 net-node) noted the same uint32 wrap as out of P2MR scope while observing std::max preserves epoch_size >= 1, termination, soundness and fixed allocation; GRV-147489 (R4 net-node) raised the exact question as its first follow-up, solved the threshold (95,443,718 slots yields 14 so epoch_size = 1, with epoch_check L287-319 O(size)
  on nearly every insert), and left it as an open performance/documentation question. This check answers that follow-up on COD-hashstone-pr7-sigcache at PR7 b469e9c9: it verifies the pinned call path, confirms the wrap is reached at -maxsigcachesize=5826 (each cache 95,453,184 slots), quantifies epoch_size 4,259 vs 42,953,932 (0.0045%), and shows the consequence for the 45% load contract and epoch scan cost, so it reports a low implementation defect instead of treating the behaviour as harmless or out of scope. GRV-105188 covers the linear capacity curve and stale power-of-two comment, not epoch_size overflow.'
pins:
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/sigcache.h
  blob: ffb13df3e43093859f67051fc9bbb22eed55452b
  lines: 48-53
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/sigcache.h#L48-L53
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/sigcache.cpp
  blob: 97e351b85fd6b2c5f683f785d6c9e34c6cf34f75
  lines: 23-46
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/sigcache.cpp#L23-L46
- pin: PIN-EXT-ext-hashstone-rest
  path: src/validation.cpp
  blob: 616cda9f587e724789f6bfb419216575eb89798f
  lines: 2029-2043
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/validation.cpp#L2029-L2043
links:
- type: about
  target: COD-hashstone-pr7-sigcache
- type: cites
  target: GRV-005712
- type: cites
  target: GRV-147489
- type: cites
  target: GRV-109253
- type: cites
  target: GRV-155397
- type: cites
  target: FND-189921
- type: cites
  target: GRV-105188
---

# Cuckoo epoch size wraps above 95,443,718 slots and ages entries early

## What the text says

The signature cache passes its byte budget to CuckooCache::setup_bytes in src/script/sigcache.cpp, lines 43-45. setup_bytes converts bytes to slots and calls setup in src/cuckoocache.h, lines 338-351. A comment at lines 189-196 sets epoch_size to 45% of size for about 90% load across three epochs; line 347 computes epoch_size = max(1, (45 * size) / 100) in uint32_t.

## The issue

This is an implementation defect in the Cuckoo cache used by the signature cache, not a rule of the signature scheme. The product 45 * size is 32-bit unsigned arithmetic. At 95,443,718 slots it first wraps modulo 2^32 to 14, so epoch_size becomes 1. At -maxsigcachesize=5826, each cache gets 95,453,184 slots; the wrapped product is 425,984, giving epoch_size 4,259 instead of 42,953,932, or 0.0045% of the table instead of 45%.

## Does it matter

An operator who sets -maxsigcachesize=5826 or more gets a multi-gigabyte cache with an epoch size thousands of times smaller than the stated 45%. The epoch scan walks all 95,453,184 slots roughly every 4,259 insertions instead of 42,953,932, and entries two epochs old become discardable after about 8,518 insertions instead of about 85,907,864. Cached P-521 and SHRINCS results lose the intended working set and are re-verified much sooner. Consensus validity and cache soundness are unchanged; the cost is wasted memory and re-verification.

## What would fix it

Compute the product in 64-bit before dividing by 100, or cap the requested slot count below 95,443,718, so epoch_size stays 45% of size. Add a unit check at the 95,443,718-slot boundary.

## Words I introduce

wrap: the 32-bit unsigned product exceeds 2^32 - 1 and is reduced modulo 2^32.

# LSE-314533 — ASK-021962 working notes

## Outcome

**finding** on `COD-hashstone-pr7-sigcache`, severity **low**, finding type `impl-bug`.

The lead's premise holds: `SignatureCache(size_t max_size_bytes)` passes its byte budget
through `CuckooCache::setup_bytes` to `CuckooCache::setup`, whose
`epoch_size = std::max(uint32_t{1}, (45 * size) / 100)`
does a 32-bit unsigned multiplication. The product first wraps at `size = 95,443,718` slots
(epoch_size becomes 1). Via `-maxsigcachesize`, the first integer setting that reaches the
wrapped range is 5826 MiB total, i.e. 2913 MiB per cache. At 5826 the size is 95,453,184 and
epoch_size is 4,259 instead of the intended 42,953,932 (0.00446% of the table instead of 45%).
The 45% load contract in `src/cuckoocache.h` L189-196 is broken, and the tiny epoch size causes
full-table `epoch_check` scans roughly every 4,259 insertions instead of every 42.95 million, and
marks entries discardable after two epochs (~8,518 insertions instead of ~85.9 million).
This is a real performance/cache-effectiveness defect, not a consensus or soundness defect.

Why this is a `finding` rather than `already-reported`: earlier records noticed the wrap but
either dismissed it as out of scope / harmless (`GRV-005712`, `GRV-109253`) or opened it as an
unanswered follow-up (`GRV-147489`). The prompt expressly says a null result that concedes the
behaviour and calls it harmless has not answered the lead; the answer is to judge from the
pinned text and file a finding if one would report it. The 45% contract and the scan/aging
consequence make this more than a wording or coverage nit, so it is filed as a low defect with
`GRV-005712`, `GRV-147489`, and `GRV-109253` named in `prior`/`prior_art`.

## Pinned source locations and blobs

Target commit `PIN-EXT-ext-hashstone-rest`:
`bitcoin-hashstone/bitcoin` at `b469e9c9409301429f46a1fbeda005df702e7ca0`.

Pinned paths (allowed in `pins`):

| path | blob | lines used |
|---|---|---|
| `src/script/sigcache.h` | `ffb13df3e43093859f67051fc9bbb22eed55452b` | L48-53 (`map_type`, `setValid`, constructor declaration at L53) |
| `src/script/sigcache.cpp` | `97e351b85fd6b2c5f683f785d6c9e34c6cf34f75` | L23-46 (constructor; `setValid.setup_bytes(max_size_bytes)` at L43) |
| `src/validation.cpp` | `616cda9f587e724789f6bfb419216575eb89798f` | L2029-2043 (`m_signature_cache{signature_cache_bytes}` L2030; script cache `setup_bytes` L2040) |

Supporting files at the same commit, outside the pin's 93-path list (cited in prose with blobs,
not in `pins`):

| path | blob | lines used |
|---|---|---|
| `src/cuckoocache.h` | `86a3fc55373e07dc28974c634f1d132919106b34` | L169-197 (comment L189-196 says 45%, ~90% load); L288-320 (`epoch_check`); L338-351 (`setup`, formula L347); L366-375 (`setup_bytes`); L399-446 (`insert`) |
| `src/node/chainstatemanager_args.cpp` | `b44314908d86c1d2e5d65dc1dbdf4fbcfae4561d` | L70-78 (`-maxsigcachesize`, split at L75) |
| `src/init.cpp` | `6e9472e5b09b9400e1c393d8f4c6d4ddd3812fab` | L685 (registration of `-maxsigcachesize=<n>`) |
| `src/util/byte_units.h` | `27d13b08dd9b7ef82bd7e97d2a6ca7c4e97207a7` | L26-29 (`operator""_MiB` returns `uint64_t`) |

Comparison at net-node `d8b78453361927175ce9c3c4465bd9294659f26a`:
`src/cuckoocache.h` blob `a064607537cf07b1dbd44401833d63f2c67bea93` differs only in the
five-line copyright header (formula at L346 there, L347 at PR7);
`src/node/chainstatemanager_args.cpp` is byte-identical (`b4431490`);
`src/script/sigcache.cpp` blob `6319a2b97e14b7704b5197384759b321e2e286c3` has the same
`setup_bytes` call at L41. No SHRINCS fork change modifies CuckooCache sizing.

## Exact arithmetic (recomputed with kept script `check_epoch.py`)

`CuckooCache::setup_bytes` does `requested_num_elems = min(bytes / 32, UINT32_MAX)` and `setup`
does `size = max<uint32_t>(2, new_size)`; then L347 computes
`epoch_size = max(uint32_t{1}, (45 * size) / 100)`, with `size` of type `uint32_t` and `45`
converted to unsigned int, so the multiplication wraps modulo 2^32.

- `2^32 = 4,294,967,296`.
- First wrapping `size = ceil(2^32/45) = 95,443,718`; `45 * 95,443,718 = 4,294,967,310`,
  remainder 14, so `epoch_size = max(1, 14/100) = 1`.
- Per-cache bytes at that size: `95,443,718 * 32 = 3,054,198,976` bytes
  (`2,912.7111206 MiB`). Total `-maxsigcachesize` equivalent: `5,825.422241 MiB`.
- First integer `-maxsigcachesize` that reaches the wrapping size: **5826** (at 5825 each cache
  has 3,053,977,600 bytes = 95,436,800 slots, no wrap; at 5826 each has 3,054,501,888 bytes =
  95,453,184 slots).
- At `-maxsigcachesize=5826`: `45 * 95,453,184 = 4,295,393,280`; wrapped product
  `4,295,393,280 - 4,294,967,296 = 425,984`; `epoch_size = 4,259`.
  Intended 64-bit value is `floor(45 * 95,453,184 / 100) = 42,953,932`.
  Ratio `4,259 / 95,453,184 = 4.46187e-05` (0.00446187% of slots vs 45%).
- At 5827 MiB: `epoch_size = 11,632`; at 6000 MiB: `epoch_size = 1,287,127`.
- At `size = 95,443,718` threshold: `epoch_size = 1`.

Consequence of the tiny epoch size:
- `epoch_check` L297 counts `i = 0..size-1`; every `epoch_size` inserts the heuristic reaches 0
  and runs a full pass over 95,453,184 slots (L305-309 runs a second pass when aging). Amortized
  one-pass cost: `95,453,184 / 4,259 = 22,412` slot checks per insertion (twice that on the
  aging pass).
- On aging, false (old) entries get `allow_erase` (L304-310). First-epoch entries can be marked
  discardable after two epoch changes: about `2 * 4,259 = 8,518` insertions instead of
  `2 * 42,953,932 = 85,907,864` insertions under the intended 45% epoch size.
- The intended 90% load / three-epoch behavior (L189-196) does not hold; only about 8.5k entries
  remain in the non-discardable living/dying epochs, so cached P-521 and SHRINCS verification
  results are re-verified much sooner for an operator who paid for a multi-GiB cache.

The script `check_epoch.py` in this work folder asserts the 5826 values and prints the threshold,
boundary cases, and scan/aging arithmetic. It loads no contributor code. No compilation was
performed because the claim is arithmetic on the pinned expression and the script reproduces
the exact `uint32_t` result; no compiled behaviour is claimed.

## Prior records checked

- `GRV-155397` (required target record, `COD-hashstone-pr7-sigcache`): checks `ComputeEntryShrincs`
  framing/no ambiguity in PR7; different issue from epoch sizing.
- `FND-189921` (required target record, `COD-hashstone-pr7-sigcache`): P-521 caching override
  assert on wrong lengths; different issue.
- `GRV-005712` (R1 net-node): small-cache floor; in "What this does not establish" explicitly
  says `45 * size` is 32-bit, wraps from ~95.4 million slots / `-maxsigcachesize` 5,826 MiB or
  more, "only shrinks epoch_size, which stays at least 1", and calls it not a P2MR issue.
  It did not analyze the performance consequence; that note is what this record answers.
- `GRV-147489` (R4 net-node): follow-up 1 asks exactly whether the uint32 wrap is tested/guarded
  and states the threshold (size 95,443,718 yields 14 => epoch_size 1; `epoch_check` O(size)
  nearly every insert), leaving it open as a performance/documentation question. This record
  confirms and quantifies it as a low defect on the hashstone PR7 target.
- `GRV-109253` (R4 net-node): notes the wrap as out of P2MR scope and that termination/soundness/
  allocation are preserved; does not quantify epoch size/scan cost.
- `GRV-105188` (R4 net-node): capacity is linear `floor(bytes/32)` with floor 2, and notes a
  stale power-of-two comment; does not cover epoch overflow.

Other records read are listed in `answer.json` `records_read` (context records and graveyard
records opened while checking for duplicates; titles/context lists also checked).

## What was not done / limits

- No network use, no git writes, no source edits outside work folder; all reads were from the
  pinned checkouts under `/data/pins`.
- No daemon/regtest run or compilation: the question is a static arithmetic/property check and
  the lead does not ask for measured verification timing. The consequence (scan count, aging
  interval) follows directly from `epoch_check` and `insert` source lines.
- `src/cuckoocache.h`, `chainstatemanager_args.cpp`, `init.cpp`, `byte_units.h` are at the
  pinned commit but not among the 93 paths listed under the pin, so they are cited with blob
  hashes in prose and excluded from `pins`, as earlier records did.


## Script check_epoch.py

```python
#!/usr/bin/env python3
"""Recompute the CuckooCache epoch_size 32-bit overflow boundary.

Read-only arithmetic on src/cuckoocache.h at bitcoin-hashstone/bitcoin
b469e9c9409301429f46a1fbeda005df702e7ca0. No contributor code executed.
"""
M = 1 << 32

def setup_params(total_mib):
    per_cache_bytes = (total_mib * (1 << 20)) // 2
    requested = min(per_cache_bytes // 32, M - 1)
    size = max(2, requested)
    product = (45 * size) & (M - 1)          # uint32_t wrap
    epoch_size = max(1, product // 100)
    return per_cache_bytes, size, product, epoch_size

threshold_slots = (M + 44) // 45            # first size where 45*size >= 2^32
print("2^32 =", M)
print("first wrapping size =", threshold_slots, "45*size mod 2^32 =", (45*threshold_slots) & (M-1))
print("bytes per cache at threshold =", threshold_slots * 32)
print("MiB per cache at threshold =", threshold_slots * 32 / (1 << 20))
print("total MiB at threshold =", threshold_slots * 64 / (1 << 20))
for n in [32, 5824, 5825, 5826, 5827, 6000]:
    b, size, prod, es = setup_params(n)
    intended = (45 * size) // 100
    print(f"maxsigcachesize={n:5d} MiB  per_cache={b:10d}B  size={size:9d}  "
          f"prod32={prod:10d}  epoch_size={es:9d}  intended={intended:10d}  ratio={es/size:.6g}")
# Find the first integer -maxsigcachesize that overflows.
n = 1
while setup_params(n)[1] < threshold_slots:
    n += 1
print("first integer -maxsigcachesize that wraps =", n)
assert setup_params(5826) == (3054501888, 95453184, 425984, 4259)
assert n == 5826
# scan cost and aging times for 5826
b, size, prod, es = setup_params(5826)
print("epoch scan interval (inserts) =", es)
print("slots visited per insert amortized =", size / es)
print("inserts to second epoch change (marked discardable) =", 2 * es)
print("intended inserts to second epoch change =", 2 * ((45 * size) // 100))
```
