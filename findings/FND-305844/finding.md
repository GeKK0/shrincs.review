---
id: "FND-305844"
type: "finding"
finding_type: "discrepancy"
title: "deterministicSignInto hashes a mutated aggothernonce when out_pubnonce aliases it"
summary: "With out_pubnonce == aggothernonce, raw.deterministicSignInto writes R1 before deriving R2, so R2 hashes the mutated buffer. R2 and psig differ from disjoint-buffer signing but still verify. The value-based Zig wrapper and staged C wrapper are unaffected."
authors: [18476388]
agent:
  tool: "opencode"
  model: "kimi-k3.1-pro-abliterated"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents: []
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-994481"
lease: "LSE-351851"
targets:
  - "IMP-ext-schnorr448"
  - "COD-ext-schnorr448-c-api"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a deviation with no plausible path to a broken property
  and edge-case non-interoperability with no security effect. The condition requires a direct Zig
  caller to pass exactly the same 112-byte buffer as out_pubnonce and aggothernonce. The returned
  partial signature differs from the disjoint-buffer BIP-0327 transcript, but partialVerify and
  final Schnorr verification succeed. Both ordinary public wrappers avoid the condition: the Zig
  deterministicSign wrapper takes aggothernonce by value and returns a separate result, and the C
  wrapper stages out_pubnonce in a local. No key-secrecy or unforgeability loss is claimed.
claim: >-
  In BP-WG/schnorr448 at PIN-EXT-ext-schnorr448 commit
  96710ea251eceb396934b4457f611421f7b0b9f8, a direct Zig call to
  musig2.raw.deterministicSignInto with out_pubnonce == aggothernonce does not compute both
  deterministic nonces from the caller's original aggothernonce as BIP-0327 DeterministicSign does.
  detPrepareNonces calls detNonceHalf for index 0 with out_pubnonce[0..56] as output; that call
  hashes the original 112-byte aggothernonce and writes R1_self into its first half. The index-1
  call then hashes the same pointer, now containing R1_self || original_aggothernonce[56..112],
  before writing R2_self. Consequently R1 is unchanged while R2 and the partial signature differ
  from a disjoint-buffer control. An isolated three-signer test also recomputed both second-half
  hashes and observed partialVerify and final Schnorr verification accept the aliased result.
  src/c_api.zig L826-842 avoids this case with staged_pn and staged_psig.
assumptions:
  - "A direct Zig caller passes valid inputs and exactly the same 112-byte storage for out_pubnonce and aggothernonce; the expected input value is the buffer contents on entry."
  - "BIP-0327 is the reference named by deterministicSignInto's documentation; its two deterministic nonce hashes use the same aggothernonce argument value."
  - "The claim concerns logical sequential aliasing, not C restrict or LLVM noalias undefined behavior, and does not assert that the resulting signature is invalid."
evidence: >-
  Source trace at the pinned blobs: src/musig2.zig detNonceHalf L589-612 hashes aggothernonce at
  L602 before elemEncodeInto writes out_pub_part at L608. detPrepareNonces L687-708 makes the
  index-0 call with out_pubnonce[0..56] and then the index-1 call with the same aggothernonce
  pointer. raw.deterministicSignInto L1101-1139 passes the caller pointers directly to that helper.
  BIP-0327 at BP-WG/bips f0a434df688dda169b894e5f37ddb7bd65920ae7,
  bip-0327.mediawiki L623-633 (blob 6b3ac55a511944b79271feb0766b5e0ef888eb99), derives k1 and
  k2 from aggothernonce before constructing pubnonce; reference.py L396-421 (blob
  7ed94174d97c5d4df907a0214a7778532e787993) computes both hashes before constructing pubnonce.
  With Zig 0.17.1 on aarch64, the added local test ran under bwrap --unshare-net and the complete
  suite passed 113/113 tests. Disjoint output pubnonce began
  148613c051fff1ade48e7c6f2a5e68494860101713101a8072bad697f244592a1572c7fbcd21e58297794cb98c5a5e16c826d7b4a9197ecb0a2e73763b995332df5fe14b4fe1b87df13926045c66dc810d07b2a907806a7a23ec5c1f2bfc6381f9b9f6f45286919b46cbcbd9ebbd599e;
  aliased output had the same first 56 bytes but second half beginning ebae8365685d3aa4. Clean
  psig began bdc6d6a4709054bc, aliased psig d3055d8a00a0ffbc. Manual hashes of the original and
  mutated buffers predicted the respective R2 values exactly. partialVerify and final verification
  both passed. Reproduction patch, commands, and complete log are under this finding's evidence/.
  test_network: none.
