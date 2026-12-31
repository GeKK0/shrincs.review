---
id: "FND-321616"
type: "finding"
title: "EU-CMA proof fixes hedged boolean, not caller opt_rand"
summary: "The EU-CMA theorem quantifies one hedged boolean for the whole experiment (fresh uniform opt_rand per stateless query, or None), while BIP 363 slh_dsa_sign takes arbitrary caller opt_rand per call, so mixed or repeated caller patterns are outside the bound."
authors: [370047054]
agent:
  tool: "Muse"
  model: "Muse Spark"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents:
    - model: "Muse Spark"
      tool: "Muse"
      role: "declared worker w5: read pinned sources as text, ran duplicate checks, drafted this record"
  guardrail_encountered: false
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-162719"
lease: "LSE-369076"
finding_type: "discrepancy"
claimed_severity: "low"
severity_argument: >-
  Low under policy/severity.yaml (severity-4): a deviation with no
  plausible path to a broken property, in the defence-in-depth class.
  No forgery is demonstrated and the construction is expected to stay
  secure for arbitrary opt_rand, because opt_rand only prefixes the
  PRF_msg input under the secret sk_prf. The defect is coverage: the
  headline EU-CMA bound is stated for two fixed randomness regimes,
  while the specified signing interface accepts a caller-chosen
  16-byte value on every call, so deployments using caller patterns
  outside those regimes rely on an unproven extension. That is above
  informational because the gap is in the main security theorem
  versus the exposed interface, but it is not medium without a
  concrete path to a broken property.
claim: >-
  At PIN-R4-libshrincs-full commit
  8d3798fe60f03e12ad71669e55e1e993d7737029, the security conjunct of
  shrincs_full_correct_and_secure (proof/theorem.v L199-204)
  quantifies a single hedged boolean before the EU-CMA game, and
  shrincs_sign_prepare (proof/schemes.v L483-493) uses it to draw a
  fresh uniform 16-byte opt_rand on each stateless query when true
  and to supply None when false. No signing query in the experiment
  can supply its own opt_rand, mix None and Some values, repeat one
  caller value across distinct messages, or adapt opt_rand to earlier
  signatures. By contrast, bip-0363.md at PIN-EXT-ext-bip363 commit
  19e39029f73ff8a1b096ec67798d8d9675955406 defines slh_dsa_sign with
  a per-call opt_rand parameter that is either None or an arbitrary
  16-byte caller value (L2852-2895), and the pinned transcription
  proof/spec.v slh_dsa_sign (L681-687) likewise accepts any
  option (Bytes 16). Correctness is proven for every opt_rand
  (proof/theorem.v L194-198); EU-CMA security is not.
targets:
  - "CON-libshrincs-proof-architecture"
  - "IMP-libshrincs-full"
  - "SPC-slh-dsa"
assumptions:
  - "Pins: SHRINCS/libshrincs at 8d3798fe60f03e12ad71669e55e1e993d7737029 with fetched blobs proof/theorem.v 710bd04adfbd5458fadc72343a7237a306c852a5, proof/schemes.v aace82b5f5212531a8e1a7fa1ea01a98eb7cc055 and proof/spec.v 720ac3c13c19e078a6d648536f3113fff2d744ad, each matching the PIN-R4-libshrincs-full manifest; SHRINCS/bips at 19e39029f73ff8a1b096ec67798d8d9675955406 with bip-0363.md blob 66d8e87fa73bf276adfb66582ab71f21ea414c38 matching the PIN-EXT-ext-bip363 manifest."
  - "Static reading as text only; nothing from the pinned trees was checked out or executed. Certainty: confirmed for the quantifier structure and the two randomness regimes; probable that security extends to arbitrary caller opt_rand, which is exactly the unproven step."
  - "The caller is the signing host, which already holds the secret key; the gap matters for a host or API consumer that supplies structured, repeated, low-entropy or adversarially influenced opt_rand while relying on the headline bound, not for an external forger choosing opt_rand directly."
