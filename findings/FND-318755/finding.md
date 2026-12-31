---
id: "FND-318755"
type: "finding"
title: "context_randomize mixes the old offset into the comb blind but sets the ecmult_const blind from seed32 alone"
summary: "In the libsecp521r1 tree bundled with the Hashstone node, one randomize call keeps old state in the comb blind but rebuilds the ecmult_const blind from the latest seed only. A repeated seed leaves that blind fixed; the README promises trace-to-trace variation without saying seeds must differ."
authors: [7247459]
agent:
  tool: "claude-code"
  model: "claude-opus-5-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-161058"
lease: "LSE-366320"
targets:
  - "COD-hashstone-pr6-p521-subtree"
finding_type: "docs"
claimed_severity: "informational"
severity_argument: >-
  Row informational in policy/severity.yaml: a concrete, actionable documentation defect in a pinned baseline
  implementation that can plausibly confuse an implementer. Point by point: (1) the vendored README (L76-78) tells
  callers that periodic re-randomization gives trace-to-trace variation of the ecmult_const blinding and the public
  header (L348-351) states no condition on seed32; (2) the code rebuilds that blinding from the latest seed32 alone
  (p521_impl.h L799-815), so the promised variation needs a seed different from the previous call's, a condition no
  pinned text states; (3) the same call keeps prior state in the generator comb blind (ecmult_gen_impl.h L139-164), so
  a caller who learns the behaviour from one path is wrong about the other; (4) the fix is a one-line documentation
  change or one extra absorb. Not low: low needs a deviation from a requirement, and no pinned text requires the
  ecmult_const blind to carry state; computed results are unchanged (test_verify.c L1495-1511 compare every
  randomized output with an unblinded context), and the pin sets constant_time_claim false, so no leakage claim is
  made. Escalation check, done: libsecp521r1 at 5576d1da randomizes only the comb blind (p521_impl.h L751-758) and
  has no ecmult_const blind to disagree; hashstone-r2 50004e9 carries the identical p521_impl.h blob 29479f18; the
  net-node P-521 code (src/crypto/p521.cpp at d8b78453) and test_framework/p521.py have no blinding; Core's
  P521Verify uses the never-randomized static context. None computes a wrong result.
claim: >-
  At bitcoin-hashstone/bitcoin 99618baa373ec6071356d464ae70a91950b965db, secp521r1_context_randomize(ctx, seed32)
  (src/secp521r1/p521/src/p521_impl.h L820-826) first calls p521_ecmult_gen_blind, which hashes the 16-byte tag, the
  previous scalar_offset (66 bytes) and seed32 (ecmult_gen_impl.h L139-146) and so moves the comb blind even when the
  seed repeats, then calls p521_ecmult_const_blind_set (p521_impl.h L784-818), which hashes only seed32 under the
  libp521/v4 tag ctx/ecmult-const-blind (L799-801) and overwrites scalar_blind and z_blind without reading their old
  values. Under a repeated seed32 (a stuck or weak random source), every call and every restart installs the same
  ecmult_const blind, and a weak seed after a strong one replaces the strong blind, while the comb blind keeps the
  earlier state. The vendored README (src/secp521r1/p521/README.md L76-78) presents this blinding as refreshed by
  periodic re-randomization for trace-to-trace variation, without stating that each seed must differ; the public
  header declares the function (secp521r1.h L348-351) with no text on seed32.
assumptions:
  - "Static reading of the pinned files, plus an own Python model of the two derivations; no upstream code was built or run."
  - "The library files read were compared by git blob ID with the pin manifest: p521_impl.h 29479f18, ecmult_gen_impl.h 4aff7f1c, ecmult_const.h ccc9730a, secp521r1.h 27a684b3, README bc73d877 (README fetched at the pinned commit)."
  - "No claim is made about power or timing leakage; the claim is about which inputs each blinding state is computed from, compared with what the README tells callers."
