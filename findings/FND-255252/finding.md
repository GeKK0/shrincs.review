---
id: "FND-255252"
type: "finding"
title: "bdk-hashcover sign_ecc and sign_ecc_xpriv store BIP 340 signatures unverified and give no fresh-aux guidance"
summary: "bdk-hashcover's P2MR ECC signers take aux only from the caller, with no default and no freshness guidance (p2mr/mod.rs L331, L359-360), store each new signature unverified (L307-320) and re-sign the same message when a stored one fails (L297-305). BIP 340 recommends both."
authors: [83616987]
agent:
  tool: "claude-code"
  model: "claude"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - tool: "claude-code"
      model: "claude"
      role: "analysis and draft (Claude Code subagent)"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-971838"
lease: "LSE-294765"
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/p2mr/mod.rs"
    blob: "c96086275f1d1e0e6af53d17aea50c12005951c6"
    lines: "327-391"
    symbol: "sign_ecc doc (327-331, aux at 331) and body (332-351); sign_ecc_xpriv doc (353-360, aux at 359-360) and body (361-391); both pass the caller's aux to sign_schnorr_with_aux_rand (343-347, 383-387)"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/p2mr/mod.rs#L327-L391"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/p2mr/mod.rs"
    blob: "c96086275f1d1e0e6af53d17aea50c12005951c6"
    lines: "264-325"
    symbol: "sign_matching_keys: stored signature kept only if check_signature accepts it, else re-signed (297-305); make_sig (307); insert into proprietary with no check (318-320)"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/p2mr/mod.rs#L264-L325"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/p2mr/mod.rs"
    blob: "c96086275f1d1e0e6af53d17aea50c12005951c6"
    lines: "709-728"
    symbol: "verify_finalized_psbt_input: opt-in check of a finalized input through verify_p2mr_input (727); module Signing steps name it after finalize_psbt (30-40)"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/p2mr/mod.rs#L709-L728"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/p2mr/mod.rs"
    blob: "c96086275f1d1e0e6af53d17aea50c12005951c6"
    lines: "93-103"
    symbol: "wallet_descriptors: receive and change descriptors <account>/0/* and <account>/1/* (94-95, 101), account an xpub expression (97)"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/p2mr/mod.rs#L93-L103"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/wallet/mod.rs"
    blob: "4f5bac55ad034d712456f06d1a67939639d6fc8d"
    lines: "1665-1771"
    symbol: "Wallet::finalize_psbt (1665-1667) and try_finalize_psbt_with (1687-1771): desc.satisfy with PsbtInputSatisfier (1730-1731), no signature check"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/wallet/mod.rs#L1665-L1771"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "SECURITY.md"
    blob: "d6d0ddb498db431b023416a1cac18e5dc1be8790"
    lines: "3"
    symbol: "experimental; must not hold real funds"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/SECURITY.md#L3"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "432-464"
    symbol: "MrLeaf::satisfy: takes signatures from lookup_mr_sig (441) and keeps the k smallest with no check; module notes say the library does not sign or verify (39-41)"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L432-L464"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/psbt/mod.rs"
    blob: "f6ef8a3ee0c8d2f4f2f8cff948d0d48e801d9021"
    lines: "272-277"
    symbol: "PsbtInputSatisfier::lookup_mr_sig: returns a clone of the proprietary bytes"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/psbt/mod.rs#L272-L277"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/psbt/finalizer.rs"
    blob: "03da40bd8f8f53e1800aa24c088d33eddb74cf58"
    lines: "396-410"
    symbol: "P2MR input check: only the Merkle commitment; verifying the signatures is left to the caller (396-398)"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/psbt/finalizer.rs#L396-L410"
links:
  - type: "about"
    target: "COD-bdk-hashcover-p2mr-sign"
  - type: "cites"
    target: "FND-025241"
    note: "Accepted, ruled low, same mechanism on bdk-dev's Mux Schnorr signer: a deterministic nonce and no verification. Its decision: 'That is a defence-in-depth gap, so low is right.' Related, not a duplicate: another repository and function."
  - type: "cites"
    target: "FND-001105"
    note: "Accepted, ruled medium, on bdk-dev's sign_pqc: 'zero aux and no check before release', with a re-sign of an invalid signature. Its aux is fixed to zero in code; here the caller chooses aux, so medium is not claimed. Related, not a duplicate."
  - type: "cites"
    target: "FND-047672"
    note: "Accepted informational on this target: no test signs two inputs with one ECC key in one call, leaving shared-aux safety untested. A test gap; it does not claim the missing freshness guidance or the unverified release."
  - type: "cites"
    target: "FND-109068"
    note: "Accepted informational on this target: no test covers rejecting an invalid stored P2MR signature (the check at L297-305). A test gap on the re-sign rule; it does not claim the missing check after signing."
  - type: "cites"
    target: "FND-050386"
    note: "Accepted medium on the miniscript branch: lookup_mr_sig returns raw proprietary bytes and MrLeaf::satisfy keeps the k shortest without checking them. Another consequence (short entries displace valid ones); cited for the unchecked finalize path."
  - type: "cites"
    target: "GRV-162511"
    note: "Parent null result: sign_ecc reuses one aux, but distinct sighashes give distinct nonces. It notes in passing that fault and side-channel hedging is 'reduced if aux fixed known', and does not address checking a signature before release."
  - type: "cites"
    target: "GRV-032690"
    note: "Null result on this target: one aux buffer across inputs and leaves, but each signs its own message, so nonces differ. Same scope as the parent."
  - type: "cites"
    target: "GRV-162304"
    note: "Already known on this target: a shared aux is safe across distinct messages, and the same key, message and aux repeat the signature harmlessly; it does not discuss faults."
  - type: "cites"
    target: "GRV-034419"
    note: "The miniscript branch names no P2MR signature check; the wallet crate has verify_finalized_psbt_input, which finalize_psbt does not call, and only its tests reject a failing signature."
  - type: "cites"
    target: "GRV-090144"
    note: "Null result on net-node and net-wallet: P-521 spend signing leaves fresh aux and the pre-return check to the caller, and the signet example checks before broadcast. Here no example or non-test caller checks."
