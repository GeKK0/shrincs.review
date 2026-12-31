---
id: FND-340481
type: finding
title: No test signs a depth-zero tree; a signing refusal passes all eight integration tests
summary: properties.rs includes depth-zero structures but signs none (capacity 0), and no other test signs one; adding an InvalidFxmssStructure guard in sign_with_limit passes all six property tests and both vector tests while depth-zero signing changes from a 5777-byte stateless signature to an error.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-30'
updated: '2026-12-30'
license: MIT
baseline: R4
task: TASK-1000327
lease: LSE-390511
finding_type: vector-gap
claim: At PIN-R4-net-wallet (shrincsnet/bdk-dev 88a2202a87c4cce92db474c5c0c4997ada2d4cab), no crate test invokes sign or sign_with_limit on a depth-zero Structure. properties.rs round_trip_all_counters lists unbalanced(0) and balanced(0) at lines 56 and 59, but Structure::capacity returns Some(0) at lib.rs lines 203-205, so its signing loop at lines 70-93 runs zero times; lines 94-99 only assert leaf_position(0) is None and signature_size(Some(0)) equals 5777, and no other pinned test signs a depth-zero key. At this commit lib.rs lines 140 and 537-540 state that a depth-zero key signs only on the stateless path and that opt_rand optionally hedges it; the stateless branch at lines 579-595 passes opt_rand to stateless::slh_dsa_sign, and stateless.rs line 240 substitutes pk_seed when opt_rand is None, producing a 5777-byte signature whose first byte is 255. Adding an early depth-zero refusal in sign_with_limit after structure is read leaves all six tests in properties.rs and both tests in upstream_vectors.rs
  passing, while the added depth-zero test fails with Error::InvalidFxmssStructure and the documented 5777-byte stateless output disappears.
