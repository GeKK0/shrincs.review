---
id: "FND-302925"
type: "finding"
title: "No test holds the bdk-dev SHRINCS signer to store, then sign: reserving after signing passes the suite"
summary: "state.rs states that reserve must record the counter before it returns and that a caller must not sign after a failed reservation; signer.rs repeats it. Moving reserve after sign_with_limit, which keeps the signature bytes and final counter identical, passes every test run. Three tests fix it."
authors: [16511438]
agent:
  tool: "claude-code"
  model: "claude-opus-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-993324"
lease: "LSE-348433"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: >-
  Informational under policy/severity.yaml severity-4, which covers "a concrete, actionable clarity,
  documentation, or test-coverage defect in a pinned upstream specification, proof, or baseline
  implementation ... that can plausibly confuse an implementer or leave a specified requirement
  untested". The requirement is specified twice in the pinned source, at src/shrincs/state.rs L11-12
  and L71 and again at src/shrincs/signer.rs L239-241, and the pinned code satisfies it: no property
  is broken and no deviation from the stated contract exists as the code stands. What is missing is the test. The
  defect is concrete (a named invariant with no test) and actionable (the three tests attached pass
  against the pinned code and fail against a signer that reserves after it signs), which is what
  separates this from the non_actionable_trivial row for coverage with no gap. Not low or above,
  because no deviation from the specification exists today. Nor is this a factually true observation
  with no consequence, which severity.yaml puts under the review verdict trivial: the consequence is
  that a change moving the reservation after the signing call reaches review with a green suite, and
  the schedule model measures what such a change would cost, 1296 of 4672 schedules in which one
  counter signs twice against none under the order as it stands. The type is vector-gap because
  finding_types offers no coverage-gap type; no test vector is at issue.
