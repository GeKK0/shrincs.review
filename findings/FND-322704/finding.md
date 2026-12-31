---
id: FND-322704
type: finding
title: secp521r1_keypair_load omits non-NULL checks its sibling entry points make
summary: The internal keypair loader dereferences ctx, keypair, and pk without the VERIFY_CHECK/ARG_CHECK guards used by its public siblings; all six current callers guard them, leaving a low-severity caller-only contract defect.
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
task: TASK-102363
lease: LSE-370618
finding_type: impl-bug
claim: secp521r1_keypair_load at p521/src/modules/extrakeys/main_impl.h lines 15-38 has no VERIFY_CHECK(ctx != NULL) and no ARG_CHECK on keypair or pk, unlike the extrakeys entry points that apply the same non-NULL pointer convention; every current caller enforces those preconditions, so the defect is a caller-only contract gap.
targets:
- IMP-ext-libsecp521r1
- COD-ext-libsecp521r1-packed66-encodings
claimed_severity: low
severity_argument: All six callers in the pinned source tree pass a non-NULL ctx, keypair and local pk address, so no path in the pinned library reaches a null dereference. The deviation is an omitted defence-in-depth interface check whose only consequence is a crash or callback difference for a future caller that violates the documented non-NULL convention; this matches the low row for a deviation with no plausible path to a broken property.
assumptions:
- The non-NULL pointer convention at p521/include/secp521r1.h lines 10-13 applies to the internal keypair loader's ctx, keypair, and output point arguments; only sk is documented as optional at lines 12-14.
- All compiled configurations include extrakeys whenever schnorrsig, musig, or silentpayments call the helper, as enforced by the module dependency checks in p521/src/p521_impl.h lines 823-840.
evidence: 'Read p521/src/modules/extrakeys/main_impl.h L12-38 at commit 5576d1da62415864b2046e0e208ad63f89d95258 (blob 7816ab856a9da5ae98e15dbf68fcd644b8305c80): L19 reads keypair->data[66] with no keypair check, L21 calls secp521r1_declassify(ctx,...) which reads ctx->declassify at p521/src/p521_impl.h L253-257 (blob 96863a2c...), and L22 calls secp521r1_pubkey_load(ctx, pk, &pub) which writes through pk at L269. L12-14 documents only that sk may be NULL. Siblings in the same file check VERIFY_CHECK(ctx != NULL) and ARG_CHECK on all pointer arguments: keypair_create L46-50, keypair_sec L65-68, keypair_pub L74-77, keypair_tweak_add L88-90. Header p521/include/secp521r1.h L10-11 (blob af846ba6...) requires all pointer arguments non-NULL unless expressly optional. Grep of the pin found exactly six keypair_load call sites, each guarded: extrakeys L92 (guards L88-89), schnorrsig L43 and L142 (guards L37-41, L135-140), musig L461 and L633 (guards L451-457, L593-615), silentpayments L223 (guards
  L176, L188-190, L200). Each passes an address of a local p521_ge for pk. No binary was built; all checks are source reads at the pin.'
finder_confidence: 0.88
prior_art: GRV-076812 and GRV-092602 already observed that secp521r1_keypair_load lacks ctx, pk, and keypair guards while all in-tree callers enforce them, and judged that no reachable null dereference exists; GRV-076537 addresses only which of the two failure branches has a test. This check confirms the same six call sites and guard lines at the pinned blobs, corrects GRV-076812's framing of four consensus-facing versus two MuSig call sites by treating the full p521/src tree as six guarded sites, and differs by reporting the admitted omission itself as a low-severity caller-only contract defect under the interface-conformance rule rather than treating caller enforcement as harmless.
follow_ups:
- title: Do all callers of secp521r1_pubkey_load guarantee non-NULL ctx, ge, and pubkey?
  question: The static helper secp521r1_pubkey_load in p521/src/p521_impl.h lines 262-272 dereferences ctx, ge, and pubkey without local VERIFY_CHECK or ARG_CHECK guards; do all call sites in p521/src enforce those non-NULL preconditions before calling it?
  why: It is the shared point validator reached from extrakeys, schnorrsig, silentpayments, musig, and EC public-key APIs; if any direct caller passes a nullable pointer it would reproduce, on a wider surface, the caller-only guard gap found in secp521r1_keypair_load.
  targets:
  - IMP-ext-libsecp521r1
  - COD-ext-libsecp521r1-packed66-encodings
  severity_guess: low
  suggested_kind: lead-research