evidence: >-
  p521_impl.h (blob 29479f18) L784-818 p521_ecmult_const_blind_set: NULL seed clears and disables (L785-793); else
  p521_shake256_v4_init(tag ctx/ecmult-const-blind, out_len 82), one frame of seed32, v4_finish (L799-801); 128-bit
  scalar_blind from bytes 0-15 with bit 127 forced (L803-810); z_blind from bytes 16-81 mod p (L812-814); no read of
  the old blind. L820-826 secp521r1_context_randomize calls p521_ecmult_gen_blind then p521_ecmult_const_blind_set
  with the same seed32. ecmult_gen_impl.h (blob 4aff7f1c) L139-146 absorbs b66(previous scalar_offset) and seed32;
  L162-164 install scalar_offset = diff - b. ecmult_const.h (blob ccc9730a) L17-21: the blind is scalar_blind[4],
  z_blind and enabled, no history field. Consumers of the ecmult_const blind: tweak_mul (p521_impl.h L776), ECDH
  (modules/ecdh/main_impl.h L71), ElligatorSquared XDH (modules/ellsq/main_impl.h L436), silent payments
  (modules/silentpayments/main_impl.h L76, L119). evidence/blind_chain_model.py (own code, python3 -I, standard
  library, output in evidence/blind_chain_model.out) models both derivations from the source text: with seed
  0x00 x 32, three randomize calls on each of two fresh contexts and one call after a different seed give one
  ecmult_const squeeze (digest 05c625f3c729a73e) and one scalar_blind for all seven calls, while the comb squeeze takes
  three distinct values per context, repeats the same three on the second context, and differs after the other seed.
finder_confidence: 0.9
prior_art: >-
  No record or open PR reports that the ecmult_const blind ignores prior state. Searched 2026-12-29: duplicate_check on
  the draft title and claim (not a duplicate; nearest 0.26, LEAD-auto-GRV-081855-2, an open question whether
  documentation says randomize mixes the previous comb state at 5576d1da); MCP search for the const-blind setter with
  seed, chain, previous and replace; local record search on ecmult_const_blind_set, ctx/ecmult-const-blind,
  low-entropy, constant seed, fresh context and boot; open PRs on ecmult_const_blind and context_randomize (232493 and
  232501 concern unrandomized signing and keypair_tweak_add). Nearest records, each read: GRV-109197 and GRV-119833
  (comb blind accumulates prior state; first step from the default is seed-only) and GRV-083261 (fresh contexts are
  unblinded, fixed seeds give fixed values) are all at libsecp521r1 5576d1da, where randomize touches only the comb
  blind; GRV-184277 and GRV-116140 record that ecmult_const had no blinding at that pin. GRV-125882 checks zero
  handling of z_blind in the same setter at this pin and GRV-120878 notes the setter's SHAKE256, neither its inputs.
  FND-109847 (unblinded fresh contexts undocumented) and FND-121768 (no test of chained re-blinding) concern the comb
  blind. This finding is about the blind added in the 12-commit delta and its replace-not-accumulate update.
pins:
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/src/p521_impl.h"
    blob: "29479f18c197f1da6e1aa32b99e9f9f96c8ca56f"
    lines: "784-826"
    symbol: "p521_ecmult_const_blind_set (seed32-only v4 hash, L799-801) and secp521r1_context_randomize (L820-826)"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/src/p521_impl.h#L784-L826"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "114-173"
    symbol: "p521_ecmult_gen_blind: previous scalar_offset absorbed with seed32 (L139-146)"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/src/ecmult_gen_impl.h#L114-L173"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/src/ecmult_const.h"
    blob: "ccc9730a2d4ddd303f7ecd410057f0826e285a57"
    lines: "17-21"
    symbol: "p521_ecmult_const_blind struct: scalar_blind, z_blind, enabled"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/src/ecmult_const.h#L17-L21"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/include/secp521r1.h"
    blob: "27a684b3e145fb9591e338825a908729c7ea1614"
    lines: "348-351"
    symbol: "secp521r1_context_randomize declaration, no description of seed32"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/include/secp521r1.h#L348-L351"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/src/test_verify.c"
    blob: "bf33547e063b5abdedb3700828dc5db60ba3b97b"
    lines: "1495-1511"
    symbol: "re-randomize loop with seeds 0x11, 0x52, 0x93 repeated per scalar; compares outputs only"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/src/test_verify.c#L1495-L1511"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/script/p521.cpp"
    blob: "b67947398fbf1a52fb771aba90e1132b339bd25b"
    lines: "23-33"
    symbol: "P521Verify on secp521r1_context_static"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/script/p521.cpp#L23-L33"