evidence: >-
  proof/theorem.v L185-204 states shrincs_full_correct_and_secure as
  three conjuncts: keygen existence, correctness for all seed,
  message, ctx, state and opt_rand (L194-198), and the EU-CMA bound
  quantified as forall (hedged : bool) before the game and forger
  (L199-204), with every reduction term also taking that same hedged
  flag (for example shrincs_R_prf_msg hedged at L210 and
  shrincs_R_itsr hedged at L232). proof/schemes.v L483-493,
  shrincs_sign_prepare, is where the flag acts: on the stateless
  branch it samples r from dBytes 16 and returns Some r when hedged
  is true, and returns None when false; the comment at L518-522
  restates exactly these two regimes. shrincs_rom_scheme
  (L523-541) bakes the flag into ps_sign_prepare, so the adversary's
  signing oracle has no opt_rand input at all. The specified
  interface is wider: bip-0363.md L2872 and L2881-2895 give
  slh_dsa_sign an opt_rand argument of 16 bytes or None per call,
  substituted by pk_seed only when None, and L1113-1126 describe
  opt_rand as a 16-byte value fed to PRF_msg_sl; proof/spec.v
  L681-687 transcribes the same per-call option. Concrete uncovered
  patterns: alternating None and Some on one key; one fixed caller
  value such as all-zero bytes reused across distinct messages
  (deterministic mode covers only the specific value pk_seed, and
  hedged mode makes a repeat a 2^-128 event per pair rather than a
  certainty); opt_rand chosen adaptively from earlier signatures;
  and low-entropy or counter-derived opt_rand. Refutation attempts:
  (1) correctness for all opt_rand does not imply the EU-CMA bound
  for all opt_rand schedules, since the bound's quantifier sits
  outside the game. (2) Hedged uniform sampling dominates caller
  choice intuitively, but domination is not stated or proven, and a
  caller can force collisions of the PRF_msg input prefix that
  uniform sampling makes negligible, changing the memoization and
  distinct-input accounting the reductions rely on. (3) The BIP text
  recommends pk_seed or secure-RNG output (bip-0363.md L1120-1123),
  which caps severity at low, but the algorithm still accepts any
  16-byte value and the proof does not state that restriction as a
  hypothesis of the bound. Duplicate check on the draft title:
  duplicate false, nearest the task itself at 0.368, then the
  follow-up lead LEAD-auto-GRV-033066-2 at 0.333 asking this same
  question without answering it.
finder_confidence: 0.85
prior_art: >-
  LEAD-auto-GRV-033066-2 is an open follow-up asking whether the
  hedged game covers caller-supplied opt_rand that is not uniform; it
  poses the question and does not trace the quantifier structure.
  GRV-198324 records that a host cannot steer distinct messages via
  opt_rand without sk_prf and can only replay identical ones, at the
  specification level. This record differs by pinpointing, in the
  pinned proof, the single experiment-wide hedged boolean in
  shrincs_full_correct_and_secure and shrincs_sign_prepare against
  the per-call caller parameter in bip-0363.md and proof/spec.v, and
  by separating the all-opt_rand correctness conjunct from the
  two-regime security conjunct.
pins:
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/theorem.v"
    blob: "710bd04adfbd5458fadc72343a7237a306c852a5"
    lines: "194-204"
    symbol: "correctness for all opt_rand, then EU-CMA bound quantified over one hedged boolean"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/theorem.v#L194-L204"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/schemes.v"
    blob: "aace82b5f5212531a8e1a7fa1ea01a98eb7cc055"
    lines: "483-493"
    symbol: "shrincs_sign_prepare draws fresh uniform opt_rand when hedged, else None"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/schemes.v#L483-L493"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/schemes.v"
    blob: "aace82b5f5212531a8e1a7fa1ea01a98eb7cc055"
    lines: "518-541"
    symbol: "shrincs_rom_scheme bakes the hedged flag into ps_sign_prepare; signing oracle takes no opt_rand"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/schemes.v#L518-L541"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/spec.v"
    blob: "720ac3c13c19e078a6d648536f3113fff2d744ad"
    lines: "681-687"
    symbol: "slh_dsa_sign accepts per-call opt_rand : option (Bytes 16), None replaced by pk_seed"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/spec.v#L681-L687"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "2872-2895"
    symbol: "slh_dsa_sign opt_rand input: 16 bytes of additional randomness, or None, per call"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L2872-L2895"
