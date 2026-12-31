---
id: FND-270997
type: finding
title: feature_p2mr.py never checks the node-reported vsize or weight of large-witness P2MR spends
summary: At d8b78453 the two testmempoolaccept results (L527, L634) are read only for allowed; the only weight expression (L530) logs the local tx.get_weight sum without asserting it; there is no getmempoolentry call. No expected vsize or weight exists.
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
task: TASK-979113
lease: LSE-312838
finding_type: vector-gap
claim: 'At PIN-R4-net-node d8b784533619, test/functional/feature_p2mr.py does not compare any node-reported vsize or weight against an expected value: the only two testmempoolaccept results (L527 and L634) read only allowed, and the only weight expression (L530) logs a local sum of tx.get_weight() without asserting it. No getmempoolentry call exists in the file, so a wrong witness scale or vsize rounding for P2MR transactions with large witnesses would pass the test.'
targets:
- COD-net-node-p2mr-func-harness
claimed_severity: informational
assumptions:
- The pinned tests that exercise P2MR spends are feature_p2mr.py, src/test/p2mr_tests.cpp, and the P2MR mentions in src/test/transaction_tests.cpp; other functional tests outside sources.txt were not read.
- BIP 141 weight is 4 times the stripped transaction size plus 1 per witness byte (equivalently stripped bytes count 3 extra weight units), and virtual size is ceil(weight / 4); witness version 2 uses the standard weight because bip-XXXX.md L228-230 defines no separate P2MR discount.
- tx.get_weight() at feature_p2mr.py L530 is a method on the local test-framework transaction object, not a value returned by the node.
- Static reading of the pinned files and grep only; nothing was built or run.
evidence: 'All lines at PIN-R4-net-node shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a. Blobs checked with git hash-object: test/functional/feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882; src/rpc/mempool.cpp ab6ba0912ef9059d53d611a666fc209027b283ab; src/policy/policy.cpp 5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1; src/test/p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5; src/test/transaction_tests.cpp 95c09c65e77876e811fead8877e0f140eeaaa24d. PIN-R4-bip bip-XXXX.md blob 1269d9fabe800d835f1cec0a09066c6c3a4cb763. Grep of feature_p2mr.py for vsize|weight|getmempoolentry|testmempoolaccept|getrawmempool|getmempool returns only: L498 getrawmempool (empty list), L527 assert_equal(node.testmempoolaccept([tx_hex])[0]["allowed"], True), L529 getrawmempool (empty list), L530 log.info(f"Mine the {len(valid)} valid spends, {sum(tx.get_weight() for tx in valid)} weight units"), L603 and L619 getrawmempool (txid lists), L634 assert_equal(node.testmempoolaccept([later.serialize().hex()])[0]["allowed"],
  True). There is no getmempoolentry call and no vsize or expected-weight literal in feature_p2mr.py. Grep of src/test/p2mr_tests.cpp for vsize|weight|GetTransactionWeight|GetVirtual|testmempoolaccept|getmempool is empty. Grep of src/test/transaction_tests.cpp finds GetTransactionWeight only at L932 and L937 on a transaction whose inputs are empty scriptSig and no witness (comments L923-928 give 2438*41 base bytes = 400000 weight units), and its only P2MR mention at L1375-1379 is a Solver output-type check. src/rpc/mempool.cpp L346-350 documents testmempoolaccept vsize_bip141 as the BIP 141 virtual transaction size (witness data discounted), L349-350 vsize_bip141 and weight; L441-443 fills vsize_adjusted, vsize and vsize_bip141; L492-497 documents getmempoolentry vsize, vsize_bip141, vsize_adjusted and weight; L580-583 fills them. src/policy/policy.cpp L412-424 defines GetSigOpsAdjustedWeight and GetVirtualTransactionSize over GetTransactionWeight(tx) and WITNESS_SCALE_FACTOR. bip-XXXX.md
  L228-230 states that room for a witness discount exists but “This specification does not define such a discount.”'