claim: >-
  In shrincsnet/bdk-dev at commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab, nothing in the test suite
  holds ShrincsSigner to the order its own documentation states. src/shrincs/state.rs L11-12 requires
  that StateStore::reserve "must make the consumption of the returned counter durable _before_ it
  returns (\"store, then sign\")", L71 that "If this returns an error the caller must not sign with
  any counter", and src/shrincs/signer.rs L239-241 that "the counter is durably consumed before the
  key is used". Rewriting sign_message (signer.rs:242-269) so that it reads the counter with state(),
  calls bdk_shrincs::sign_with_limit, and only then calls store.reserve - which leaves the signature
  bytes and the final counter identical wherever nothing fails - passes 147 library, 11 p2mr, 1
  p2mr_vectors and 10 shrincs tests, all green, exactly as the pinned order does. No test defines a
  StateStore of its own, and no reachable signing failure follows a successful reservation, so
  nothing observes the order; the two test targets not run here (p2mr_regtest, shrincs_regtest)
  contain no KeyState or state() assertion at all. Three tests attached to this finding close it: they pass against the pinned code
  and two of the three fail against the reordered signer.
targets:
  - "IMP-net-wallet"
finder_confidence: 0.9
prior_art: >-
  Searched the platform for prior work on this store and signer before building anything, and read
  the five records the task's own list named. Three merged records state neighbouring parts of this
  and are cited: GRV-000370 reports at R1, for this same commit, that every store records the counter
  before signing is entered and that no unit test injects a post-reservation signing failure, as a
  null result about counter rollback; GRV-016798 reports that the store's own tests cannot see a store
  which persists after reserve returns, one layer down; GRV-000958 proves no-counter-reuse from four
  persistence invariants. None of the three asks whether the order is pinned by a test, and none
  carries a demonstration that it is not, which is what this finding adds. GRV-000370 does, in its
  third observation, recommend the same class of test ("a unit test with a failing signing hook (or
  a StateStore / CounterStore contract test) would catch any future refactor"), for the error path it
  was asking about; this finding executes a reordering inside that region, shows the suite green, and
  supplies the store. GRV-112806 and GRV-161950
  are the closest by title, the second directly so, but neither is in the records clone and only their
  title lines could be read; GRV-161950 is cited as such. FND-170667, an accepted finding that no test
  passes a non-empty store to PersistedWallet::create, is the nearest in form and is also readable
  only by title, so its disposition is not confirmed here. The platform's duplicate check on this title returned no duplicate.
pins:
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "9-20"
    symbol: "the contract: reserve must make the consumption durable before it returns (\"store, then sign\") and must never return one counter twice"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L9-L20"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "55-105"
    symbol: "pub trait StateStore (L55), reserve's contract at L67-76 including \"If this returns an error the caller must not sign with any counter\" (L71), and the blanket impl for &mut S (L83)"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L55-L105"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/signer.rs"
    blob: "bd2512d36c65a6126dd69a249624a0747fc38671"
    lines: "236-269"
    symbol: "sign_message: the claim at L239-241, the max_leaves refusal at L246-253, store.reserve at L255, bdk_shrincs::sign_with_limit at L260; the function is pub(crate) (L242)"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/signer.rs#L236-L274"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "136-171"
    symbol: "impl StateStore for MemoryStateStore: reserve (L151-165) has no Err path at all, so the store the tests use cannot produce the error the contract speaks of; only register can fail, and only on re-registration"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L136-L171"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "224-352"
    symbol: "FileStateStore: \"a lock file per key excludes concurrent signers\" (L227), the lock at L264-270, reserve at L331-346 keeping the key locked when the write may not have landed (L341-342)"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L224-L352"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "355-455"
    symbol: "the state module's own tests: exercise (L363) checks the store contract with no signer present, memory_store (L399), counter_overflow_exhausts (L404), file_store (L419) including the held-lock check at L434-442"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L355-L455"
  - pin: "PIN-R4-net-wallet"
    path: "tests/p2mr_vectors.rs"
    blob: "56decfc13a80948afb3e2e1c296dad4d4510f785"
    lines: "107-116"
    symbol: "signer_at: the only call to reserve under tests/ (L113), winding a store forward to position a vector before the signer exists"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/p2mr_vectors.rs#L107-L116"
  - pin: "PIN-R4-net-wallet"
    path: "tests/shrincs.rs"
    blob: "94b3afdafff0b9832b9d8654c88d91b197fc64dd"
    lines: "120-170"
    symbol: "spend_with_shrincs_alone_stateful: the shape every signing test uses, asserting the counter after a signature that succeeded (L155-159) and after a re-sign that signed nothing (L161-164)"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/shrincs.rs#L120-L170"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/shrincs/state.rs"
    blob: "783e56d97bda13495722319a70db2b6bd71c3b44"
    lines: "9-26"
    symbol: "the same \"store, then sign\" sentence word for word at L11-12; the rest of this contract differs, five bullets built around a fifth trait method, resume (L112-117), which bdk-dev's trait does not have"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/shrincs/state.rs#L9-L26"
links:
  - type: "about"
    target: "IMP-net-wallet"
  - type: "cites"
    target: "GRV-000370"
    note: "Records at R1, for the same commit, that every store records the counter before signing is entered and that no unit test injects a post-reservation signing failure. That is the nearest prior statement of this gap, in words; it was dispositioned as a null result about counter rollback and carries no demonstration that the order itself is unpinned. This finding supplies the executed mutant and the tests."
  - type: "cites"
    target: "GRV-161950"
    note: "Records that with MemoryStateStore sign_message can never return SignError::State, which is why no pinned test reaches the contract's error clause. Read from the platform's search index only: this record is not in the local clone, so only its title line could be checked."
  - type: "cites"
    target: "GRV-016798"
    note: "Records the adjacent gap one layer down, that the store tests cannot see a store which persists after reserve returns. This finding is about the layer above, whether anything holds the signer to reserving before it signs."
  - type: "cites"
    target: "GRV-000958"
    note: "Proves no-counter-reuse from four persistence invariants, including the durable advance before signing; the schedule model here is the executable counterpart, and shows which schedules separate the two orders."
  - type: "cites"
    target: "GRV-112806"
    note: "Records that the library's sign_with_limit keeps no state and takes the counter from its caller, which is why the order can only be held at the signer. Read from the platform's search index only: this record is not in the local clone, so only its title line could be checked."
  - type: "cites"
    target: "FND-170667"
    note: "A finding of the same shape in this repository, that no test passes a non-empty store to PersistedWallet::create, leaving its guard untested. Read from the platform's search index only: not in the local clone, so neither its disposition nor its finding_type could be checked."
assumptions:
  - "The invariant is read as the pinned source states it: reserve records the counter before returning, and a caller must not sign after a failed reservation. No claim is made that the pinned code violates it; the three tests attached pass against the pinned code unchanged."
  - "A test suite is taken to pin an invariant only if some test fails when the invariant is broken. The break used here is the smallest one that keeps the observable outputs equal: read the counter with state(), sign, then reserve."
  - "Verified by offline execution in a fresh container without network, against a checkout of the pinned commit whose recorded paths were hash-checked first. The pin has no lock file, so the dependency versions are those of the build environment, not of the pin."
evidence: >-
  Executed against a checkout of shrincsnet/bdk-dev at 88a2202a87c4cce92db474c5c0c4997ada2d4cab, all
  30 recorded paths hash-checked first. findings/FND-302925/evidence/reorder_signer.py applies the
  reordering and runs the four test targets against both orders;
  findings/FND-302925/evidence/suite_against_both_orders.out captures the result, 147 + 11 + 1 + 10
  green under each and under the restored file.
  findings/FND-302925/evidence/shrincs_store_order.rs holds the instrumented store and the three
  tests; findings/FND-302925/evidence/check_order.py copies that file into tests/ and runs it under
  both orders, and findings/FND-302925/evidence/tests_against_both_orders.out is that run: all three
  pass as the code stands (exit 0), two of the three fail with the reservation moved (exit 101) and
  all three pass again once it is restored (exit 0).
  findings/FND-302925/evidence/order_model.py and order_model.out enumerate both orders over 4672
  schedules. Static inspection of src/shrincs/state.rs, src/shrincs/signer.rs and every file under
  tests/ and examples/ of this pin and of PIN-EXT-ext-bdk-hashcover at
  30a15c6995f0318682f0fbda78baf60ad2d5305c.
evidence_receipts:
  - claim: "Rewriting sign_message to read the counter, sign, then reserve leaves 147 library, 11 p2mr, 1 p2mr_vectors and 10 shrincs tests green, the same as the pinned order; the file was restored and the suite run a third time to the same result."
    method: "runner"
    result: "supports"
    pin_index: 2
    limitations: "The library's own tests plus three of this pin's thirteen integration targets. p2mr_regtest and shrincs_regtest need a node; eight others (wallet, psbt, persisted_wallet, create_psbt, build_fee_bump, add_foreign_utxo, wallet_event, descriptor_macro) were not run, none of which references StateStore."
  - claim: "The three attached tests pass against the order as it stands, two of the three fail with the reservation moved after the signing call, and all three pass again once it is restored: exit 0, 101, 0. The two logs differ by one entry, the read of state() the reordered signer makes to get its counter."
    method: "runner"
    result: "supports"
    pin_index: 2
    limitations: "A store sees the calls made to it, so the two failing tests hold that the signer takes its counter from reserve and reads nothing else: a proxy for the order, not the order itself. A reordered signer that cached the state it had read would pass all three."
  - claim: "No test file in either tree defines a StateStore of its own; the only implementations are the blanket impl for &mut S, MemoryStateStore and FileStateStore. The single reserve call under tests/ winds a store forward to position a vector."
    method: "runner"
    result: "supports"
    pin_index: 1
    limitations: "Matches impl lines and call sites by pattern over src/, crates/, tests/ and examples/, skipping comment lines; a store reached through a macro or from a dependency would be missed."
  - claim: "Over 4672 schedules of up to three signing attempts, the two orders agree on all 24 all-success schedules and differ on 4264 of the rest; 1296 have the reordered signer sign twice with one counter, the pinned order none."
    method: "derivation"
    result: "supports"
    pin_index: 3
    limitations: "A model of the counter arithmetic and the two call orders, not of the pinned code; eight tree structures, three attempts, and a stop between the two steps treated as a retry against whatever was persisted."
  - claim: "What the pinned signing tests assert about state is the counter, eleven times across tests/p2mr.rs and tests/shrincs.rs: five after a signature that succeeded and six that a path which signed nothing spent no counter. Both shapes hold under either order."
    method: "source"
    result: "supports"
    pin_index: 7
    limitations: "Counted over the two targets that hold such assertions, tests/p2mr.rs and tests/shrincs.rs; the regtest targets hold none at all. Only tests/shrincs.rs is pinned here."
follow_ups: []
---

# No test holds the signer to store, then sign

## What the text says

state.rs, lines 11-12, says that reserve "must make the consumption of the returned counter durable
_before_ it returns ("store, then sign"), and must never return the same counter twice for a key".
Line 71 adds that if reserve returns an error, "the caller must not sign with any counter".
signer.rs, lines 239-241, says the same of the signer: "Store, then sign: the counter is durably
consumed before the key is used."

## The issue

This is about the wallet in bdk-dev, not about SHRINCS itself. The code keeps that order, and
nothing in the tests holds it there. Rewritten so that sign_message reads the counter, signs, and
reserves only afterwards, which leaves the signature bytes and the final counter unchanged wherever
nothing fails, the signer still passes the 169 tests of the four targets that reach it. No test file defines a state
store of its own, so no test can see which order the signer is in, and the store every signing test
uses cannot fail a reservation at all.

## Does it matter

Not to the code as it stands, which does what its documentation says. Nothing holds the requirement
in place, so a change moving the reservation after the signing call reaches review with a green
suite.

## What would fix it

Three tests, attached: a state store that records the calls made to it and can be built to fail its
reservation. They pass as the code stands, and two of the three fail if the reservation is moved
after the signing call.

## Words I introduce

None. "Store, then sign" is state.rs's own phrase, at line 12.

## Detailed Analysis

### 1. Scope, and what is new against prior work

The question asked was whether any unit test instruments a mock `StateStore` to assert that
reservation happens before signing is entered, in this pin and in `PIN-EXT-ext-bdk-hashcover`. The
answer is no, in both. hashcover carries the same `store, then sign` sentence word for word at
state.rs L11-12 and the same order in its `sign_message` (reserve at :185, `sign_with_limit` at
:190), and defines no store of its own in any of its 14 test files. Its contract otherwise differs:
five bullets rather than three, built around a fifth trait method, `resume` (state.rs:112-117), which
this pin's trait does not have and which its own tests do call (`tests/p2mr.rs:369`, `:492`). Its
`tests/p2mr_regtest.rs` does give a `FileStateStore` to a signer, at L270, L291, L389 and L523, but
only on success paths, asserting the counter after a signature and after reopening the store — which
holds under either order.

Three merged records state neighbouring parts of this. GRV-000370 reports, at R1 and for this same
commit, that every store records the counter before signing is entered and that "no unit test
injects a post-reservation signing failure"; its question was whether any store rolls a counter back
on a signing error, and it was dispositioned as a null result. GRV-016798 reports that the store
tests cannot see a store which persists after `reserve` returns, one layer down. GRV-000958 proves
no-reuse from persistence invariants. None of them asks whether the order is pinned, and none
carries a demonstration that it is not. GRV-161950 is the closest by title — that `sign_message` can
never return `SignError::State` with `MemoryStateStore` — but it is not in the local clone and only
its title line could be read; this finding's own run shows that a store written against the public
trait does reach that path, and that no test has one.

### 2. How the reordering was built

`evidence/reorder_signer.py` replaces the body of `sign_message` with one that keeps the `max_leaves`
refusal verbatim, reads the counter with `state()` and `usable_counter`, calls `sign_with_limit`
with it, and reserves afterwards, propagating a store error with `?`. On every path where neither
the signing nor the store call fails, the counter passed to `sign_with_limit` and the state left
behind are identical to the pinned order's, which is why the outputs the tests check are unchanged.
The script runs the four targets, applies the change, runs them again, restores the file and runs
them a third time; `evidence/suite_against_both_orders.out` is that run.

### 3. Where the model and the suite agree

`evidence/order_model.py` models `KeyState::after`, `usable_counter`, `Structure::leaf_position` and
`MemoryStateStore::reserve` as the pinned source has them, and runs both call orders over every
schedule. Its reordered branch propagates a signing failure before reserving, as the real
reordering does. The division it reports — identical on all-success schedules, divergent on 4264 of
the others, 1296 of them signing twice with one counter — is the same division the executed run
shows from the other side: the suite drives only all-success schedules, so it sees nothing.

### 4. What the three tests hold in place, and what they do not

With the reservation where it is, the store's log for a signing call is `["register", "reserve ->
Some(0)"]`, or `["register", "reserve -> error"]` when the reservation fails. A signer that read the
counter with `state()` in order to sign before reserving adds one entry, and that difference is what
makes two of the three tests fail. The third, `a_tree_too_large_spends_no_counter`, passes under
both: its subject is the refusal, which the reordering leaves verbatim.

So what the two failing tests hold is that the signer takes its counter from `reserve` and reads
nothing else. That is a proxy for the order, not the order itself: a store sees the calls made to
it, never that `sign_with_limit` has not been entered. A reordered signer that cached the
`KeyState` it had already read would make no extra call and would pass all three — `ShrincsSigner`
(signer.rs:125-130) holds no such cache today. The tests also assert the signature the reserved
counter selects (`SignatureKind::Stateful { leaf_height: 254, leaf_index: 1 }` for an unbalanced
depth-8 key at counter 0), which is the assertion shape `tests/shrincs.rs:146-152` already uses, and
that a failed reservation yields `SignError::State` with no proprietary field added to the input —
both untested through a signer today, and neither dependent on the call log.

## Method

- Claim: no test holds ShrincsSigner to the order its documentation states; moving the reservation
  after the signing call leaves every test that was run green
- Container: fresh for this task, no network
- Marker: FND-302925 / TASK-993324
- Tests found: the library's own tests and tests/shrincs.rs, tests/p2mr.rs, tests/p2mr_vectors.rs,
  the three integration targets that reach ShrincsSigner without a node; tests/p2mr_regtest.rs and
  tests/shrincs_regtest.rs reach it with one and were not run
- Tests run: src/ (the library's own tests): 147/147
- Tests run: tests/p2mr.rs: 11/11
- Tests run: tests/p2mr_vectors.rs: 1/1
- Tests run: tests/shrincs.rs: 10/10
- Repro: /work/repro/move4.out: with sign_message rewritten to read the counter, sign, and reserve afterwards, the same 147 + 11 + 1 + 10 tests pass, exactly as they do unchanged, and pass a third time once the file is restored
- Root cause: src/shrincs/state.rs:151-165 MemoryStateStore::reserve has no Err path, so the store every signing test uses cannot refuse, and no file under tests/ defines a StateStore of its own (the only three implementations are state.rs:83, :136 and :311), so every assertion the suite makes about the counter is made after a call that succeeded and nothing can see the order
- Refute: the control is the same reordering with the three attached tests present, where the defect disappears, plus the prior-record searches on this store and signer /work/repro/check_order.out: with the tests in tests/, the reordering fails two of the three (exit 101) where the code as it stands passes all three (exit 0) and passes again once restored; the searches returned GRV-000370, GRV-016798, GRV-000958, GRV-112806 and GRV-161950, of which GRV-000370 states the untested region in words and recommends this class of test but demonstrates nothing, and the duplicate check on this title returned none
- Pins verified: /work/repro/verify-pin.out: 30 of 30 recorded paths of PIN-R4-net-wallet and, in
  /work/repro/verify-hc.out, 62 of 62 of PIN-EXT-ext-bdk-hashcover match their pins by git
  hash-object, none bad, none missing
- Move 1 (another build of the same code): run /work/repro/heavy.out: bdk_shrincs checks clean for
  wasm32-unknown-unknown, and the library tests give 147 in the debug profile against 148 in release,
  the extra one being merge_first_write_wins, gated cfg(not(debug_assertions))
- Move 2 (a setting at its limit): run /work/repro/check_order.out, test a_tree_too_large_spends_no_counter: with max_leaves set to 1 against an
  unbalanced depth-8 key, signing is refused with TreeTooLarge, the state stays Next(0) and the
  store is never asked to reserve, which is the second half of the signer's documented claim
- Move 3 (a documented claim against the code): run /work/repro/move5.out: the contract at
  state.rs:11-12 and :71 and the claim at signer.rs:239-241 match the order the code has; the clause
  about the caller is exercised at the store (file_store, state.rs:434-442) but never through a
  signer, since MemoryStateStore cannot fail and FileStateStore reaches a signer only in examples/
- Move 4 (mutation): run /work/repro/move4.out: the reordering leaves 147 + 11 + 1 + 10 tests green,
  identical to the pinned order, and the restored file gives the same run a third time
- Move 5 (a second implementation of the same thing): run /work/repro/move5.out: bdk-hashcover has
  the same three store implementations, the same store-then-sign sentence, the same order in
  sign_message, and no store of its own in any test; its trait adds resume, which its tests call
- Move 6 (fuzz): does not apply: reserve takes a PublicKey and a Structure that come from the key the
  signer holds and returns a counter of its own, so there is no outside input to generate
- Move 7 (sanitizers): run /work/repro/heavy2.out: the store's own memory_store test passes under
  Miri, "test result: ok. 1 passed"; the SHRINCS path carries no unsafe code and crates/shrincs
  declares forbid(unsafe_code) at lib.rs:31
- Move 8 (an earlier or later version): does not apply: all four baselines pin bdk-dev at the same
  commit 88a2202a, so there is no second version of this code; the nearest is the other
  implementation, which move 5 covers
- Move 9 (bounded checking): run /work/repro/move9.out: both orders over 4672 schedules, eight tree
  structures; they agree on all 24 all-success schedules, differ on 4264 others, and only the
  reordered one signs twice with one counter, on 1296
- Move 10 (concurrency): run /work/repro/heavy2.out: four threads contending on one FileStateStore
  directory got 32 counters, all 32 distinct, with 96 of the 128 attempts refused by the per-key
  lock; that refusal is the documented design (state.rs:227), and it makes the untested
  reserve-error path the common case under contention
- Move 11 (timing): does not apply: PIN-R4-net-wallet records constant_time_claim false, which
  policy/severity.yaml puts out of scope as timing-on-non-ct-pins
- Scan: the static scan of the crate, Clippy's correctness and suspicious lints over all targets,
  reported 0 lines to look at
- Beside: the lead on this pin was taken and closed without a filing: ChangeSet::merge
  (src/wallet/changeset.rs:157-190) does enforce its write-once rule with debug_assert! only, and the
  147-against-148 count confirms its test runs in the release profile only, but FND-031576 already
  reports that behaviour and REV-005763 has reviewed it
- Review: one independent reviewer with fresh context, one pass, returned MATERIAL with eleven items.
  It was right on the central one: the three tests as first written passed under the reordering too,
  because the recording store did not log its state() reads and the max_leaves pre-check
  short-circuits before calling state(). Logging that call, and capturing each log before the
  assertions that now read state(), makes them fail against the reordering, which is the run in
  /work/repro/check_order.out. Five further claims were wrong against the files and are corrected here: the
  assertion count (eleven, not twelve, six of them no-consumption), hashcover's FileStateStore uses
  in its regtest tests, hashcover's fifth trait method, MemoryStateStore::register's error path, and
  the model's reordered branch, which had consumed a counter after a failed signature and now gives
  4264 and 1296 where it gave 3894 and 1224. It also found "exit 0" quoted for Miri from a status
  after a pipe, which is tail's and not Miri's; the quoted test result replaces it
