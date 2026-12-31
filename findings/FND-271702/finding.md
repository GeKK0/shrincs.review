---
id: FND-271702
type: finding
title: Message PRF allocation failure skips key scrubbing and has no fallible variant
summary: 'On a no_std target, allocator failure in prf_msg_sl or prf_msg_sf''s Vec::with_capacity cannot return an error: it enters the allocation-error/panic handler or aborts before key.fill(0), leaving the copied sk_prf in stack memory or SRAM. The crate exposes no fallible variant.'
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
task: TASK-979252
lease: LSE-313627
finding_type: impl-bug
claim: At R4, crates/shrincs/src/hash.rs prf_msg_sl (L240-252) and prf_msg_sf (L255-275) copy sk_prf into key before an infallible Vec::with_capacity; if the allocator fails, control enters the allocation-error handler (the target panic handler on no_std, or abort) and never executes key.fill(0), while neither these helpers nor the crate Error enum offer a fallible variant.
targets:
- COD-net-wallet-message-hashes
- IMP-net-wallet
claimed_severity: low
severity_argument: On a no_std target, allocator failure occurs after sk_prf has been copied into the local 64-byte key array and before key.fill(0); control enters the target panic handler or aborts, so the copy remains in stack memory or SRAM while the platform halts, aborts or resets, and an embedded reset need not clear SRAM. No fallible API lets the caller avoid this. This is a defence-in-depth secret-hygiene defect in the same class as FND-163848, not a break of signature unforgeability.
assumptions:
- A no_std target whose global allocator can return failure, with a target panic handler that halts, aborts or resets, as embedded targets commonly do.
- The relevant divergent path is allocator failure; capacity overflow from parts.len() + 1 or + 2 requires a slice near isize::MAX in size and is not reachable from the pinned callers.
- SHRINCS.md lines 1233-1234 apply to secret inputs copied by the message PRF helpers as well as the other hash helpers that handle sk_seed.
evidence: 'Pinned files read at PIN-R4-net-wallet (shrincsnet/bdk-dev 88a2202a87c4cce92db474c5c0c4997ada2d4cab), blobs recomputed with git hash-object: crates/shrincs/src/hash.rs blob 12023b83558dad81d2de04f46b3ab829cfb35bd2 (L214-275: prf_msg_sl copies sk_prf into key at L241-242 then Vec::with_capacity at L243; key.fill(0) at L247; prf_msg_sf copies at L262-263, allocates at L265, wipes at L270; hmac_sha256 at L215-237 is non-allocating and has one return at L236); crates/shrincs/src/lib.rs blob c5267090cc03f4cbd3c64c1db4fcd3c5fb138258 (L30-38 no_std plus unconditional extern crate alloc; L92-109 Error enum has no allocation variant; L560-620 sign returns Result<Vec<u8>, Error> but does not catch allocation failure); crates/shrincs/src/stateless.rs blob 54200a8982b0dfc4144072e2091a06c1ded0d79d (L223-246 calls prf_msg_sl and returns no Result); crates/shrincs/README.md blob cb6583e87daa56650ef800c12413b3a87be66d97 (L57-63 best-effort scrubbing only); crates/shrincs/Cargo.toml blob 3fa0ed93b4472eebaf529f2714be66d28b17f9d1
  (L12-17 std optional, alloc unconditional). Specification read at PIN-R4-bip-src (SHRINCS/shrincs-bip aba7b302fbd97059a52f06c3feb2acde9d3f56e0), SHRINCS.md blob 63d6e69c432cb5bc8dff6589069e332be7ff48c8 (L1224-1234, especially L1234 "Inputs should not be copied in memory unless securely erased afterwards"); the same text is at PIN-R4-bip bip-XXXX.md blob 1269d9fabe800d835f1cec0a09066c6c3a4cb763 L1224-1234. Compiled behavior checks with rustc 1.85.1 on x86_64-unknown-linux-gnu: (1) a standalone std binary with a GlobalAlloc returning null and catch_unwind around Vec::with_capacity printed "memory allocation of 80 bytes failed" and aborted with exit 134 under both default panic=unwind and -C panic=abort, without reaching the following key.fill(0); (2) a standalone no_std staticlib with a failing GlobalAlloc, a #[panic_handler] calling a C marker, -C panic=abort, and a probe with the same key-then-Vec::with_capacity order reached the panic handler (marker printed, exit 42) rather than returning
  an error; objdump showed __rust_alloc_error_handler -> __rdl_oom -> core::panicking::panic_nounwind_fmt -> rust_begin_unwind -> the crate panic handler, with __rust_alloc_error_handler_should_panic = 0; (3) rustc -C panic=unwind on that no_std staticlib failed with "unwinding panics are not supported without std", so stable no_std does not unwind and the target panic handler decides halt/abort. These tests reproduce the Vec::with_capacity failure pattern rather than compiling the pinned crate itself.'