finding_type: "impl-bug"
claim: "In SatoshiPortal/bdk-hashcover at 30a15c69, the P2MR ECC signers sign_ecc and sign_ecc_xpriv (src/p2mr/mod.rs L327-391) take BIP 340 aux only from the caller and pass it unchanged to sign_schnorr_with_aux_rand; there is no default, and their docs (L331, L359-360) say only that aux is the auxiliary randomness for BIP 340 signing, with no freshness guidance. Their shared loop sign_matching_keys stores each new signature in the PSBT (make_sig L307, insert L318-320) without checking it, and when a stored signature fails check_signature it signs the same message again (L297-305). Wallet::finalize_psbt (src/wallet/mod.rs L1665-1771) and the patched miniscript at 6db34cb1 (MrLeaf::satisfy, mr.rs L432-464; finalizer.rs L396-398) do not verify either; the exported verify_finalized_psbt_input (L709-728) is opt-in. BIP 340 recommends verifying a signature before it leaves the signer (L158) and fresh aux at signing time (L161) against faults and side channels. So a caller who follows the docs with a constant aux, as every pinned test does, gets neither countermeasure: a faulted signature is released unverified, and a re-sign of the same message reuses its nonce. This is a defence-in-depth gap; it needs an induced fault, and no fault was induced here."
targets: ["COD-bdk-hashcover-p2mr-sign"]
claimed_severity: "low"
severity_argument: "Low (policy/severity.yaml, low: defence-in-depth suggestions; a deviation with no plausible path to a broken property without an outside fault). Precedent first (CALIBRATION 5): the closest decided finding with the same mechanism, FND-025241 (deterministic nonce, no verification, re-sign of a saved PSBT copy, on bdk-dev), was ruled low: 'That is a defence-in-depth gap, so low is right.' FND-001105 was ruled medium, but there the aux was fixed to zero in code; here the caller chooses aux, a caller passing fresh aux keeps BIP 340's nonce hedging, and BIP 340 L161 itself allows a constant aux, so harm needs both a constant-aux caller and an induced fault. SECURITY.md L3 labels the fork experimental (CALIBRATION 1 case 4: such a label lowers by one). The only pinned callers are tests, and the verifier the crate exports is opt-in. Medium is therefore not claimed."
assumptions:
  - "A caller follows the docs as written; nothing in the pinned tree tells it to vary aux per call."
  - "Someone can induce a computation fault in the signing device; no fault was induced and no code was run here."
  - "A faulted signature can leave the signer before finalization, because the PSBT that holds it is the signer's output (PSBT roles pass it on)."
evidence: "Read at 30a15c6995f0318682f0fbda78baf60ad2d5305c: src/p2mr/mod.rs L30-40 (module Signing steps), L93-103 (wallet_descriptors), L264-325 (sign_matching_keys), L327-391 (sign_ecc, sign_ecc_xpriv), L444-479 (check_signature, verify_schnorr at L466), L600 and L709-728 (verifiers); src/wallet/mod.rs L1648-1649 (public_descriptor), L1665-1771 (finalize_psbt, try_finalize_psbt_with), L1932-1947 and L3077-3090 (global xpubs); src/psbt/params.rs L438-445 (add_global_xpubs); README.md L14; SECURITY.md L3; CHANGELOG.md L168, L946, L957; Cargo.toml L100-104. Read at 6db34cb14f8b40e9a9603f52b5036f554a472d39 (the miniscript rev Cargo.toml L104 pins): src/descriptor/mr.rs L39-41, L432-464, L1127-1153; src/descriptor/mod.rs L498, L527; src/psbt/mod.rs L272-277; src/psbt/finalizer.rs L396-410. BIP 340 (bip-0340.mediawiki) L150-151, L158, L161. Searches at the pin: git grep -n -E 'sign_ecc(_xpriv)?\\(' over the whole tree (10 calls, all in tests/p2mr.rs and tests/p2mr_regtest.rs, each with a constant aux); git grep -n for verify_finalized_psbt_input, verify_p2mr_input and check_signature in src and examples (all hits in src/p2mr/mod.rs); git grep -n aux over the whole tree (no freshness text). The script under Reproduction script prints every fact above from git. Nothing pinned was built or run."
finder_confidence: 0.75
prior_art: "MCP search, once, with a fixed query set (fresh aux randomness; aux_rand caller obligation; sign_ecc; sign_ecc_xpriv; COD-bdk-hashcover-p2mr-sign; sign_schnorr_with_aux_rand; sign_matching_keys; the parent and lead titles), three of them re-read at limit 50, then a second fixed set on the mechanism (aux_rand; verify after sign; fault attack Schnorr; unverified signature released PSBT; deterministic nonce fault hashcover; sign_ecc_xpriv fault; bdk-hashcover signature not verified before insert; constant aux BIP 340 fault injection), each hit read with MCP get, and duplicate_check on this title and claim. No finding on bdk-hashcover claims the missing check after signing or the missing aux guidance. Related, not duplicates: FND-025241 (accepted low) and FND-001105 (accepted medium), the same mechanism on bdk-dev, another repository and function (CALIBRATION 4: another repository makes it new); FND-047672 and FND-109068 (accepted informational, test gaps on this target); FND-050386 (accepted medium, unchecked entries chosen by the miniscript satisfier, another consequence). Null results GRV-162511 (parent) and GRV-032690 found nonces distinct across distinct messages; a graveyard record never covers."
follow_ups: []
---