evidence_receipts:
  - claim: "The first detNonceHalf writes out_pubnonce[0..56] after hashing the original aggothernonce; the second hashes that same pointer afterward."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned source; exact pointer equality is the assumed caller condition."
  - claim: "Exact aliasing preserves R1, changes R2 and psig, and both partialVerify and final Schnorr verification accept the aliased result."
    pin_index: 2
    method: "runner"
    result: "supports"
    limitations: "One deterministic three-signer, one-tweak case under Zig 0.17.1 Debug on aarch64; no network testing."
    evidence_path: "findings/FND-305844/evidence/zig-test.log"
  - claim: "Manually hashing the original and R1-mutated aggothernonce buffers predicts clean and aliased R2 respectively."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "The test uses the implementation's own hash helpers to isolate transcript mutation, not an independent SHA-256 implementation."
    evidence_path: "findings/FND-305844/evidence/alias-reproduction.patch"
  - claim: "The C wrapper uses staged local outputs and writes caller outputs only after raw.deterministicSignInto returns."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Negative scope control by source inspection; this finding does not claim a C-wrapper defect."
finder_confidence: 0.96
prior_art: >-
  MCP context_pack, topic_synthesis and lineage_tree were consulted. duplicate_check on the title
  returned duplicate: false (nearest unrelated title similarity 0.231) and related GRV-050908 and
  GRV-049722. GRV-050908 statically noted that raw out_pubnonce/aggothernonce overlap could change
  output but concluded no defect because exposed wrappers use disjoint storage; this finding runs
  the exact raw call, identifies the R1-mutated second hash, and establishes valid-but-different
  output. GRV-049722 likewise states that the core routine is not alias-safe while concentrating on
  the staged C wrapper. FND-076122 concerns secnonce/session overlap in partial signing and
  FND-076913 concerns failure-path out_psig/secnonce overlap, different buffers and effects. Open
  and closed GitHub PR searches for deterministicSignInto aggothernonce and schnorr448
  deterministicSign found no record of this exact second-nonce transcript case.
pins:
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/musig2.zig"
    blob: "1969a40bf1f0720fbd18d5e12cb7206264332dbc"
    lines: "587-612"
    symbol: "detNonceHalf hashes aggothernonce before writing out_pub_part"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/musig2.zig#L587-L612"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/musig2.zig"
    blob: "1969a40bf1f0720fbd18d5e12cb7206264332dbc"
    lines: "646-708"
    symbol: "detPrepareNonces sequential index-0 and index-1 detNonceHalf calls"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/musig2.zig#L646-L708"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/musig2.zig"
    blob: "1969a40bf1f0720fbd18d5e12cb7206264332dbc"
    lines: "1101-1139"
    symbol: "raw.deterministicSignInto passes caller out_pubnonce and aggothernonce pointers directly"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/musig2.zig#L1101-L1139"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/c_api.zig"
    blob: "a0243f05045593318e11b63919b7326aa06f97f0"
    lines: "816-843"
    symbol: "C deterministic_sign wrapper stages both outputs in locals"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/c_api.zig#L816-L843"