links:
  - type: "about"
    target: "COD-hashstone-pr6-p521-subtree"
  - type: "about"
    target: "TASK-161058"
  - type: "cites"
    target: "GRV-109197"
    note: "Answers the task question for the comb blind at the same ecmult_gen_impl.h blob: the first randomize from the default depends on seed32 alone, later calls accumulate. This finding shows the ecmult_const blind set by the same call never accumulates."
  - type: "cites"
    target: "GRV-083261"
    note: "Executed: fresh contexts are unblinded and fixed seeds give fixed comb values. This finding extends the check to the second blind added in the hashstone delta."
  - type: "cites"
    target: "GRV-125882"
    note: "Same setter at this pin, zero handling of z_blind only; this finding is about which inputs the setter hashes."
evidence_receipts:
  - pin_index: 0
    method: source
    result: supports
    claim: "p521_ecmult_const_blind_set (L784-818) hashes only seed32 under tag ctx/ecmult-const-blind (L799-801) and overwrites scalar_blind and z_blind without reading them; randomize (L820-826) calls it after the comb update with the same seed32."
    limitations: "Source reading of the pinned blob; behaviour under VERIFY or other build options was not compiled."
  - pin_index: 1
    method: source
    result: supports
    claim: "p521_ecmult_gen_blind absorbs the previous scalar_offset (L140) with seed32 (L144) and installs diff - b (L162-164), so the comb blind keeps prior state while the ecmult_const blind does not."
    limitations: "Source reading; the comb behaviour itself is already on record at the same blob."
  - pin_index: 0
    method: runner
    result: supports
    claim: "Own model blind_chain_model.py: seed 0x00*32, three calls on each of two fresh contexts and one after a different seed give one ecmult_const squeeze (05c625f3c729a73e) for all seven, while comb squeezes are three distinct values per context, identical across contexts."
    limitations: "Models the derivations with hashlib SHAKE256 from the source text; does not run the C library, so digests are not cross-checked against it. The no-prior-state result is structural and read from the source."
    evidence_path: "findings/FND-318755/evidence/blind_chain_model.py"
  - pin_index: 3
    method: source
    result: supports
    claim: "The public declaration of secp521r1_context_randomize (L348-351) carries no comment, so no pinned header text states that seed32 must differ between calls for the ecmult_const blind to change."
    limitations: "README text is cited in the body at the pinned commit; it is not in the pin manifest's path list."
---

## What the text says

The libsecp521r1 README bundled in bitcoin-hashstone/bitcoin (src/secp521r1/p521/README.md, lines 76-78) says that ecmult_const gets a 128-bit scalar blind and a projective coordinate blind when the context is randomized, and advises re-randomizing periodically for trace-to-trace variation. The header (secp521r1.h, lines 348-351) says nothing about seed32.

## The issue

This concerns the P-521 library bundled with the Hashstone node, not SHRINCS. One call of secp521r1_context_randomize updates two blinds differently. The comb blind hashes the previous scalar offset with seed32 (ecmult_gen_impl.h, lines 139-164), so a repeated seed still changes it. The ecmult_const blind hashes seed32 alone (p521_impl.h, lines 799-815). A repeated seed leaves it unchanged, and a weak seed after a strong one discards the strong value. The README's variation therefore needs a new seed each time, which no text says.

## Does it matter

Computed results never change, and consensus verification uses the unrandomized static context. Callers of ECDH, ElligatorSquared XDH, silent payments or tweak multiplication on a device with a stuck random source who follow the README get the same ecmult_const blind on every call and every restart, while the comb blind keeps moving.