finder_confidence: 0.9
prior_art: 'GRV-169413, GRV-139718 and GRV-131257 already note that key has no Drop guard and that Vec allocation failure skips key.fill(0), and treat the default abort as harmless or out of practical scope; GRV-113047 notes the same early-exit gap; FND-163848 records the normal-return unscrubbed HMAC engine, inner digest and out tail and the black_box caveat; FND-177795 records that the PRF helpers allocate on signing while h_msg helpers stream. This check differs by testing the no_std allocation path: on no_std the allocation error enters the target panic handler (or aborts only when that handler does), not only the std abort, no fallible variant exists in the crate API, and the skipped wipe leaves the copied sk_prf contrary to the specification''s erasure rule. I do not treat the earlier null results'' default-abort rationale as covering the no_std panic-handler path.'
pins:
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/hash.rs
  blob: 12023b83558dad81d2de04f46b3ab829cfb35bd2
  lines: 240-275
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/hash.rs#L240-L275
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/hash.rs
  blob: 12023b83558dad81d2de04f46b3ab829cfb35bd2
  lines: 214-237
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/hash.rs#L214-L237
- pin: PIN-R4-net-wallet
  path: crates/shrincs/README.md
  blob: cb6583e87daa56650ef800c12413b3a87be66d97
  lines: 57-63
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/README.md#L57-L63
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/lib.rs
  blob: c5267090cc03f4cbd3c64c1db4fcd3c5fb138258
  lines: 92-109
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/lib.rs#L92-L109
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/lib.rs
  blob: c5267090cc03f4cbd3c64c1db4fcd3c5fb138258
  lines: 30-38
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/lib.rs#L30-L38
- pin: PIN-R4-net-wallet
  path: crates/shrincs/Cargo.toml
  blob: 3fa0ed93b4472eebaf529f2714be66d28b17f9d1
  lines: 12-17
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/Cargo.toml#L12-L17
- pin: PIN-R4-net-wallet
  path: crates/shrincs/src/stateless.rs
  blob: 54200a8982b0dfc4144072e2091a06c1ded0d79d
  lines: 223-246
  permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/crates/shrincs/src/stateless.rs#L223-L246
- pin: PIN-R4-bip-src
  path: SHRINCS.md
  blob: 63d6e69c432cb5bc8dff6589069e332be7ff48c8
  lines: 1224-1234
  permalink: https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/SHRINCS.md#L1224-L1234
links:
- type: about
  target: COD-net-wallet-message-hashes
- type: cites
  target: GRV-169413
- type: cites
  target: FND-163848
- type: cites
  target: GRV-131257
- type: cites
  target: GRV-139718
- type: cites
  target: GRV-113047
- type: cites
  target: FND-177795
---

# Message PRF allocation failure skips key scrubbing and has no fallible variant

## What the text says

The specification's implementation notes (SHRINCS.md, lines 1233-1234) say secret inputs should not be copied in memory unless the copy is securely erased afterwards. The wallet crate says (crates/shrincs/README.md, line 61) secret material is scrubbed only on a best-effort basis.

## The issue

This is about the wallet crate, not the scheme's arithmetic. In crates/shrincs/src/hash.rs, prf_msg_sl (lines 240-252) and prf_msg_sf (lines 255-275) copy sk_prf into a 64-byte key array, then call Vec::with_capacity, which returns no error. On allocation failure, control enters the allocation-error handler or target panic handler before key.fill(0), and no fallible variant exists.

## Does it matter

An embedded no_std signer under memory pressure loses the pending signature call before the copy is wiped. The 64-byte copy of sk_prf remains in stack memory or SRAM after the panic or abort; a microcontroller halt or reset need not clear SRAM. Callers cannot handle the failure as an error.

## What would fix it

Allocate the parts vector before copying sk_prf into key, or stream the parts directly as h_msg_sl and h_msg_sf do; alternatively hold key in a wrapper whose drop wipes it. Provide a fallible variant returning an error.

## Words I introduce

allocation-error handler: the Rust routine invoked when Vec allocation returns no memory; panic handler: the target routine that runs on panic; fallible variant: an entry point that returns an error instead of diverging; SRAM: static RAM on a microcontroller; global allocator: the allocator implementation linked into a Rust binary.

# Working notes — LSE-313627 / TASK-979252 (ASK-021793)

Baseline R4. Target: COD-net-wallet-message-hashes. Lead: behavior of the message PRF helpers when the `parts` Vec allocation fails on no_std, and whether a fallible variant exists.