finder_confidence: 0.92
prior_art: GRV-114625 covers feature_p2mr.py L500-530's use of testmempoolaccept for valid cases and check_invalid's exact error matching, but it does not examine the vsize or weight fields of the RPC result; this check shows the result dict is read only for allowed and no expected weight is asserted. GRV-121351 covers the same test_cases loop and the tripwire reorg at L628-638, but not weight or vsize assertions. GRV-167742 (a null result on a two-leaf 803/6,032 WU arithmetic question) noted in passing that feature_p2mr.py L530 logs a summed local get_weight() without an assertion and that no pinned test asserts any weight, and called the gap harmless; this finding names the node-reported testmempoolaccept and getmempoolentry weight/vsize fields that are never read, distinguishes the local log from a node-reported value, and records the missing assertion as a test-coverage defect. Already-known records on other checks of the same harness (FND-175607, FND-177662, GRV-122301, GRV-131848)
  do not cover RPC-reported weight or virtual size.
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 500-534
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L500-L534
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 626-635
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L626-L635
- pin: PIN-R4-net-node
  path: src/rpc/mempool.cpp
  blob: ab6ba0912ef9059d53d611a666fc209027b283ab
  lines: 346-350
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/rpc/mempool.cpp#L346-L350
- pin: PIN-R4-net-node
  path: src/rpc/mempool.cpp
  blob: ab6ba0912ef9059d53d611a666fc209027b283ab
  lines: 440-452
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/rpc/mempool.cpp#L440-L452
- pin: PIN-R4-net-node
  path: src/rpc/mempool.cpp
  blob: ab6ba0912ef9059d53d611a666fc209027b283ab
  lines: 492-497
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/rpc/mempool.cpp#L492-L497
- pin: PIN-R4-net-node
  path: src/rpc/mempool.cpp
  blob: ab6ba0912ef9059d53d611a666fc209027b283ab
  lines: 580-583
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/rpc/mempool.cpp#L580-L583
- pin: PIN-R4-net-node
  path: src/policy/policy.cpp
  blob: 5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1
  lines: 412-424
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/policy/policy.cpp#L412-L424
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 61-215
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L61-L215
- pin: PIN-R4-net-node
  path: src/test/transaction_tests.cpp
  blob: 95c09c65e77876e811fead8877e0f140eeaaa24d
  lines: 923-937
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/transaction_tests.cpp#L923-L937
- pin: PIN-R4-net-node
  path: src/test/transaction_tests.cpp
  blob: 95c09c65e77876e811fead8877e0f140eeaaa24d
  lines: 1375-1379
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/transaction_tests.cpp#L1375-L1379
- pin: PIN-R4-bip
  path: bip-XXXX.md
  blob: 1269d9fabe800d835f1cec0a09066c6c3a4cb763
  lines: 228-230
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L228-L230
links:
- type: about
  target: COD-net-node-p2mr-func-harness
- type: cites
  target: GRV-114625
- type: cites
  target: GRV-121351
- type: cites
  target: GRV-167742
- type: cites
  target: FND-175607
- type: cites
  target: FND-177662
- type: cites
  target: GRV-122301
- type: cites
  target: GRV-131848
---

# feature_p2mr.py never checks the node-reported vsize or weight of large-witness P2MR spends

## What the text says

The node reports virtual transaction size and weight through testmempoolaccept and getmempoolentry. src/rpc/mempool.cpp, lines 346-350 and 492-497 define vsize_bip141 as the BIP 141 virtual transaction size, where witness bytes count one weight unit each and non-witness bytes four, and weight as the BIP 141 transaction weight. bip-XXXX.md, lines 228-230, says no separate witness discount is defined for these signatures.

## The issue

This concerns the node's functional test, not the signature scheme. feature_p2mr.py never reads these fields. Its two testmempoolaccept calls, lines 527 and 634, read only the allowed field. Its only weight expression, line 530, logs the sum of the local test transaction objects' get_weight values and asserts nothing; it does not use a node-reported value. It has no getmempoolentry call and no expected weight or vsize value.

## Does it matter

A transaction with a 5,778-byte SHRINCS signature or another P2MR witness can be accepted even if the node counts its witness bytes at the wrong scale or rounds vsize wrongly, because the fixed 20,000-satoshi fee stays above the relay floor and below the maximum fee rate. Fee estimation and relay decisions would then use the wrong size. Current code is correct.

## What would fix it

Add assertions in feature_p2mr.py that compare testmempoolaccept and, after admission, getmempoolentry weight and vsize_bip141 for several witness sizes (a 132-byte P-521 signature, a stateful SHRINCS signature and the 5,778-byte stateless signature) with values computed as four times the non-witness bytes plus one per witness byte, rounded up to virtual size. Keep the transactions below the standard weight limit.

## Words I introduce

None.

# LSE-312838 — TASK-979113 / ASK-021723