targets:
- COD-net-wallet-message-hashes
claimed_severity: informational
assumptions:
- All source and blob checks use PIN-R4-net-wallet at shrincsnet/bdk-dev 88a2202a87c4cce92db474c5c0c4997ada2d4cab, with BIP text and reference checked from PIN-R4-bip at SHRINCS/bips 7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de; the crate follows the older ab78e53 window and accepts depth-zero structures, a divergence already recorded by FND-001047.
- This finding is about test coverage of the crate's own documented depth-zero behavior, not a claim that accepting depth-zero is conformant with the R4 specification, which requires Err(InvalidFxmssStructure) at key generation and signing.
- Mutation tests ran on a copy under repro/crate; the pinned tree at /data/pins was never modified.
- Because no Cargo registry cache was available offline, the copy used a local bitcoin_hashes 0.14.0 path dependency implementing standard SHA-256; its outputs match the pinned upstream vector fingerprints, so hashing is not a simplified stand-in.
- The eight integration tests are the six in properties.rs and the two in upstream_vectors.rs; the crate has zero lib unit tests. The single README doctest could not execute because the environment's tempdir is mounted noexec, so no doctest result is claimed.
evidence: 'Pinned files read and blob hashes recomputed with git hash-object: PIN-R4-net-wallet crates/shrincs/src/lib.rs blob c5267090cc03f4cbd3c64c1db4fcd3c5fb138258 (L140 doc; L202-211 capacity returns Some(0) at depth 0; L223-249 leaf_position depth guard returning None at L228-230; L251-261 signature_size; L535-595 sign contract and stateless branch; L579-595 passes opt_rand to stateless::slh_dsa_sign and pushes FXMSS_HEIGHT 255); stateless.rs blob 54200a8982b0dfc4144072e2091a06c1ded0d79d (L236-246; L240 opt_rand.unwrap_or(h.pk_seed()), L241 prf_msg_sl); hash.rs blob 12023b83558dad81d2de04f46b3ab829cfb35bd2 (L239-252 deterministic HMAC-SHA256 prf_msg_sl over opt_rand followed by parts); properties.rs blob 1aa0c404bb13eb8275ace2b882eb8fafeabcef1a (L20-32 capacities; L53-101 round_trip_all_counters; L103-131 stateless_round_trip_and_binding); upstream_vectors.rs blob 18214c4b60d3ba4dc7bd3828e59f9485129aad6c (L73-114; inputs at L78-83 are UXMSS_6 and BXMSS_5 with no depth-zero row). R4
  contrast verified from PIN-R4-bip bip-XXXX.md blob 1269d9fabe800d835f1cec0a09066c6c3a4cb763 L2313-2316 and L3199-3203, and bip-XXXX/impl/shrincs.py blob 414ed01cf03ab909cc4c3e1e248b890a33d9b04b L1713-1718 and L1844-1857. Requirement for the untested behavior: lib.rs L140 states ''A tree of depth zero has no usable stateful leaf: such a key signs only on the stateless path''; L537-540 states the stateless path applies when no counter selects a leaf and ''opt_rand optionally hedges the stateless path with fresh randomness''; L223-225 states a counter whose leaf_position is None falls back to the stateless path. Existing tests that miss the case: properties.rs L56 and L59 place unbalanced(0) and balanced(0) in round_trip_all_counters, but capacity is 0 (lib.rs L203-205) so the signing loop at properties.rs L70-93 executes zero times; L94-99 checks leaf_position(capacity)==None and signature_size(Some(capacity))==5777 without calling sign; stateless_round_trip_and_binding uses only unbalanced(2),
  signs None with None or Some(7) and Some(3) with None (L107-114), and never signs a depth-zero key or combines a supplied counter with Some(opt_rand); context_and_limits uses unbalanced(1) (L134-143); upstream_vectors keygen inputs L41-48 are depths 5..255 and sign inputs L78-83 have no depth-zero row. A grep of crates/shrincs/tests, crates/shrincs/src, src, tests and examples found no other sign or sign_with_limit call on a depth-zero key. Plausible wrong version checked: in the copy, after ''let structure = sk.structure();'' in sign_with_limit (lib.rs L576) we inserted a return of Error::InvalidFxmssStructure when structure.depth() == 0. With that change, cargo test --offline --release --test properties --test upstream_vectors ran 6 passed in 2.73s and 2 passed in 0.60s; the temporary depth-zero reproduction test in the work copy (not a pinned file) failed at the first depth-zero sign with InvalidFxmssStructure (0 passed, 1 failed, 0.13s). On the unmodified copy, the temporary depth-zero
  reproduction test passed: both Unbalanced(0) and Balanced(0) produced len 5777, signature_kind Stateless, counters 0,1,2,255,u64::MAX with opt_rand None byte-identical to state_ctr None, Some(0) with opt_rand 7 equal to None with opt_rand 7 and to its repeat, hedged different from deterministic and from opt_rand 9, and depth-1 counter 0 produced a 548-byte stateful signature equal with and without opt_rand and different from the 5777-byte stateless signature. The same refactor of passing opt_rand only when state_ctr is None would also leave all eight existing tests passing because no existing test combines a supplied counter with Some(opt_rand), but the depth-zero refusal is the mutation used for the pass/fail run because it changes the depth-zero result without relying on the exhausted-counter combination already noted by FND-168374. Command used for runner receipts: cd repro/crate && cargo test --offline --release --test properties --test upstream_vectors -- --nocapture; and the temporary
  depth-zero reproduction test in the same copy. The pinned test files are crates/shrincs/tests/properties.rs and crates/shrincs/tests/upstream_vectors.rs; the reproduction test is not a pinned file and its name is omitted because it is not in any pin. No network or pinned code modification was involved.'