## Sources checked (blobs recomputed with `git hash-object`)

- `PIN-R4-net-wallet` (`shrincsnet/bdk-dev` at `88a2202a87c4cce92db474c5c0c4997ada2d4cab`):
  - `crates/shrincs/src/hash.rs` — blob `12023b83558dad81d2de04f46b3ab829cfb35bd2`
    - `hmac_sha256` L215-237; `prf_msg_sl` L240-252; `prf_msg_sf` L255-275; `merkle_root_and_path` L296-320.
  - `crates/shrincs/src/lib.rs` — blob `c5267090cc03f4cbd3c64c1db4fcd3c5fb138258`
    - L30-38 (`#![no_std]`, `extern crate alloc`, optional std); L92-109 (Error enum); L476-482 (SecretKey Drop); L536-620 (sign/sign_with_limit, calls to prf_msg_sf/prf_msg_sl).
  - `crates/shrincs/src/stateless.rs` — blob `54200a8982b0dfc4144072e2091a06c1ded0d79d`
    - L223-246 `slh_dsa_sign` builds `parts` Vec L235 and calls `prf_msg_sl` L241; L249-280 `slh_dsa_verify` builds `parts` Vec L260.
  - `crates/shrincs/README.md` — blob `cb6583e87daa56650ef800c12413b3a87be66d97`
    - L57-63, especially L61 "secret material is scrubbed on a best-effort basis only".
  - `crates/shrincs/Cargo.toml` — blob `3fa0ed93b4472eebaf529f2714be66d28b17f9d1`
    - L12-17: `hashes` default-features false; `default = ["std"]`; `std = ["hashes/std"]`.
- `PIN-R4-bip-src` (`SHRINCS/shrincs-bip` at `aba7b302fbd97059a52f06c3feb2acde9d3f56e0`):
  - `SHRINCS.md` — blob `63d6e69c432cb5bc8dff6589069e332be7ff48c8`
    - L1224-1234 Implementation Notes; L1234 "Inputs should not be copied in memory unless securely erased afterwards."
- `PIN-R4-bip` (`SHRINCS/bips` at `7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de`):
  - `bip-XXXX.md` — blob `1269d9fabe800d835f1cec0a09066c6c3a4cb763`
    - same L1224-1234.

## Static findings

`prf_msg_sl` (hash.rs L240-252):

```
240 pub fn prf_msg_sl(sk_prf: &Node, opt_rand: &Node, parts: &[&[u8]]) -> Node {
241     let mut key = [0u8; 64];
242     key[..N].copy_from_slice(sk_prf);
243     let mut all: alloc::vec::Vec<&[u8]> = alloc::vec::Vec::with_capacity(parts.len() + 1);
244     all.push(opt_rand);
245     all.extend_from_slice(parts);
246     let out = hmac_sha256(&key, &all);
247     key.fill(0);
248     core::hint::black_box(&key);
249     let mut r = [0u8; N];
250     r.copy_from_slice(&out[..N]);
251     r
252 }
```

`prf_msg_sf` (hash.rs L255-275) has the same shape: key built L262-263, `Vec::with_capacity(parts.len() + 2)` L265, pushes/extend L266-268, hmac L269, `key.fill(0)` L270, black_box L271.