## What would fix it

Absorb the previous ecmult_const blind into its hash, as the comb blind does with its old offset, or document that each call needs a fresh seed and that the ecmult_const blind depends only on the latest seed.

## Words I introduce

- comb blind: the scalar offset, point offset and projective factor that p521_ecmult_gen_blind keeps for generator multiplication.
- ecmult_const blind: the 128-bit scalar_blind and z_blind that p521_ecmult_const_blind_set stores for variable-base multiplication.
- weak seed, stuck random source: a seed32 with little entropy, or the same seed32 returned on every call.

## Answer to the task question

The task asks whether mixing the previous scalar_offset with seed32 in p521_ecmult_gen_blind keeps enough blinding
entropy when a device boots from the default state with a constant or low-entropy seed. It does not add any: the default
scalar_offset is the public constant diff - 1 (ecmult_gen_impl.h L127-137), so the first randomize after each boot
depends on seed32 alone and a constant seed installs the same comb blind on every boot; further calls with the same seed
walk the same deterministic chain on every boot. Entropy only accumulates across calls whose seeds carry it. This is
already on record at the same `ecmult_gen_impl.h` blob (4aff7f1c, identical in PIN-EXT-ext-hashstone-crypto and
PIN-EXT-ext-libsecp521r1): GRV-109197 (first step from the default is seed-only; later steps accumulate), GRV-083261
(executed: after a reset, a fixed seed gives the same values as on a fresh context), GRV-076555 (repeated seed ratchets).
The model run below reproduces it (the comb column repeats identically on the second boot).

At this pin, though, `secp521r1_context_randomize` also sets a second blind that did not exist at 5576d1da, and that
blind does not mix in anything old. That is the finding.

## Evidence

Source, at `bitcoin-hashstone/bitcoin` 99618baa373ec6071356d464ae70a91950b965db:

- `src/secp521r1/p521/src/p521_impl.h` L784-818, `p521_ecmult_const_blind_set`: a NULL seed clears the blind and sets
  `enabled = 0` (L785-793). Otherwise it runs `p521_shake256_v4_init(&st, "ctx/ecmult-const-blind", 22, 82)`, one
  `p521_shake256_v4_write_frame(&st, seed32, 32)` and `p521_shake256_v4_finish` (L799-801), takes `scalar_blind` from
  bytes 0-15 as little-endian words with bit 127 forced (L803-810) and `z_blind` from bytes 16-81 mod p, with zero
  replaced by one (L812-814). Nothing reads the old `b->scalar_blind` or `b->z_blind`.
- Same file L820-826: `secp521r1_context_randomize` calls `p521_ecmult_gen_blind(&ctx->ecmult_gen_ctx, seed32)` and then
  `p521_ecmult_const_blind_set(&ctx->ecmult_const_blind, seed32)`.
- `src/secp521r1/p521/src/ecmult_gen_impl.h` L139-146: `keydata = b66(scalar_offset)` is absorbed between the tag and the
  seed; L162-164 store `scalar_offset = diff - b`. The comb blind therefore depends on every earlier seed.
- `src/secp521r1/p521/src/ecmult_const.h` L17-21: the blind holds `scalar_blind[4]`, `z_blind` and `enabled` only.
- Consumers of the ecmult_const blind at this commit: `secp521r1_ec_pubkey_tweak_mul` (p521_impl.h L776), ECDH
  (`modules/ecdh/main_impl.h` L71), ElligatorSquared XDH (`modules/ellsq/main_impl.h` L436), silent payments
  (`modules/silentpayments/main_impl.h` L76 and L119). These module files are in the pinned tree but not in the pin
  manifest's path list.
- `src/secp521r1/p521/include/secp521r1.h` L348-351: the declaration has no comment.

The README sentence, at the same commit (blob bc73d877, fetched from the pinned commit and checked with `git hash-object`):