## Question

At baseline R4, `PIN-R4-net-node` (`shrincsnet/bitcoin-dev` at `d8b78453`), does
`test/functional/feature_p2mr.py` check the vsize or weight the node reports for
P2MR spends with large witnesses? Specifically, does any case compare
`testmempoolaccept` or `getmempoolentry` `vsize` and `weight` against an expected
weight, with witness bytes counted at one weight unit each?

## Answer

No. There is no such comparison in `feature_p2mr.py`; this is a missing test
assertion, filed as an informational `vector-gap` finding.

## Pinned files checked (blobs via `git hash-object`)

| Pin | Path | Blob |
|---|---|---|
| PIN-R4-net-node | `test/functional/feature_p2mr.py` | `3e9387acd9aec9119c7053ecd25b466d0b985882` |
| PIN-R4-net-node | `src/rpc/mempool.cpp` | `ab6ba0912ef9059d53d611a666fc209027b283ab` |
| PIN-R4-net-node | `src/policy/policy.cpp` | `5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1` |
| PIN-R4-net-node | `src/test/p2mr_tests.cpp` | `ca0e2ed550a0428f227bc8214aacd1a8085b41d5` |
| PIN-R4-net-node | `src/test/transaction_tests.cpp` | `95c09c65e77876e811fead8877e0f140eeaaa24d` |
| PIN-R4-bip | `bip-XXXX.md` | `1269d9fabe800d835f1cec0a09066c6c3a4cb763` |

## Evidence from the pinned files

### `feature_p2mr.py`

Grep for `vsize|weight|getmempoolentry|testmempoolaccept|getrawmempool|getmempool`
gives only:

- L498 `assert_equal(node.getrawmempool(), [])` (empty list)
- L527 `assert_equal(node.testmempoolaccept([tx_hex])[0]["allowed"], True)`
- L529 `assert_equal(node.getrawmempool(), [])`
- L530 `self.log.info(f"Mine the {len(valid)} valid spends, {sum(tx.get_weight() for tx in valid)} weight units")`
- L603 `assert_equal(node.getrawmempool(), [in_mempool_pqc.txid_hex])`
- L619 `assert_equal(node.getrawmempool(), [])`
- L634 `assert_equal(node.testmempoolaccept([later.serialize().hex()])[0]["allowed"], True)`

Therefore:

1. Both `testmempoolaccept` results (L527 and L634) read only the `allowed`
   field. Neither reads `vsize`, `vsize_bip141`, `vsize_adjusted`, `weight`, or
   fee fields.
2. L530 `tx.get_weight()` is called on each local transaction object in
   `valid`; it is a test-framework transaction method, not a node RPC result.
   The value is only logged and is never compared or asserted.
3. There is no `getmempoolentry` call anywhere in the file. `getrawmempool` is
   used only to compare lists of txids.
4. There is no expected weight or vsize literal in the file. The `spend()` helper
   builds one input and one output for each case; witnesses range from the
   P-521 signature to the 5,778-byte stateless SHRINCS signature, but none of
   their sizes is asserted against the node's reported values.

### `src/rpc/mempool.cpp`