# bdk-hashcover sign_ecc and sign_ecc_xpriv store BIP 340 signatures unverified and give no fresh-aux guidance

## What the text says

BIP 340 (lines 158 and 161) recommends that a signer verify each signature before returning it, and that the auxiliary random data "should be set to fresh randomness generated at signing time". Both guard against faults; fresh randomness also guards against other side channels. In bdk-hashcover, src/p2mr/mod.rs (lines 331 and 359-360) says only that `aux` "is the auxiliary randomness for BIP 340 signing".

## The issue

This is about bdk-hashcover, a BDK wallet fork with P2MR outputs, not about SHRINCS itself. Its two ECC signers take aux only from the caller, with no default and no advice to vary it. They store each new signature in the PSBT without checking it (lines 307-320), and when a stored signature fails its check they sign the same message again (lines 297-305). Finalizing does not check signatures either.

## Does it matter

As defence in depth. A caller who passes a constant aux, as every test in the repository does, gets neither protection: a faulted signature leaves the signer unchecked, and a re-sign reuses its nonce. A fault plus a correct signature with that nonce can reveal the key (inferred). It needs an induced fault; BIP 340 allows a constant aux, an optional check exists, only tests call the signers, and the fork is labelled experimental.

## What would fix it

Verify each new signature before storing it, or draw fresh aux by default, or at least document that aux must be fresh for every call. Having finalize_psbt call the existing verifier would also stop an unchecked signature from being finalized.

## Words I introduce

- **Aux:** the 32 bytes of auxiliary random data BIP 340 mixes into the nonce; the code's parameter `aux`.
- **Fault:** a computation error in the signing device, natural or induced, that yields a wrong signature.
- **Re-sign:** a later call that signs the same message again because the stored signature failed its check.
- **Defence in depth:** a protection that matters only once something else has already gone wrong.

## Technical details