- title: Do all callers of secp521r1_pubkey_save guarantee non-NULL pointers?
  question: The static helper secp521r1_pubkey_save in p521/src/p521_impl.h lines 274-276 writes to pubkey and reads ge without local non-NULL checks, and returns void; do all call sites in p521/src guarantee both pointers are non-NULL before calling it?
  why: This encoder is the final path from internal group points to 132-byte packed66 public keys, so a direct caller passing a nullable output or point would turn an interface precondition violation into a silent write or read fault rather than a reported error.
  targets:
  - IMP-ext-libsecp521r1
  - COD-ext-libsecp521r1-packed66-encodings
  severity_guess: low
  suggested_kind: lead-research
pins:
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/extrakeys/main_impl.h
  blob: 7816ab856a9da5ae98e15dbf68fcd644b8305c80
  lines: 12-38
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/extrakeys/main_impl.h#L12-L38
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/include/secp521r1.h
  blob: af846ba67a23e32a20e0dd7029c91af005a806dd
  lines: 10-13
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1.h#L10-L13
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/p521_impl.h
  blob: 96863a2cd061c76388cd4fe181b1edc6cbefa648
  lines: 40-58
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L40-L58
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/p521_impl.h
  blob: 96863a2cd061c76388cd4fe181b1edc6cbefa648
  lines: 253-272
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L253-L272
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/schnorrsig/main_impl.h
  blob: 1388b9f9aba2f0ae14d5b561a090cee6b1fba50e
  lines: 37-45
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L37-L45
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/schnorrsig/main_impl.h
  blob: 1388b9f9aba2f0ae14d5b561a090cee6b1fba50e
  lines: 135-145
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L135-L145
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/extrakeys/main_impl.h
  blob: 7816ab856a9da5ae98e15dbf68fcd644b8305c80
  lines: 40-92
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/extrakeys/main_impl.h#L40-L92
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/p521_impl.h
  blob: 96863a2cd061c76388cd4fe181b1edc6cbefa648
  lines: 823-840
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L823-L840
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/silentpayments/main_impl.h
  blob: 6c109d312c71c08a3f45acb6a9fe7493c84b7fb6
  lines: 176-191
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L176-L191
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/silentpayments/main_impl.h
  blob: 6c109d312c71c08a3f45acb6a9fe7493c84b7fb6
  lines: 221-225
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L221-L225
links:
- type: about
  target: IMP-ext-libsecp521r1
- type: cites
  target: GRV-076812
- type: cites
  target: GRV-092602
- type: cites
  target: GRV-076537
---

# secp521r1_keypair_load omits non-NULL checks its sibling entry points make

## What the text says

The API convention in p521/include/secp521r1.h, lines 10-13, requires every pointer argument to be non-NULL unless expressly documented as optional. The extrakeys entry points apply that rule with checks on the context and each pointer. The internal loader in p521/src/modules/extrakeys/main_impl.h, lines 12-38, documents only that its scalar output may be NULL.

## The issue

This is not a defect in SHRINCS itself but in the libsecp521r1 extrakeys implementation. secp521r1_keypair_load omits the non-NULL checks on ctx, keypair and the output point that its sibling entry points make before dereferencing the same kind of arguments; all six current callers enforce non-NULL today.

## Does it matter

A later caller in the same source tree that passes a null context, keypair or output point would dereference it inside the loader at lines 19 and 21-22 without the diagnosis its siblings provide, instead of failing through the documented check path. No current caller does so.

## What would fix it

Add a verification check for a non-NULL context and argument checks for a non-NULL keypair and output point at the top of the loader, matching its sibling entry points, and state the caller requirement beside the comment.

## Words I introduce

None.

# LSE-370618 / TASK-102363 working report

## Scope and pin

- Task: TASK-102363 — "Verify internal caller-only contract and NULL ctx/pk/keypair handling in keypair_load?"
- Targets: `IMP-ext-libsecp521r1`, `COD-ext-libsecp521r1-packed66-encodings`
- Pin: `PIN-EXT-ext-libsecp521r1`, `rbitcoin-org/libsecp521r1` at commit
  `5576d1da62415864b2046e0e208ad63f89d95258`
- Read-only pin tree:
  `pins/rbitcoin-org--libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258`

Blob hashes recomputed with `git hash-object` in the pin:

| File | Blob |
|---|---|
| `p521/src/modules/extrakeys/main_impl.h` | `7816ab856a9da5ae98e15dbf68fcd644b8305c80` |
| `p521/src/modules/schnorrsig/main_impl.h` | `1388b9f9...` |
| `p521/src/modules/silentpayments/main_impl.h` | `6c109d31...` |
| `p521/src/p521_impl.h` | `96863a2c...` |
| `p521/include/secp521r1.h` | `af846ba6...` |
| `p521/include/secp521r1_extrakeys.h` | `8a1ad7a9...` |
| `src/util.h` | `3a8797de...` |

## Outcome

`finding`, claimed severity `low`, type `impl-bug`.

`secp521r1_keypair_load` (`p521/src/modules/extrakeys/main_impl.h` L12-38)
omits the `VERIFY_CHECK(ctx != NULL)` and `ARG_CHECK` non-NULL guards on
`keypair` and the output `pk` that its sibling entry points in the same file
apply, even though the public convention at `p521/include/secp521r1.h` L10-13
requires every pointer argument to be non-NULL unless expressly optional and
the loader's comment L12-14 documents only `sk` as optional. All six current
callers in `p521/src` enforce non-NULL, so there is no reachable null
dereference in the pinned tree; the defect is the caller-only contract gap,
which the review prompt classifies as a low-severity finding.

## Source verification

### Loader

`p521/src/modules/extrakeys/main_impl.h` L12-38:

- L12-14: comment says `sk` is optional (`may be NULL`), on failure `*sk` is
  cleared and `*pk` unspecified, and callers must not read `*pk` on failure.
- L15 signature: `static int secp521r1_keypair_load(const secp521r1_context *ctx, p521_scalar *sk, p521_ge *pk, const secp521r1_keypair *keypair)`.
- L19: `memcpy(&pub.data[0], &keypair->data[66], 132)` — dereferences `keypair`
  with no local `ARG_CHECK(keypair != NULL)`.
- L21: `secp521r1_declassify(ctx, &pub, sizeof(pub))` — `secp521r1_declassify`
  at `p521/src/p521_impl.h` L253-257 reads `ctx->declassify`, with no local
  `VERIFY_CHECK(ctx != NULL)`.
- L22: `ret = secp521r1_pubkey_load(ctx, pk, &pub)` — `secp521r1_pubkey_load`
  (L262-272) writes through `pk` via `p521_ge_set_xy(ge, &x, &y)` at L269 and
  calls `ARG_CHECK(p521_ge_is_valid_var(ge))` at L270; there is no local
  `ARG_CHECK(pk != NULL)`.
- L29-35: secret half parsed by `p521_scalar_set_b66_seckey`; on failure L33-34
  clears `sk` then invokes `ARG_CHECK(0)`.
- Nothing in L12-38 guards `ctx`, `keypair`, or `pk`.

### Sibling entry points in the same file

- `secp521r1_keypair_create` L40-62: `VERIFY_CHECK(ctx != NULL)` L46,
  `ARG_CHECK(keypair != NULL)` L47, `ARG_CHECK(seckey66 != NULL)` L50.
- `secp521r1_keypair_sec` L64-71: `VERIFY_CHECK(ctx != NULL)` L65,
  `ARG_CHECK(seckey66 != NULL)` L66, `ARG_CHECK(keypair != NULL)` L68.
- `secp521r1_keypair_pub` L73-80: `VERIFY_CHECK(ctx != NULL)` L74,
  `ARG_CHECK(pubkey != NULL)` L75, `ARG_CHECK(keypair != NULL)` L77.
- `secp521r1_keypair_tweak_add` L82-...: `VERIFY_CHECK(ctx != NULL)` L88,
  `ARG_CHECK(keypair != NULL)` L89, `ARG_CHECK(tweak66 != NULL)` L90, then
  calls the loader at L92 with local `&sk`, `&pk`.

### Public contract

`p521/include/secp521r1.h` L10-13:

- "All pointer arguments MUST be non-NULL unless explicitly documented otherwise."
- context first, outputs, inputs.
- `p521/include/secp521r1_extrakeys.h` L17-40 adds
  `SECP521R1_ARG_NONNULL` to all three/four arguments of each public extrakeys
  API.

### Call-site inventory (grep of the pin for `secp521r1_keypair_load`)

All six call sites in the working pin tree plus the definition guard `ctx` and
`keypair`, and all pass the address of a local `p521_ge` for `pk`. Four sites
are in files listed in `sources.txt`; the two MuSig sites are in
`p521/src/modules/musig/session_impl.h`, which is not listed in `sources.txt`
and is out of scope, so `answer.json` does not cite it in `pins`:

| Call site | `ctx` guard | `keypair`/pointer guard | `pk` argument |
|---|---|---|---|
| `extrakeys/main_impl.h` L92 (`keypair_tweak_add`) | L88 `VERIFY_CHECK(ctx != NULL)` | L89 `ARG_CHECK(keypair != NULL)` | `&pk` |
| `schnorrsig/main_impl.h` L43 (`schnorrsig_sign`) | L37 `VERIFY_CHECK` | L41 `ARG_CHECK(keypair != NULL)` | `&pk` |
| `schnorrsig/main_impl.h` L142 (`adaptor_presign`) | L135 `VERIFY_CHECK` | L139 `ARG_CHECK(keypair != NULL)` | `&pk` |
| `musig/session_impl.h` L461 (`musig_nonce_gen`, not in `sources.txt`) | L451 `VERIFY_CHECK` | L457 `ARG_CHECK(keypair != NULL)` | `&pk` |
| `musig/session_impl.h` L633 (`musig_partial_sign`, not in `sources.txt`) | L593 `VERIFY_CHECK` | L611-614 `keypair != NULL` callback | `&pk` |
| `silentpayments/main_impl.h` L223 (`create_outputs`) | L176 `VERIFY_CHECK` | L188-190 checks `keypairs != NULL` and each `keypairs[i] != NULL` | `&addend_point` |

Module dependency checks at `p521/src/p521_impl.h` L823-840 require
`ENABLE_MODULE_EXTRAKEYS` whenever schnorrsig, musig, or silentpayments are
enabled, so all six sites see the same helper configuration.

### Tests / callbacks checked

- `p521/src/test_verify.c` L754-776: custom illegal callback counter;
  zeroed `secp521r1_keypair` at L763; `keypair_tweak_add(ctx, &zero_kp, tweak)`
  at L775; callback count 5 at L776. This reaches the loader's L23-28 failure
  branch via `pubkey_load`, not a NULL caller argument.
- `p521/src/ctime_tests.c` L210-330, L430-550: keypair_create, signing, adaptor
  presign, declassify coverage; no NULL ctx/keypair/pk harness.
- No pinned test passes NULL `ctx`, `keypair`, or `pk` to the loader, which is
  consistent with the helper being static and all call sites guarded.

## Prior records and why this is a finding

- `GRV-076812` (TASK-090932, `claim-survived`): "Null result: all in-scope
  callers guard ctx, keypair and pk before secp521r1_keypair_load". It recorded
  four consensus-facing callers plus two MuSig2 call sites and treated the
  omitted local guards as harmless because callers guard.
- `GRV-092602` (TASK-085157, `claim-survived`): records the same guard omission
  and concludes no reachable null dereference because all in-scope callers
  validate.
- `GRV-076537` (TASK-090945): only the L32-35 failure branch is untested; it
  does not address the caller-guard omission.
- `GRV-071800`: caller-guard count/behavior observation; same caller-only
  framing.
- `FND-120033`, `FND-107982`, `FND-125532`, `FND-136391`, `FND-138111`,
  `FND-154530`, `GRV-071756`, `GRV-077003`, `GRV-081302`, `GRV-111117`, and
  context records `FND-299533`, `FND-309760`, `FND-310296`, `FND-310426`,
  `FND-311284`, `FND-312454` were read; none file this omission as the defect.

The review rule for interface preconditions says an assertion or validation
that one function makes and another with the same documented requirement does
not is a defect in the second at low severity, even when every caller in the
tree enforces it today. A prior null result that concedes the missing guard but
calls it harmless is to be re-judged from the pinned behaviour, not accepted as
dispositive. The pinned code confirms the omission (ctx, keypair, pk) and the
public non-NULL convention; therefore this lease files a low-severity finding
rather than another null result or `already-reported`.

## Follow-ups (exactly 2, no project identifiers in titles/questions)

1. Callers of `secp521r1_pubkey_load` (`p521/src/p521_impl.h` L262-272) for
   non-NULL `ctx`, `ge`, and `pubkey` — same shared-helper guard pattern on a
   wider call surface.
2. Callers of `secp521r1_pubkey_save` (`p521/src/p521_impl.h` L274-276) for
   non-NULL output/input — the void final encoder to 132-byte pubkeys.

## What was not done

- No compilation or runtime test: the question is settled by source-level
  contract/call-site inspection and the pinned tests were only read.
- No out-of-tree callers exist for the `static` helper; the audit covers the
  pinned `p521/src` tree only.