- L346-350 `testmempoolaccept` result schema: `vsize_adjusted` (max of
  sigop-adjusted size and virtual transaction size), deprecated `vsize`,
  `vsize_bip141` ("Virtual transaction size as defined in BIP 141. This is
  different from actual serialized size for witness transactions as witness data
  is discounted"), `fees`.
- L441-443 fills `vsize_adjusted`, `vsize`, and `vsize_bip141` with
  `GetVirtualTransactionSize(*tx)`.
- L492-497 `getmempoolentry` result schema has `vsize`, `vsize_bip141`,
  `vsize_adjusted`, and `weight` ("transaction weight as defined in BIP 141").
- L580-583 fills `vsize_adjusted`, `vsize`, `vsize_bip141`, and `weight`.

### `src/policy/policy.cpp`

- L412-415 `GetSigOpsAdjustedWeight(weight, sigop_cost, bytes_per_sigop)` =
  `max(weight, sigop_cost * bytes_per_sigop)`.
- L417-420 `GetVirtualTransactionSize(nWeight, ...)` =
  `(GetSigOpsAdjustedWeight(...) + WITNESS_SCALE_FACTOR - 1) / WITNESS_SCALE_FACTOR`.
- L422-424 `GetVirtualTransactionSize(const CTransaction& tx, ...)` calls
  `GetTransactionWeight(tx)`.

### `bip-XXXX.md`

L228-230 discusses room for a witness discount to partly compensate for larger
signature sizes, then says: "This specification does not define such a
discount." Thus the expected weight is the standard BIP 141 weight: non-witness
bytes at 4 weight units, witness bytes at 1 weight unit each, virtual size
`ceil(weight / 4)`.

### Other pinned tests

- `src/test/p2mr_tests.cpp`: grep for `vsize|weight|GetTransactionWeight|GetVirtual|testmempoolaccept|getmempool` returns no matches. Its checks are script results, Solver/address, hybrid vectors, signature cache, Tripwire, and ECC leaf allowance.
- `src/test/transaction_tests.cpp`: `GetTransactionWeight` appears only at
  L932 and L937, on a transaction whose inputs have empty `scriptSig` and no
  witness (L923-928: 2438 inputs * 41 bytes = 99958 base bytes, plus 1 output of
  30 bytes, header 12 bytes, total 400000 weight units). P2MR appears only in a
  `Solver` output-type check at L1375-1379. Thus the pinned non-P2MR weight
  assertion uses no witness bytes and does not pin the witness scale.

## Why the gap matters

The node's current code uses the shared `GetTransactionWeight` path and is
correct, so this is not a runtime divergence. But a wrong witness scale for
witness v2 spends (for example counting witness bytes at 4 weight units instead
of 1, or a vsize rounding error) would not be caught by `feature_p2mr.py`:

- All valid spends are accepted by `testmempoolaccept` regardless of the
  returned vsize/weight, because only `allowed` is asserted.
- With a 20,000-sat fee and one input/one output, even a 4x weight error keeps
  the stateless 5,778-byte-witness spend below the 400,000 weight limit and
  above the relay fee floor; the default `testmempoolaccept` maxfeerate limit is
  also far above the resulting fee rate.
- The only weight value in the file is the local test transaction's
  `get_weight()` logged at L530, which does not depend on the node's reported
  weight and is not asserted.

This is the two-question sizing for a missing-assertion finding:

1. **What requires the behaviour?** `bip-XXXX.md` L228-230 says no separate
   P2MR witness discount is defined; the node RPC schema in
   `src/rpc/mempool.cpp` L346-350 and L492-497 promises BIP 141 virtual size
   and transaction weight fields, and `src/policy/policy.cpp` L412-424 computes
   them from `GetTransactionWeight` and `WITNESS_SCALE_FACTOR`. No pinned text
   requires `feature_p2mr.py` itself to assert them; the gap is a missing test
   assertion.
2. **Which existing test misses it?** `feature_p2mr.py` L527 and L634 assert
   only `allowed`; L530 only logs a local summed weight. `p2mr_tests.cpp` has no
   weight check; `transaction_tests.cpp` L932/L937 checks `GetTransactionWeight`
   only on a no-witness transaction. Among the pinned tests, none compares the
   node-reported vsize or weight of a P2MR spend with a large witness against an
   expected value.

## Prior records

- **GRV-114625** (required prior): establishes that `feature_p2mr.py` L500-530
  uses `testmempoolaccept` for valid cases and that `check_invalid` matches exact
  RPC codes and error strings. It does not inspect the `vsize` or `weight`
  fields of the result; this check shows only `allowed` is read and no expected
  weight is asserted.
- **GRV-121351** (required prior): covers the `test_cases` loop and the
  tripwire reorg (L628-638), including the reorg's `testmempoolaccept` at L634,
  but not weight or vsize fields.
- **GRV-167742**: null result on 803/6,032 WU arithmetic; noted in passing that
  `feature_p2mr.py` L530 logs a summed local `get_weight()` and that no pinned
  test asserts any weight, and judged the gap harmless. This finding names the
  specific node-reported `testmempoolaccept`/`getmempoolentry` fields never
  read and records the missing assertion as a test-coverage defect.
- Other known records on this harness (FND-175607, FND-177662, GRV-122301,
  GRV-131848) address different checks (conditional P-521 key branch, flip
  cases, block delivery) and are not duplicated here.

## Sizing

- **Type:** `vector-gap` (missing test assertion).
- **Severity:** informational — no runtime defect; the current code computes
  weight correctly via the shared path.
- **Method:** static reading and grep of the pinned files only; nothing built or
  run.

## Follow-ups

None.