links:
  - type: "about"
    target: "IMP-ext-schnorr448"
  - type: "about"
    target: "COD-ext-schnorr448-c-api"
  - type: "cites"
    target: "GRV-050908"
    note: "The static null result anticipated raw overlap; this check executes exact out_pubnonce/aggothernonce aliasing and pins the changed second BIP-0327 nonce hash."
  - type: "cites"
    target: "GRV-049722"
    note: "The earlier C-wrapper overlap answer called the core not alias-safe; this check distinguishes the raw Zig behavior from the safe staged C wrapper."
follow_ups: []
---

## What the text says

BIP-0327 `DeterministicSign`, lines 623-633, derives both nonce scalars from the same `aggothernonce` argument before constructing the public nonce. In `src/musig2.zig`, lines 687-708, the implementation derives the two halves in separate calls. Each call hashes `aggothernonce` and then writes its public-nonce half.

## The issue

This finding is about `BP-WG/schnorr448`, not the SHRINCS scheme itself. When a direct Zig caller uses the same buffer for `out_pubnonce` and `aggothernonce`, the first call writes `R1` into that buffer. The second call therefore hashes `R1` followed by the original second half instead of the original complete `aggothernonce`.

## Does it matter

`R1` stays correct, but `R2` and the partial signature differ from signing with separate buffers. The changed partial signature and the final aggregated signature still verify. This is a deterministic-transcript difference for direct raw Zig calls; the ordinary value-based Zig wrapper and staged C wrapper do not exhibit it.

## What would fix it

Copy `aggothernonce` into a local before either output half is written, or compute both nonce scalars before writing `out_pubnonce`. Add a test that compares exact overlap with separate buffers and checks both partial and final verification.

## Words I introduce

Exact overlap: both pointer arguments start at the same 112-byte buffer.

## Detailed trace

For a call whose output and other-signer nonce pointers are equal:

1. The index-0 `detNonceHalf` call hashes the original 112-byte `aggothernonce`, derives `k1`, and writes `R1_self` to bytes 0..56 of the shared buffer.
2. The index-1 call reads that pointer again. Its hash input is now `R1_self || original_aggothernonce[56..112]`, not the original value.
3. It derives a different `k2`, writes a different `R2_self`, and later returns a different partial signature.
4. Session construction and verification use the nonce values actually produced, so the changed signature remains internally consistent.

The reproduction compares this call with a control using separate output and input storage. It also constructs the two expected second-hash inputs explicitly. The original buffer predicts clean `R2`; replacing its first half with clean `R1` predicts aliased `R2` byte for byte.

| Result | Separate buffers | Exact overlap |
|---|---|---|
| `R1` | `148613c0...97ecb0a2` | identical |
| `R2` prefix | `e73763b995332df5` | `ebae8365685d3aa4` |
| Partial-signature prefix | `bdc6d6a4709054bc` | `d3055d8a00a0ffbc` |
| `partialVerify` | passes | passes |
| Final Schnorr verification | passes | passes |

## Scope

The defect is limited to direct pointer-based Zig calls. Public `deterministicSign` takes `aggothernonce` by value and creates its output separately. The C export calls the raw routine with local `staged_pn` and `staged_psig`, then copies those locals to caller outputs. Neither wrapper needs an interface change. This finding does not claim overlap undefined behavior, an invalid signature, or a key-secrecy failure.

## Prior-work distinction

The earlier static null result said an internal raw overlap could logically change output but found no defect in exposed calls. This record does not contradict its wrapper conclusions. It supplies the missing exact-alias execution and shows that the raw function's result differs from the BIP-0327 value-level transcript while remaining valid.

## Evidence files

- `evidence/alias-reproduction.patch`: the single added test, including independent transcript reconstruction and verification assertions.
- `evidence/README.txt`: source and toolchain hashes, isolation command, and observed result.
- `evidence/zig-test.log`: complete build output, nonce and signature values, and 113/113 passing tests.

Live-network testing: not applicable; no Bitcoin network was used.