> per-context 128-bit scalar (`k + b·n`) and projective coordinate blinding when the context is randomized via `secp521r1_context_randomize()` (re-randomize periodically for trace-to-trace variation against multi-trace DPA averaging)

- **PIN-EXT-ext-hashstone-crypto** (`MIT`): Quoted from `bitcoin-hashstone/bitcoin` at commit `99618baa373ec6071356d464ae70a91950b965db`, `src/secp521r1/p521/README.md` lines `76-78`, https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/README.md. Licensed as stated in that repository: `MIT`. Not copied into this repository.

The `k + b·n` blinding is the ecmult_const path (`ecmult_const_impl.h` L78-81 names it `k' = q + b*n`), so the
parenthetical promise of trace-to-trace variation is about the blind that does not change under a repeated seed.

## Model run

`evidence/blind_chain_model.py` is my own code, run as `python3 -I blind_chain_model.py` (standard library only, no
input files). It writes both derivations from the source text: the comb update with the P-521 order read from
`curves/secp521r1.h` L43 and `COMB_BITS = 11 * 6 * 8`, and the libp521/v4 framing of `shake256_impl.h` L125-150 for the
ecmult_const blind. It prints digests of the squeeze outputs (`evidence/blind_chain_model.out`):

| sequence (seed C = 0x00 x 32, S = a different fixed seed) | comb squeeze | ecmult_const squeeze |
|---|---|---|
| fresh context, C, call 1 | 423e656c727637fd | 05c625f3c729a73e |
| same context, C, call 2 | 650a252a6112ad99 | 05c625f3c729a73e |
| same context, C, call 3 | c0100a1b458a0ba4 | 05c625f3c729a73e |
| second fresh context, C, calls 1-3 | same three values as above | 05c625f3c729a73e |
| fresh context, S then C | 4b55a72f3b9096fc | 05c625f3c729a73e |

The ecmult_const `scalar_blind` is `a6c95ac63a4658bf446b90aac8e47353` in all seven rows. The model does not run the C
library, so its digests are not checked against the C code; the result that matters (the ecmult_const blind has no
input but the seed) is read directly from L799-801.

## Escalation check

The gap leaves untested and undocumented one behaviour: whether re-randomizing changes the ecmult_const blind when the
seed repeats. Checked:

- libsecp521r1 at 5576d1da (PIN-EXT-ext-libsecp521r1, `p521/src/p521_impl.h` L751-758): randomize calls only the comb
  update; there is no ecmult_const blind, so no second implementation disagrees.
- `bitcoin-hashstone/bitcoin` 50004e9 (the r2 tree built locally): `p521_impl.h`, `ecmult_gen_impl.h` and
  `ecmult_const.h` have the same blob IDs as this pin, so the same behaviour.
- SHRINCSNET node at d8b78453 (`src/crypto/p521.cpp`) and `test/functional/test_framework/p521.py` at this pin: no
  blinding at all.
- Core's own caller, `P521Verify` (`src/script/p521.cpp` L23-33), uses `secp521r1_context_static`, which is never
  randomized.
- The library's test (`test_verify.c` L1495-1511) re-randomizes with seeds 0x11, 0x52 and 0x93, repeated for each of
  five scalars, and compares ECDH, XDH and tweak_mul outputs with an unblinded context; it never checks that a blind
  changed.

No implementation computes a wrong result, so the finding stays informational.

## Scope and limits

- No power or timing measurement was made and none is claimed; the pin sets `constant_time_claim: false`.
- With a fresh random seed on every call, both blinds change on every call and the README holds.
- The node's consensus path never reaches either blind; the finding concerns library callers.

## Prior work

GRV-109197, GRV-119833 and GRV-083261 settle the comb blind's behaviour at 5576d1da (same `ecmult_gen_impl.h` blob);
GRV-184277 and GRV-116140 record that ecmult_const had no blinding there. GRV-125882 and GRV-120878 touch the new setter
at this pin without examining its inputs. FND-109847 and FND-121768 concern documentation and tests of the comb blind.
None reports that the ecmult_const blind discards prior state.