finder_confidence: 0.97
prior_art: Required-target prior FND-182465 records that bdk_shrincs never signs the stateless fallback with a 255- or 256-byte context; it does not examine depth-zero structures or supplied counters, so this check differs. GRV-139387 shows verification needs only r, public key and message and never calls prf_msg_sl, so sk_prf and opt_rand are unobservable; it does not check whether a supplied counter at depth zero is tested. FND-243165 notes the crate tests never test context/message boundary shifts and that a framing regression could pass all 8 crate tests; this check is about depth-zero signing coverage instead. FND-184248 records a wallet test gap for the last byte of a 255-byte context; it does not cover depth-zero signing. GRV-116673 observed properties.rs checks depth-zero fallback position and size without signing and called the gap a clean null result with an optional extra test; this check differs by showing both test-gap conditions hold, with a depth-zero refusal passing all eight
  integration tests while changing the documented stateless result. FND-168374 records that exhausted-counter plus opt_rand is untested for unbalanced(2) at properties.rs L88-114; it does not mention depth-zero structures, and a test at depth 2 would not catch a depth-zero refusal. FND-005004 is the analogous finding for AppliedPQC/shrincs-rs, where removing the depth-zero leaf guard yields a 531-byte invalid output; in this crate removing the leaf_position guard is caught by properties.rs L94-99, while a refusal added in sign_with_limit is not caught, so the missing test is different. FND-001047 records bdk accepting depth-zero structures contrary to the R4 spec; this check does not re-report that acceptance and instead records the missing test for the crate's own documented stateless path. FND-147811 records missing negative structure rejection vectors in the upstream BIP vector suite; this finding is a bdk crate integration-test gap. GRV-136066 documents that a later bdk-hashcover lib.rs
  adds depth-zero guards in keygen and sign; that change would pass bdk-dev's existing eight integration tests, showing the direction a regression could take.
pins:
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/lib.rs
  blob: c5267090cc03f4cbd3c64c1db4fcd3c5fb138258
  lines: 202-211
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/lib.rs#L202-L211
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/lib.rs
  blob: c5267090cc03f4cbd3c64c1db4fcd3c5fb138258
  lines: 223-249
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/lib.rs#L223-L249
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/lib.rs
  blob: c5267090cc03f4cbd3c64c1db4fcd3c5fb138258
  lines: 251-261
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/lib.rs#L251-L261
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/lib.rs
  blob: c5267090cc03f4cbd3c64c1db4fcd3c5fb138258
  lines: 535-595
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/lib.rs#L535-L595
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/stateless.rs
  blob: 54200a8982b0dfc4144072e2091a06c1ded0d79d
  lines: 236-246
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/stateless.rs#L236-L246
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/hash.rs
  blob: 12023b83558dad81d2de04f46b3ab829cfb35bd2
  lines: 239-252
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/hash.rs#L239-L252
- pin: PIN-R4-net-wallet
  path: crates/shrincs/tests/properties.rs
  blob: 1aa0c404bb13eb8275ace2b882eb8fafeabcef1a
  lines: 20-32
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/tests/properties.rs#L20-L32
- pin: PIN-R4-net-wallet
  path: crates/shrincs/tests/properties.rs
  blob: 1aa0c404bb13eb8275ace2b882eb8fafeabcef1a
  lines: 53-101
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/tests/properties.rs#L53-L101
- pin: PIN-R4-net-wallet
  path: crates/shrincs/tests/properties.rs
  blob: 1aa0c404bb13eb8275ace2b882eb8fafeabcef1a
  lines: 103-131
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/tests/properties.rs#L103-L131
- pin: PIN-R4-net-wallet
  path: crates/shrincs/tests/upstream_vectors.rs
  blob: 18214c4b60d3ba4dc7bd3828e59f9485129aad6c
  lines: 73-114
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/tests/upstream_vectors.rs#L73-L114
- pin: PIN-R4-bip
  path: bip-XXXX.md
  blob: 1269d9fabe800d835f1cec0a09066c6c3a4cb763
  lines: 2313-2316
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L2313-L2316
- pin: PIN-R4-bip
  path: bip-XXXX/impl/shrincs.py
  blob: 414ed01cf03ab909cc4c3e1e248b890a33d9b04b
  lines: 1713-1718
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/impl/shrincs.py#L1713-L1718
- pin: PIN-R4-bip
  path: bip-XXXX/impl/shrincs.py
  blob: 414ed01cf03ab909cc4c3e1e248b890a33d9b04b
  lines: 1844-1857
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/impl/shrincs.py#L1844-L1857
- pin: PIN-R4-bip
  path: bip-XXXX.md
  blob: 1269d9fabe800d835f1cec0a09066c6c3a4cb763
  lines: 3199-3203
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L3199-L3203
links:
- type: about
  target: COD-net-wallet-message-hashes
- type: cites
  target: FND-182465
- type: cites
  target: GRV-139387
- type: cites
  target: FND-243165
- type: cites
  target: FND-184248
- type: cites
  target: FND-168374
- type: cites
  target: GRV-116673
- type: cites
  target: FND-005004