- Neither wrapper returns an error type: both are `-> Node` (`[u8; 16]`).
- `hmac_sha256` (L215-237) takes `&[u8; 64]` and returns `[u8; 32]`, does not allocate, and has one return at L236.
- `Vec::with_capacity` is infallible in Rust's API; on allocator failure it calls `alloc::alloc::handle_alloc_error` (`__rust_alloc_error_handler`), and cannot return an error to the caller.
- `lib.rs` Error enum L92-109 has six variants, none for allocation failure. `sign`/`sign_with_limit` return `Result<Vec<u8>, Error>` but do not wrap allocation failures.
- `stateless.rs` `slh_dsa_sign` L223-246 returns `()`; its own `parts` Vec is at L235 and calls `prf_msg_sl` at L241. So on the stateless caller path, an allocation failure could occur even before reaching `prf_msg_sl`; at the helper level the failure occurs at L243 after `key` holds `sk_prf`.
- `stateless.rs` `slh_dsa_verify` L260 also allocates `parts` Vec even though `h_msg_sl` streams (that is FND-177795's subject).

## Compiled checks (rustc 1.85.1, x86_64-unknown-linux-gnu)

Standalone probes written for this check reproduce the pinned `Vec::with_capacity` failure pattern, not the full pinned crate (the pinned crate was not built; static source is enough for the code path). The probes are not pinned source files; the pinned code they model is `crates/shrincs/src/hash.rs` L240-275, blob `12023b83558dad81d2de04f46b3ab829cfb35bd2`.

### 1. std binary with failing allocator

A `GlobalAlloc` that returns null when a static flag is set; the probe creates `key=[0xAA;64]`, sets the flag, calls `Vec::<&[u8]>::with_capacity(extra+1)` inside `catch_unwind`, then `key.fill(0)` and a static scrubbed flag.

Result under `rustc -O` (default panic=unwind):

```
start
[alloc] FAIL size=80
memory allocation of 80 bytes failed
Aborted (core dumped)   exit=134
```

Same with `-C panic=abort` (exit 134). `catch_unwind` did not catch anything and `scrubbed` was never set: the std `handle_alloc_error` default aborts rather than unwinding.

### 2. no_std staticlib with failing allocator

`#![no_std]`, `extern crate alloc`, failing `GlobalAlloc`, `#[panic_handler]` calls a C `marker()` which prints and exits 42. Built as a staticlib with:

```
rustc --crate-type=staticlib -C panic=abort -O <probe>.rs -o <probe>.a
gcc <caller>.c <probe>.a -o <probe>
./<probe>
```

Result:

```
before
PANIC_HANDLER_REACHED
exit=42
```

So on no_std the allocation-error path reached the target panic handler; it did not return an error, and the code after `Vec::with_capacity` (`key.fill(0)`) did not run.

Disassembly (`objdump -d -C`) shows the chain:

- `__rust_alloc_error_handler` (0x5360) -> `__rdl_oom` (0x5b10)
- `__rdl_oom` reads `__rust_alloc_error_handler_should_panic` (0 in this build) and calls `core::panicking::panic_nounwind_fmt` (0x42f0) via GOT
- `panic_nounwind_fmt` calls `rust_begin_unwind` (0x52b0), which calls the crate's `#[panic_handler]` (marker).

`rustc -C panic=unwind` on the no_std staticlib fails on this host:

```
error: unwinding panics are not supported without std
```

So on stable no_std the allocation failure is a non-unwinding panic to the target panic handler (which on embedded targets usually halts, loops, aborts or resets); on std the default handler aborts. Either way the helper never returns, never returns an error, and never executes `key.fill(0)`.

## Prior records and relationship

- GRV-169413 (TASK-977057): asks whether key/ipad/opad have RAII zeroization or unwind tests; concludes no guard/tests but "no reachable panic path (Vec OOM aborts)".
- GRV-139718 (TASK-962108, already-known): audits ASK-017078; says default Rust OOM calls `handle_alloc_error` and aborts, capacity overflow unreachable, and treats the `Vec` panic key-clear gap as already recorded (GRV-113047/GRV-113846).
- GRV-131257 (TASK-957201): says yes in principle, key wiped by ordinary statement not drop guard; "allocation failure in Rust aborts by default"; also notes "in a build where the handler panics and panics unwind, the frame is abandoned with sk_prf in key"; admits the crate's panic/allocation-error configuration was not read.
- GRV-113047 (TASK-123941): says helpers infallible, notes only conceivable early exit is Vec allocation panic/abort after key built which skips key.fill(0), "treated as out of practical scope".
- FND-163848: normal-return unscrubbed HashEngine midstates, inner, out tail; README best-effort disclaimer; black_box caveat.
- FND-177795: prf_msg_sl/sf allocate, h_msg_sl/sf stream; verify stateless allocates.

Difference from prior records: the lead specifically asks about a **no_std** target. Testing with rustc 1.85.1 shows the no_std allocation-error path enters the target panic handler (`__rdl_oom` -> `panic_nounwind_fmt` -> `rust_begin_unwind`), not merely the std abort those records assume. There is no fallible variant. The spec's erasure rule (SHRINCS.md L1234) is not met on that path because `key` holds a copy of `sk_prf` when allocation fails and no wipe executes. The earlier null results treated this as harmless/out of scope; this record reports it at low severity as a secret-hygiene defect, consistent with FND-163848's low severity.

## Notes for next reader

- The `key` copy of `sk_prf` is only one copy; `sign_with_limit` also copies `sk_prf` at lib.rs L572 (FND-021005) and `SecretKey` owns its own copy.
- On the stateless caller path `slh_dsa_sign` allocates its own `parts` Vec at stateless.rs L235 before calling `prf_msg_sl`, and `sign_with_limit` allocates `sig` at lib.rs L581 before that; an OOM could therefore happen even earlier than the helper's own Vec. The helper-level defect is independent: it copies `sk_prf` before its own allocation and has no fallible API.
- If the panic handler on a target loops forever (as in an earlier no_std probe whose panic handler loops forever), the test hangs and the key remains in live SRAM; observed timeout in first run. The second probe used a C marker to make the panic-handler entry observable.