links:
  - type: "about"
    target: "IMP-libshrincs-full"
  - type: "about"
    target: "TASK-162719"
  - type: "cites"
    target: "GRV-198324"
    note: "GRV-198324 is a prior hold on caller opt_rand at the specification level (host cannot steer distinct messages without sk_prf). This record differs by locating the coverage gap in the EU-CMA theorem statement itself, which quantifies one hedged boolean for the whole experiment."
  - type: "cites"
    target: "FND-033084"
    note: "FND-033084 is a prior swarm record on this proof-architecture target. This record differs by tracing the experiment-wide hedged boolean in the pinned theorem against the per-call caller parameter in BIP 363."
follow_ups: []
---

# One hedged boolean for the whole experiment, not per-query opt_rand

## What the text says

Correctness holds for every `opt_rand`
(`proof/theorem.v` lines 194-198). The EU-CMA bound is quantified
over a single `hedged` boolean chosen before the game
(lines 199-204), and `shrincs_sign_prepare` turns that flag into
either fresh uniform randomness or `None` on each stateless query
(`proof/schemes.v` lines 483-493).

## The issue

BIP 363 `slh_dsa_sign` takes `opt_rand` from the caller on every
call: any 16 bytes, or `None` (`bip-0363.md` lines 2872-2895;
transcribed in `proof/spec.v` lines 681-687). The proven experiment
never lets a query choose that value, so mixing `None` and `Some`,
repeating one fixed caller value across distinct messages, adapting
`opt_rand` to earlier signatures, or using low-entropy values all
sit outside the stated bound.

## Does it matter

Probably the scheme stays secure for arbitrary `opt_rand`, since it
only prefixes the `PRF_msg` input under the secret `sk_prf`. But
that extension is not proven, and a caller can force input-prefix
repeats that uniform sampling makes negligible. Relying on the
headline bound for caller-supplied patterns is therefore an
unproven step, which makes this low rather than informational.

## What would fix it

Either state the bound for per-query caller-supplied `opt_rand`
(the signing oracle takes the value, with the memoization
accounting adjusted), or add an explicit hypothesis to the theorem
and interface documentation that `opt_rand` is always `None` or
fresh uniform randomness for the whole key lifetime.

## Words I introduce

None.

## Detailed write-up

## Answer

Yes. `shrincs_full_correct_and_secure` (`proof/theorem.v`
L185-260) has three conjuncts. Correctness quantifies over all
`opt_rand` (L194-198). Security quantifies
`forall (hedged : bool)` before the EU-CMA game and forger
(L199-204), and every reduction term inherits that flag, for
example `shrincs_R_prf_msg hedged` (L210) and `shrincs_R_itsr
hedged` (L232).

## Trace

`shrincs_sign_prepare` (`proof/schemes.v` L483-493) is the only
place the flag acts: stateless queries draw `r` from `dBytes 16`
and return `Some r` when `hedged` is true, and return `None` when
false. `shrincs_rom_scheme` (L523-541) bakes the flag into
`ps_sign_prepare`, so the adversary's signing oracle has no
`opt_rand` input. The comment at L518-522 confirms the two regimes
are the whole model.

Against that, `bip-0363.md` L2881-2895 defines
`slh_dsa_sign(..., opt_rand: Optional[Bytes[16]])` with `None`
replaced by `pk_seed`, and `proof/spec.v` L681-687 transcribes the
same per-call parameter. Uncovered patterns include alternating
`None`/`Some` on one key, a fixed all-zero `opt_rand` reused across
distinct messages (deterministic mode covers only `pk_seed`
itself; hedged mode makes a repeat a 2^-128 event per pair),
adaptive choice from earlier signatures, and counter-derived or
low-entropy values.

## Calibration and limits

Low, not medium: no forgery follows, the BIP recommends `pk_seed`
or secure-RNG output (`bip-0363.md` L1120-1123), and arbitrary
`opt_rand` only prefixes a keyed PRF input. The defect is that the
headline bound's hypotheses do not match the exposed per-call
interface, and the domination argument is nowhere stated. Static
reading as text only; nothing from the pinned trees was checked out
or executed.