- type: cites
  target: FND-001047
- type: cites
  target: GRV-136066
- type: cites
  target: FND-147811
---

# No test signs a depth-zero tree; a signing refusal passes all eight integration tests

## What the text says

crates/shrincs/src/lib.rs, lines 140 and 537-540, says a depth-zero tree has no usable stateful leaf and signs only on the stateless path, where opt_rand optionally hedges. Lines 226-230 return None from leaf_position at depth zero, and lines 579-595 enter the stateless branch and pass opt_rand to slh_dsa_sign. stateless.rs line 240 substitutes pk_seed when opt_rand is absent, and hash.rs lines 240-252 derive prf_msg_sl deterministically. properties.rs lines 55-61 include both depth-zero shapes in round_trip_all_counters, and lines 94-99 check only leaf_position and signature_size at capacity.

## The issue

This is about the crate's integration tests, not the SHRINCS scheme. No test signs a depth-zero structure: capacity is zero at lib.rs lines 203-205, so the signing loop at properties.rs lines 70-93 runs zero times for those entries, and no other test calls sign or sign_with_limit on a depth-zero key. Adding a depth-zero refusal in sign_with_limit passes all six property tests and both vector tests while changing signing from a 5777-byte stateless signature to an error.

## Does it matter

Current code signs statelessly and applies opt_rand as documented. A regression that refuses depth-zero signing, or alters its stateless output, passes the shipped tests while changing that documented result. No current caller fails.

## What would fix it

Add a test that signs both depth-zero shapes with no counter, a supplied counter, and supplied opt_rand, asserting a 5777-byte stateless signature, byte-identity with no counter at equal opt_rand, repeat determinism, and verification.

## Words I introduce

None.

# Working notes — TASK-1000327 / ASK-035370 (LSE-390511, R4)

## Question answered

For a depth-zero FXMSS structure in the pinned `crates/shrincs/src/lib.rs`, does a supplied counter (`state_ctr = Some(c)`) sign on the stateless path with `opt_rand` applied, and can an observer distinguish it from `state_ctr = None`?

**Behaviour at the pin:** yes, it signs statelessly with `opt_rand` applied, and no, an observer cannot distinguish a supplied counter. The lead’s line references are slightly off: `leaf_position` is L223-249 (depth-zero guard L228-230), and the stateless fallback block is L579-595 (not 226-248 and 579-596).

**Recorded outcome:** finding, informational vector-gap. The code behaviour itself is as documented; the defect is that no shipped test signs a depth-zero structure, so a refusal added in `sign_with_limit` passes all eight integration tests while changing the documented result.

## Pins and blobs checked

All paths below are in `pins/shrincsnet--bdk-dev-88a2202a87c4cce92db474c5c0c4997ada2d4cab` (`PIN-R4-net-wallet`) unless marked otherwise. Blobs recomputed with `git hash-object`.

- `crates/shrincs/src/lib.rs` — blob `c5267090cc03f4cbd3c64c1db4fcd3c5fb138258`
  - L140: “A tree of depth zero has no usable stateful leaf: such a key signs only on the stateless path.”
  - L202-211: `capacity()` returns `Some(0)` when `depth == 0`.
  - L223-249: `leaf_position`; depth-zero guard returns `None` at L228-230.
  - L251-261: `signature_size`; `Some(ctr)` goes through `leaf_position`, and `None` also gets `STATELESS_SIGNATURE_SIZE` (5777).
  - L535-540: `sign` contract: stateful only if `n` selects a leaf, otherwise stateless; “`opt_rand` optionally hedges the stateless path with fresh randomness; the stateful path ignores it.”
  - L579-595: stateless branch pushes `FXMSS_HEIGHT` (255), calls `stateless::slh_dsa_sign(..., opt_rand, &mut sig)`.
  - L597-621: stateful branch; `check_tree_size` at L598, `prf_msg_sf`/`h_msg_sf` at L603-604, no `opt_rand`.
- `crates/shrincs/src/stateless.rs` — blob `54200a8982b0dfc4144072e2091a06c1ded0d79d`
  - L240: `let opt_rand = opt_rand.unwrap_or(h.pk_seed());`
  - L241: `prf_msg_sl(sk_prf, opt_rand, &parts)`