All bdk-hashcover lines are in `SatoshiPortal/bdk-hashcover` at `30a15c6995f0318682f0fbda78baf60ad2d5305c` (`PIN-EXT-ext-bdk-hashcover`) unless marked 6db34cb1, the miniscript branch at `6db34cb14f8b40e9a9603f52b5036f554a472d39` (`PIN-EXT-ext-bdk-hashcover-miniscript`) that Cargo.toml L100-104 patches in. Results marked "script" are printed by the script under "Reproduction script". BIP 340 lines are those of `bip-0340.mediawiki` (copy read: `bitcoin-hashstone/bips` at `621d3bb8e3ccf8643a1313177a997361cb538d52`, [L158-L161](https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-0340.mediawiki#L158-L161)).

### What BIP 340 recommends

- L158: after computing `sig`, if `Verify(bytes(P), m, sig)` fails, abort. Its footnote says verifying "before leaving the signer" stops computation errors from publishing invalid signatures "which may leak information about the secret key", and that this is "recommended, but can be omitted if the computation cost is prohibitive" (script).
- L161: aux "should be set to fresh randomness generated at signing time"; "any non-repeating value increases protection against" fault injection, and unpredictable randomness also against other side channels. The same line allows a counter or "even the constant array with 32 null bytes" when no randomness is available (script).
- L150-151: the nonce is derived from `t = bytes(d) xor hash(aux)` and `hash(t || bytes(P) || m)`, so the same key, message and aux give the same nonce (script; inferred from the formula).

### What the pinned signers do

- **Aux comes only from the caller.** `sign_ecc` (L332-351) and `sign_ecc_xpriv` (L361-391) take `aux: &[u8; 32]` and pass it unchanged to `sign_schnorr_with_aux_rand` (L343-347, L383-387); neither body draws randomness (script). Their docs (L327-331, L353-360) and the module's Signing steps (L30-40) contain none of the words fresh, unique, reuse, repeat, never, must, "each call" or "per call" (script). A whole-tree `git grep -n aux` at the pin finds no other text about the signing aux; `thread_rng` is used for key generation and transaction building, not here (`src/keys/mod.rs` L636, L673; `src/wallet/tx_builder.rs` L946, L1065).
- **No check after signing.** In `sign_matching_keys` (L264-325), `check_signature` appears once, at L299, inside the test of an already stored signature (L297-305). The new signature from `make_sig` (L307) gets its sighash byte (L308-310) and is inserted into `psbt.inputs[..].proprietary` (L318-320); L306-321 contain no check (script).
- **Re-sign of the same message.** The comment at L297 says never to sign the same message twice, and L302-303 skip the key only when the stored signature is valid. A stored signature that fails, such as a faulted one, falls through to L307 and the same message is signed again. With the same aux that gives the same nonce (inferred from BIP 340 L150-151). A second copy of the same unsigned PSBT reaches L307 the same way.

### What lowers the impact

- BIP 340 L161 allows a constant aux, so a constant aux alone is not wrong. Harm needs a caller who passes a constant aux **and** an induced fault in the signing device.
- The crate exports an opt-in verifier: `verify_finalized_psbt_input` (L709-728) runs `verify_p2mr_input` (L600), which checks ECC signatures with `verify_schnorr` (L466). The module's Signing steps name it after `finalize_psbt` (L38-40). Nothing in `src/` outside `src/p2mr/mod.rs`, and nothing in `examples/`, calls it, `verify_p2mr_input` or `check_signature` (script, git grep over `src` and `examples`); `finalize_psbt` does not call it.
- Every pinned call of the two signers is a test with a constant aux: 10 calls, 8 in `tests/p2mr.rs` and 2 in `tests/p2mr_regtest.rs`, with aux values `[0; 32]`, `[1; 32]`, `[7; 32]`, `[8; 32]` and `[0x11; 32]`; no call outside `tests/` (script, whole-tree `git grep -n -E 'sign_ecc(_xpriv)?\('`).
- `SECURITY.md` L3: the fork "is experimental and must not hold real funds".

### What raises the impact

- **The finalize path never verifies.** `Wallet::finalize_psbt` (`src/wallet/mod.rs` L1665-1667) runs `try_finalize_psbt_with` (L1687-1771), which calls `desc.satisfy` with a `PsbtInputSatisfier` (L1730-1731); L1687-1771 contain no signature check, and `src/wallet/mod.rs` never names the three checking functions (script). In the patched miniscript at 6db34cb1, `Descriptor::satisfy` uses `get_satisfaction` (`src/descriptor/mod.rs` L527), whose `Mr` arm (L498) is `Mr::get_satisfaction` (`src/descriptor/mr.rs` L1127-1153); that calls `MrLeaf::satisfy` (L432-464), which takes signatures from `lookup_mr_sig` (L441) and keeps the smallest with no check. `lookup_mr_sig` (`src/psbt/mod.rs` L272-277) returns a clone of the proprietary bytes. The module notes say the library "does not sign or verify" (`mr.rs` L39-41), and the miniscript finalizer's P2MR check covers "only the Merkle commitment"; "verifying the signatures is left to the caller" (`src/psbt/finalizer.rs` L396-398) (script). So a faulted signature can be finalized and broadcast unless the caller runs the opt-in verifier.
- **One account key behind every child key (inferred).** `wallet_descriptors` builds `<account>/0/*` and `<account>/1/*` (L93-103, README L14), non-hardened children of an account given as an xpub expression (L97). The account xpub, with its chain code, is in `public_descriptor` (`src/wallet/mod.rs` L1648-1649, "watch-only") and, when `add_global_xpubs` is set (`src/psbt/params.rs` L438-445), in the PSBT's global xpubs (`src/wallet/mod.rs` L1947, L3090); `sign_ecc_xpriv` signs keys found through `tap_key_origins` (L374, L378). By BIP 32, one child private key and the account xpub give the account private key, so every address key of that chain (inferred). FND-025241 made the same point ("the keys are non-hardened, so the xpub then yields the parent") and was still ruled low: this widens the impact, it does not raise the tier.

### The codebase it comes from adopted verify-after-sign

The fork's `CHANGELOG.md` keeps upstream BDK's history. Under the upstream v0.22.0 heading (L946) it lists "Verify signatures after signing." (L957, upstream `#718`) (script). That entry is about BDK's older signer module (inferred), which L168 says is deprecated; the pin has no file of it (the only file named `signer.rs` is `src/shrincs/signer.rs`, script). The new P2MR ECC path does not carry that check. `CHANGELOG.md` is not in the pin record's path list, so it is cited here and not in `pins:`: [L946-L957](https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/CHANGELOG.md#L946-L957).

### Scope

The target is `COD-bdk-hashcover-p2mr-sign` ("sign_ecc / sign_ecc_xpriv / sign_shrincs PSBT signing loops in src/p2mr/mod.rs"), on the campaign pin `PIN-EXT-ext-bdk-hashcover`, the code under review rather than a third-party library. The pin record says `constant_time_claim: false`, so this record makes no timing claim: it is about faults and about releasing unchecked signatures, and it claims no defect in libsecp256k1 or its Rust bindings.

### Severity

Low, as `claimed_severity` says. Precedent first (CALIBRATION 5): FND-025241 has the same mechanism (a deterministic nonce, no verification, a re-sign of a saved PSBT copy) and its decision reads: "Severity: the attack needs a physical fault in the signing device plus a re-sign of a saved PSBT. That is a defence-in-depth gap, so low is right." FND-001105 was ruled medium ("This fits medium: a misuse hazard not guarded by the spec"), but its title says `sign_pqc` signs "with zero aux and no check before release": the zero aux is fixed in code. Here a caller who passes fresh aux keeps BIP 340's hedging, so the case is weaker than FND-001105 and medium is not claimed. The missing warning is still a defect under CALIBRATION 1 case 4; the experimental label lowers it by one.

### Relation to earlier records

- Search: MCP `search` once with a fixed query set on the question (fresh aux randomness; aux_rand caller obligation; sign_ecc; sign_ecc_xpriv; the target node; sign_schnorr_with_aux_rand; sign_matching_keys; the parent and lead titles), three re-read at limit 50, then a fixed set on the mechanism (aux_rand; verify after sign; fault attack Schnorr; unverified signature released PSBT; deterministic nonce fault hashcover; sign_ecc_xpriv fault; bdk-hashcover signature not verified before insert; constant aux BIP 340 fault injection). Each hit was read with MCP `get`; `duplicate_check` ran on this title and claim.
- No duplicate. No finding on bdk-hashcover claims the missing check after signing or the missing aux guidance.
- Related: FND-025241 and FND-001105 (above) are on bdk-dev, another repository and function; under CALIBRATION 4 that makes this one new. FND-047672 (no test signs two inputs with one ECC key in one call) and FND-109068 (no test covers rejecting an invalid stored P2MR signature) are test gaps on this target. FND-050386 (`MrLeaf::satisfy` keeps the k shortest entries without checking them) is another consequence of the same unchecked satisfier.
- Null results: GRV-162511 (the parent) and GRV-032690 found that one aux across inputs and leaves still gives distinct nonces, because each signs its own message. That stays true. GRV-162511 also notes in passing that hedging is "reduced if aux fixed known"; this record files that caveat, together with the same message signed again and release without a check. GRV-090144, on net-node and net-wallet, found that P-521 spend signing leaves fresh aux and the pre-return check to the caller, and the signet example checks before broadcast. Here no example or non-test caller checks.

### The strongest case against this finding

BIP 340 calls both measures recommendations, allows a constant aux, and lets a signer skip verification when it is too costly. The API accepts caller randomness, the crate exports a verifier, and the fork says it must not hold real funds. All true, and all reasons the claim is low. But the docs give a caller no reason to pass fresh aux, every in-repository caller passes a constant, and no step between signing and broadcast checks the signature unless the caller adds the opt-in verifier.

### Limits

- No fault was induced and no code was built or run. The key-recovery step is the standard BIP 340 equal-nonce algebra, worked through in the FND-025241 decision (inferred here). It depends on where the fault lands: a review of FND-025241 (REV-004090) says recovery needs a fault whose effect can be enumerated, and another (REV-004088) ruled it invalid, finding that a faulted run leaks nothing without a known fault delta. Nodes reject an invalid signature, so the harm is only what a faulted one tells whoever sees the PSBT (inferred).
- libsecp256k1's BIP 340 signing does not itself verify (`secp256k1_schnorrsig.h`: "does not verify the resulting signature"; library source not pinned).
- Whether a deployed hashcover wallet passes fresh aux or calls the verifier is not in the pin: the crate has no non-test caller of the two signers.
- `sign_shrincs` and SHRINCS signing are outside this record.
- Callers outside the pinned trees (downstream crates, other branches) were not searched.

## Subagent verification

A claude subagent researched and drafted this record, a second claude subagent checked every statement against the pin and its corrections are applied, and the operator checked the key line citations against the pin.

## Reproduction script

`HASHCOVER=<clone with 30a15c69> MINISCRIPT=<clone with 6db34cb1> BIP340=<bip-0340.mediawiki> python3 -I aux_verify.py` (standard library only; reads pinned text with `git show` and `git grep`, runs nothing pinned).

```python
#!/usr/bin/env python3
# aux_verify.py: prints, from git, the facts this record cites in bdk-hashcover at 30a15c69
# and in its miniscript branch at 6db34cb1, plus two lines of BIP 340.
# Reads pinned text with `git show` (data only); builds and runs nothing pinned; copies no code.
# Usage: HASHCOVER=<clone with 30a15c69> [MINISCRIPT=<clone with 6db34cb1>] BIP340=<bip-0340.mediawiki> python3 -I aux_verify.py
import os, re, subprocess

PIN = "30a15c6995f0318682f0fbda78baf60ad2d5305c"
MS = "6db34cb14f8b40e9a9603f52b5036f554a472d39"
REPO = os.environ["HASHCOVER"]
REPOS = {PIN: REPO, MS: os.environ.get("MINISCRIPT", REPO)}  # the miniscript branch may live in another clone

def git(*a, repo=REPO):
    return subprocess.run(["git", "-C", repo, *a], check=True, capture_output=True, text=True).stdout

def lines(rev, path):
    return git("show", f"{rev}:{path}", repo=REPOS[rev]).split("\n")

def rng(ls, a, b):  # 1-based, inclusive
    return "\n".join(ls[a - 1:b])

def has(text, pat):
    return re.search(pat, text, re.I) is not None

print("== 1. blobs")
for rev, path, want in [
    (PIN, "src/p2mr/mod.rs", "c96086275f1d1e0e6af53d17aea50c12005951c6"),
    (PIN, "src/wallet/mod.rs", "4f5bac55ad034d712456f06d1a67939639d6fc8d"),
    (PIN, "SECURITY.md", "d6d0ddb498db431b023416a1cac18e5dc1be8790"),
    (PIN, "Cargo.toml", "09b514c206255d94d9979b34e476953d8351efb8"),
    (MS, "src/descriptor/mr.rs", "26423bdf503998c78cc81c722f538729c380d0ab"),
    (MS, "src/psbt/mod.rs", "f6ef8a3ee0c8d2f4f2f8cff948d0d48e801d9021"),
    (MS, "src/psbt/finalizer.rs", "03da40bd8f8f53e1800aa24c088d33eddb74cf58"),
]:
    got = git("rev-parse", f"{rev}:{path}", repo=REPOS[rev]).strip()
    print(f"  {rev[:8]} {path}: {got[:8]} matches pin record: {got == want}")

m = lines(PIN, "src/p2mr/mod.rs")
print("== 2. what the docs say about aux (src/p2mr/mod.rs)")
FRESH = r"fresh|unique|reuse|repeat|never|must|random bytes|each call|per call"
for name, a, b in [("sign_ecc doc", 327, 331), ("sign_ecc_xpriv doc", 353, 360), ("module Signing section", 30, 40)]:
    t = rng(m, a, b)
    print(f"  {name} L{a}-{b}: names aux: {has(t, r'`aux`')}; any freshness word ({FRESH}): {has(t, FRESH)}")
print(f"  L331 says aux is the auxiliary randomness for BIP 340 signing: {has(m[330], 'auxiliary randomness for BIP 340')}")
print(f"  L359-360 say the same: {has(rng(m, 359, 360), 'auxiliary randomness for BIP 340')}")
print(f"  L40 names verify_finalized_psbt_input after finalize (L38): {'verify_finalized_psbt_input' in m[39]}, {'finalize_psbt' in m[37]}")

print("== 3. signing bodies")
for name, a, b in [("sign_ecc", 332, 351), ("sign_ecc_xpriv", 361, 391)]:
    t = rng(m, a, b)
    print(f"  {name} L{a}-{b}: sign_schnorr_with_aux_rand: {t.count('sign_schnorr_with_aux_rand')}; "
          f"caller aux passed: {bool(re.search(r'(?m)^\s*aux,\s*$', t))}; "
          f"any verify/check_signature: {has(t, r'verify|check_signature')}; any rng: {has(t, r'rng|random')}")
t = rng(m, 264, 325)
idx = [i + 264 for i, l in enumerate(m[263:325]) if "check_signature" in l]
print(f"  sign_matching_keys L264-325: check_signature at lines {idx}")
print(f"  L297 comment says never sign the same message twice: {has(m[296], 'Never sign the same message twice')}")
print(f"  L302-303: continue only when the stored signature is valid: {'valid.is_ok()' in m[301] and 'continue' in m[302]}")
print(f"  L307 make_sig: {'make_sig(' in m[306]}; L318-320 insert into proprietary: {'.proprietary' in m[318] and '.insert(psbt_key, signature)' in m[319]}")
print(f"  any verify or check_signature in L306-321: {has(rng(m, 306, 321), r'verify|check_signature')}")
print(f"  check_signature L444-479 verifies ECC with verify_schnorr at L466: {'verify_schnorr' in m[465]}")
print(f"  verify_finalized_psbt_input L710-728 ends in verify_p2mr_input: {'pub fn verify_finalized_psbt_input' in m[709] and 'verify_p2mr_input(' in m[726]}")

print("== 4. whole-tree git grep at the pin: sign_ecc / sign_ecc_xpriv calls and their aux")
hits = git("grep", "-n", "-E", r"sign_ecc(_xpriv)?\(", PIN).strip().split("\n")
calls = []
for h in hits:
    _, path, ln, text = h.split(":", 3)
    if "pub fn" in text:
        continue
    a = re.search(r"&\[(0x[0-9a-f]+|\d+); 32\]", text)
    calls.append((path, int(ln), a.group(0) if a else "?"))
for c in calls:
    print(f"  {c[0]}:{c[1]}  aux {c[2]}")
print(f"  calls: {len(calls)}; outside tests/: {sum(1 for c in calls if not c[0].startswith('tests/'))}; "
      f"distinct aux values: {sorted(set(c[2] for c in calls))}")
for sym in ["verify_finalized_psbt_input", "verify_p2mr_input", "check_signature"]:
    hs = [h.split(":", 3) for h in git("grep", "-n", sym, PIN, "--", "src", "examples").strip().split("\n") if h]
    print(f"  {sym} in src/ and examples/: {[f'{h[1]}:{h[2]}' for h in hs]}")

w = lines(PIN, "src/wallet/mod.rs")
print("== 5. finalize_psbt (src/wallet/mod.rs)")
print(f"  L1665 finalize_psbt calls try_finalize_psbt_with (L1666): {'pub fn finalize_psbt' in w[1664] and 'try_finalize_psbt_with' in w[1665]}")
fin = rng(w, 1687, 1771)
print(f"  L1687-1771: desc.satisfy with PsbtInputSatisfier at L1730-1731: {'desc.satisfy' in w[1730] and 'PsbtInputSatisfier' in w[1730]}; "
      f"any verify/check_signature: {has(fin, r'verify|check_signature')}")
print(f"  whole src/wallet/mod.rs mentions verify_p2mr_input/verify_finalized_psbt_input/check_signature: "
      f"{has(chr(10).join(w), r'verify_p2mr_input|verify_finalized_psbt_input|check_signature')}")
print(f"  L1649 public_descriptor (L1648 watch-only): {'pub fn public_descriptor' in w[1648]}, {'watch-only' in w[1647]}")
print(f"  global xpubs written at L1947 and L3090 when add_global_xpubs: {'psbt.xpub.insert' in w[1946]}, {'psbt.xpub.insert' in w[3089]}")

print("== 6. descriptors, docs, history")
print(f"  wallet_descriptors doc L93-99 names <account>/0/* (L94) and /1/* (L95): {'<account>/0/*' in m[93]}, {'<account>/1/*' in m[94]}; "
      f"xpub account example L97: {'xpub' in m[96]}; L101 builds <account>/<chain>/*: {'{chain}/*' in m[100]}")
print(f"  sign_ecc_xpriv reads tap_key_origins (L374): {'tap_key_origins' in m[373]}; derives the child (L378): {'derive_priv' in m[377]}")
r = lines(PIN, "README.md")
print(f"  README L14 names <account>/0/*: {'<account>/0/*' in r[13]}")
s = lines(PIN, "SECURITY.md")
print(f"  SECURITY.md L3 experimental, must not hold real funds: {has(s[2], 'experimental') and has(s[2], 'must not hold real funds')}")
c = lines(PIN, "CHANGELOG.md")
print(f"  CHANGELOG L946 heading v0.22.0: {c[945].strip() == '## [v0.22.0]'}; L957 verify signatures after signing: {has(c[956], 'Verify signatures after signing')}")
print(f"  CHANGELOG L168 says the signer module is deprecated: {has(c[167], 'signer') and has(c[167], 'deprecated')}")
tree = git("ls-tree", "-r", "--name-only", PIN).split("\n")
print(f"  files named signer.rs at the pin: {[p for p in tree if p.endswith('signer.rs')]}")
k = lines(PIN, "Cargo.toml")
print(f"  Cargo.toml L103-104 patches miniscript to rev {MS[:8]}: {'[patch.crates-io]' in k[102] and MS in k[103]}")

print("== 7. miniscript branch at 6db34cb1")
mr = lines(MS, "src/descriptor/mr.rs")
print(f"  mr.rs L39 says this library does not sign or verify: {has(mr[38], 'does not sign or verify')}")
print(f"  MrLeaf::satisfy L432-464 (lookup_mr_sig at L441): {'lookup_mr_sig' in mr[440]}; any verify: {has(rng(mr, 432, 464), 'verify')}")
print(f"  Mr::get_satisfaction L1127-1153 calls leaf.satisfy (L1145): {'leaf.satisfy' in mr[1144]}; any verify: {has(rng(mr, 1127, 1153), 'verify')}")
pm = lines(MS, "src/psbt/mod.rs")
print(f"  psbt/mod.rs lookup_mr_sig L272-277 clones the proprietary bytes: {'fn lookup_mr_sig' in pm[271] and '.cloned()' in pm[275]}; any verify: {has(rng(pm, 272, 277), 'verify')}")
fz = lines(MS, "src/psbt/finalizer.rs")
print(f"  finalizer.rs L396-398 commitment only, signatures left to the caller: {has(rng(fz, 396, 398), 'only the Merkle commitment') and has(rng(fz, 396, 398), 'left to the')}")
md = lines(MS, "src/descriptor/mod.rs")
print(f"  descriptor/mod.rs L498 Mr arm of get_satisfaction: {'Descriptor::Mr' in md[497] and 'get_satisfaction' in md[497]}; L527 satisfy uses it: {'get_satisfaction' in md[526]}")

print("== 8. BIP 340")
b = open(os.environ["BIP340"], encoding="utf-8").read().split("\n")
print(f"  L158 verify before returning, else abort; footnote says recommended: {'Verify(bytes(P), m, sig)' in b[157] and 'abort' in b[157] and 'recommended' in b[157]}")
print(f"  L161 aux should be fresh randomness at signing time: {'fresh randomness generated at signing time' in b[160]}; "
      f"also allows the 32 null bytes: {'constant array with 32 null bytes' in b[160]}")
print(f"  L150-151 nonce input is t = d xor hash(aux), then hash(t || P || m): {'xor' in b[149] and 't || bytes(P) || m' in b[150]}")
```

Output:

```text
== 1. blobs
  30a15c69 src/p2mr/mod.rs: c9608627 matches pin record: True
  30a15c69 src/wallet/mod.rs: 4f5bac55 matches pin record: True
  30a15c69 SECURITY.md: d6d0ddb4 matches pin record: True
  30a15c69 Cargo.toml: 09b514c2 matches pin record: True
  6db34cb1 src/descriptor/mr.rs: 26423bdf matches pin record: True
  6db34cb1 src/psbt/mod.rs: f6ef8a3e matches pin record: True
  6db34cb1 src/psbt/finalizer.rs: 03da40bd matches pin record: True
== 2. what the docs say about aux (src/p2mr/mod.rs)
  sign_ecc doc L327-331: names aux: True; any freshness word (fresh|unique|reuse|repeat|never|must|random bytes|each call|per call): False
  sign_ecc_xpriv doc L353-360: names aux: True; any freshness word (fresh|unique|reuse|repeat|never|must|random bytes|each call|per call): False
  module Signing section L30-40: names aux: False; any freshness word (fresh|unique|reuse|repeat|never|must|random bytes|each call|per call): False
  L331 says aux is the auxiliary randomness for BIP 340 signing: True
  L359-360 say the same: True
  L40 names verify_finalized_psbt_input after finalize (L38): True, True
== 3. signing bodies
  sign_ecc L332-351: sign_schnorr_with_aux_rand: 1; caller aux passed: True; any verify/check_signature: False; any rng: False
  sign_ecc_xpriv L361-391: sign_schnorr_with_aux_rand: 1; caller aux passed: True; any verify/check_signature: False; any rng: False
  sign_matching_keys L264-325: check_signature at lines [299]
  L297 comment says never sign the same message twice: True
  L302-303: continue only when the stored signature is valid: True
  L307 make_sig: True; L318-320 insert into proprietary: True
  any verify or check_signature in L306-321: False
  check_signature L444-479 verifies ECC with verify_schnorr at L466: True
  verify_finalized_psbt_input L710-728 ends in verify_p2mr_input: True
== 4. whole-tree git grep at the pin: sign_ecc / sign_ecc_xpriv calls and their aux
  tests/p2mr.rs:90  aux &[0; 32]
  tests/p2mr.rs:95  aux &[7; 32]
  tests/p2mr.rs:101  aux &[8; 32]
  tests/p2mr.rs:186  aux &[1; 32]
  tests/p2mr.rs:347  aux &[1; 32]
  tests/p2mr.rs:606  aux &[0; 32]
  tests/p2mr.rs:610  aux &[7; 32]
  tests/p2mr.rs:614  aux &[8; 32]
  tests/p2mr_regtest.rs:251  aux &[0x11; 32]
  tests/p2mr_regtest.rs:490  aux &[1; 32]
  calls: 10; outside tests/: 0; distinct aux values: ['&[0; 32]', '&[0x11; 32]', '&[1; 32]', '&[7; 32]', '&[8; 32]']
  verify_finalized_psbt_input in src/ and examples/: ['src/p2mr/mod.rs:40', 'src/p2mr/mod.rs:481', 'src/p2mr/mod.rs:710']
  verify_p2mr_input in src/ and examples/: ['src/p2mr/mod.rs:481', 'src/p2mr/mod.rs:600', 'src/p2mr/mod.rs:709', 'src/p2mr/mod.rs:727']
  check_signature in src/ and examples/: ['src/p2mr/mod.rs:299', 'src/p2mr/mod.rs:414', 'src/p2mr/mod.rs:444', 'src/p2mr/mod.rs:675']
== 5. finalize_psbt (src/wallet/mod.rs)
  L1665 finalize_psbt calls try_finalize_psbt_with (L1666): True
  L1687-1771: desc.satisfy with PsbtInputSatisfier at L1730-1731: True; any verify/check_signature: False
  whole src/wallet/mod.rs mentions verify_p2mr_input/verify_finalized_psbt_input/check_signature: False
  L1649 public_descriptor (L1648 watch-only): True, True
  global xpubs written at L1947 and L3090 when add_global_xpubs: True, True
== 6. descriptors, docs, history
  wallet_descriptors doc L93-99 names <account>/0/* (L94) and /1/* (L95): True, True; xpub account example L97: True; L101 builds <account>/<chain>/*: True
  sign_ecc_xpriv reads tap_key_origins (L374): True; derives the child (L378): True
  README L14 names <account>/0/*: True
  SECURITY.md L3 experimental, must not hold real funds: True
  CHANGELOG L946 heading v0.22.0: True; L957 verify signatures after signing: True
  CHANGELOG L168 says the signer module is deprecated: True
  files named signer.rs at the pin: ['src/shrincs/signer.rs']
  Cargo.toml L103-104 patches miniscript to rev 6db34cb1: True
== 7. miniscript branch at 6db34cb1
  mr.rs L39 says this library does not sign or verify: True
  MrLeaf::satisfy L432-464 (lookup_mr_sig at L441): True; any verify: False
  Mr::get_satisfaction L1127-1153 calls leaf.satisfy (L1145): True; any verify: False
  psbt/mod.rs lookup_mr_sig L272-277 clones the proprietary bytes: True; any verify: False
  finalizer.rs L396-398 commitment only, signatures left to the caller: True
  descriptor/mod.rs L498 Mr arm of get_satisfaction: True; L527 satisfy uses it: True
== 8. BIP 340
  L158 verify before returning, else abort; footnote says recommended: True
  L161 aux should be fresh randomness at signing time: True; also allows the 32 null bytes: True
  L150-151 nonce input is t = d xor hash(aux), then hash(t || P || m): True
```