- `crates/shrincs/src/hash.rs` — blob `12023b83558dad81d2de04f46b3ab829cfb35bd2`
  - L239-252: `prf_msg_sl` is deterministic HMAC-SHA256 over `opt_rand` then `parts`; no RNG.
- `crates/shrincs/tests/properties.rs` — blob `1aa0c404bb13eb8275ace2b882eb8fafeabcef1a`
  - L20-32: capacities; asserts `unbalanced(0).capacity() == Some(0)` and `balanced(0).unwrap().capacity() == Some(0)`.
  - L53-101: `round_trip_all_counters` lists depth-zero shapes at L56/L59, but its `for ctr in 0..capacity` loop (L70-93) executes zero times for them. L94-99 checks only `leaf_position(capacity) == None` and `signature_size(Some(capacity)) == STATELESS_SIGNATURE_SIZE`.
  - L103-131: `stateless_round_trip_and_binding` uses only `unbalanced(2)`; signs None/None, None/Some(7), and Some(3)/None. Never depth zero, never a supplied counter together with `Some(opt_rand)`.
  - L133-155: `context_and_limits` uses `unbalanced(1)`.
- `crates/shrincs/tests/upstream_vectors.rs` — blob `18214c4b60d3ba4dc7bd3828e59f9485129aad6c`
  - L39-114: keygen rows are balanced 5,8 and unbalanced 5,6,8,255; signature rows are UXMSS_6 and BXMSS_5, with no depth-zero row.
- R4 BIP contrast: `PIN-R4-bip bip-XXXX.md` blob `1269d9fabe800d835f1cec0a09066c6c3a4cb763`
  - L2313-2316: depth-zero has no stateful signatures; signers MUST NOT use one; keygen and sign return `Err(InvalidFxmssStructure())`.
  - L3199-3203: `shrincs_sign` rejects depth zero.
  - `bip-XXXX/impl/shrincs.py` blob `414ed01cf03ab909cc4c3e1e248b890a33d9b04b`: L1713-1718 and L1844-1857 reject depth zero before the stateless branch.

## Reproduction built and run

No Cargo registry cache was available offline, so the crate copy uses a local `bitcoin_hashes` 0.14.0 path stub copied from `_skipcheck/hashes`; it implements standard SHA-256. The upstream fingerprints matched, so hashing is not simplified.

Layout under `repro`:

- `hashes/{Cargo.toml,src/lib.rs}` — local SHA-256 crate (104 lines).
- `crate/` — copy of pinned `crates/shrincs`.
- `crate/Cargo.toml` patched to `hashes = { package = "bitcoin_hashes", path = "../hashes" }`.
- a temporary integration test added to the copy under `repro/crate` (not a pinned file) — own depth-zero/opt_rand/counter test. The pinned test files are `crates/shrincs/tests/properties.rs` and `crates/shrincs/tests/upstream_vectors.rs`.

Commands run (cwd `repro/crate`):

- `cargo test --offline --release --test <temporary depth-zero integration test> -- --nocapture` — 1 passed in 13.91 s (earlier debug run also passed in about 95 s).
- `cargo test --offline --release --test properties --test upstream_vectors -- --nocapture` — 6 + 2 passed on the pinned source.
- Same command with a temporary mutation in `sign_with_limit` adding a depth-zero refusal — 6 passed (2.73 s), 2 passed (0.60 s). Then the temporary depth-zero integration test failed with `Error::InvalidFxmssStructure` (0 passed, 1 failed, 0.13 s). The mutation was applied only to the copy and reverted; `touch src/lib.rs` was needed after restoring to defeat cargo’s mtime cache.

### Observed output on unmodified pin (temporary depth-zero/opt_rand/counter test)

```text
depth0 shape=Structure { shape: Unbalanced, depth: 0 } len=5777 det==some0=true hedged_none==hedged_some0==repeat=true hedged!=det=true
depth0 shape=Structure { shape: Balanced, depth: 0 } len=5777 det==some0=true hedged_none==hedged_some0==repeat=true hedged!=det=true
depth1 ctr0 stateful_len=548 stateful==stateful_rand=true stateful!=stateless=true stateless_len=5777
test depth_zero_counter_and_opt_rand ... ok
```

The test checked `state_ctr` values 0, 1, 2, 255, `u64::MAX` with `opt_rand=None` all byte-identical to `state_ctr=None`; `signature_kind == Some(SignatureKind::Stateless)` and length 5777 for every case; `Some(0)` with `opt_rand = [7;16]` identical to `None` with `[7;16]` and to a repeat; hedged different from deterministic and from `opt_rand = [9;16]`. Control: depth-1 counter 0 is a stateful 548-byte signature, identical with and without `opt_rand`, and different from the 5777-byte stateless signature.

## Test-coverage analysis

1. **What requires the untested behaviour:** `lib.rs` L140 states depth-zero signs only on the stateless path; L537-540 states `opt_rand` hedges the stateless path and is ignored by the stateful path; L223-225 states out-of-range counters fall back to stateless. This is the code’s own stated contract.
2. **Which existing test misses it:** `properties.rs` L56/L59 include both depth-zero shapes in `round_trip_all_counters`, but capacity 0 (from `lib.rs` L203-205) makes L70-93 execute zero times; L94-99 asserts only leaf position/size without calling `sign`. No other test in the crate signs a depth-zero key (grep over tests/src/examples), and `upstream_vectors.rs` has no depth-zero row.
3. **Plausible wrong version that passes all eight tests:** adding a depth-zero refusal in `sign_with_limit` after `let structure = sk.structure();` leaves all six property tests and both vector tests passing, while depth-zero signing changes from `Ok(5777-byte stateless)` to `Err(InvalidFxmssStructure)`. A second plausible wrong version, passing `opt_rand` only when `state_ctr.is_none()`, also leaves all eight tests passing (no test combines a supplied counter with `Some(opt_rand)`), but the refusal mutation is the one actually executed because it is specific to depth-zero structures and is not already covered by FND-168374’s exhausted-counter note.

## Prior art and corrections

- **GRV-116673** observed that `properties.rs` checks depth-zero fallback position/size without signing and closed it as a clean null result with “an additional parameterized test would improve coverage.” This run differs under the current two-question test-gap rule: a written contract exists, and a plausible depth-zero refusal passes all existing integration tests while changing the result. The concrete mutation and pass/fail run are new.
- **FND-168374** records that exhausted counter plus `opt_rand` is untested for `unbalanced(2)` at `properties.rs` L88-114. It does not mention depth-zero structures, and a test at depth 2 would not catch a depth-zero refusal.
- **FND-005004** is the analogous finding for AppliedPQC/shrincs-rs (no test signs depth-zero; removing its leaf guard yields invalid 531-byte output). In bdk-dev, removing the `leaf_position` depth guard is caught by `properties.rs` L94-99, so the bdk gap is specifically the untested `sign_with_limit` acceptance path.
- **FND-001047** already records that bdk accepts depth-zero structures contrary to the spec. This finding does not re-report that acceptance.
- **FND-182465** records that stateless fallback is never signed with a 255/256-byte context; **FND-243165** records missing context/message boundary tests that could pass all eight crate tests; **GRV-139387** shows `verify` ignores `sk_prf`/`opt_rand`; **FND-184248** is a wallet context test gap. None covers depth-zero signing.
- **GRV-136066** shows a later `bdk-hashcover` `lib.rs` adds depth-zero guards in keygen and sign; such a change would pass bdk-dev’s current eight integration tests.
- **GRV-155400** states that `round_trip_all_counters` “signs” the depth-zero structures. That wording is inaccurate: `capacity()` is 0 and the loop at L70-93 runs zero iterations. Noted for whoever owns that record; not reported as a finding here.

## Withheld negatives / limits

- No `Cargo` registry cache; used local real SHA-256 stub. No network.
- The lib has zero unit tests; the single README doctest could not execute because the environment tempdir is noexec, so the “all eight integration tests” statement covers `properties.rs` (6) and `upstream_vectors.rs` (2) only.
- The mutation was not a full spec-conformance fix: it added depth-zero refusal only to sign, leaving keygen unchanged. Its purpose was to show test coverage, not to propose that partial change.
- The R4 spec requires rejecting depth-zero; this finding is about the crate’s own documented behavior and regression coverage, not about whether the crate should retain that behavior.
