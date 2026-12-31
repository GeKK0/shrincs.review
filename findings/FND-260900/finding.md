---
id: "FND-260900"
type: "finding"
title: "Python and JS SecretKey tweak_add misreport zeroized keys and bindings propagate [0; 56] keys"
summary: "In BP-WG/schnorr448 (96710ea2), Python and JS SecretKey tweak_add/tweakAdd misreport a zeroized key as DerivationFailed (unlike Kotlin Keys.kt L156-158), while Python/JS/Kotlin clone/copy, from_parts/fromParts, and Python/Kotlin secret_key construct live objects holding [0; 56]."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.11"
  subagents:
    - model: "gemini"
      tool: "antigravity"
      role: "clean-room re-derivation and draft"
    - model: "gemini"
      tool: "antigravity"
      role: "independent verification and consistency audit"
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-976134"
lease: "LSE-301298"
pins:
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "402-414"
    symbol: "Swift, Kotlin, Python & JavaScript Wrappers table"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L402-L414"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "include/schnorr448.h"
    blob: "56882da8c8b8f608b5ac078170f5919a707eefa6"
    lines: "103-136"
    symbol: "schnorr448_status_t error contract and xprv struct layout"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/include/schnorr448.h#L103-L136"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/bip32.zig"
    blob: "bfcd69fb196ceb55f14233c88dd82f4f694b7b3f"
    lines: "196-203"
    symbol: "applyTweakSecret precondition contrasted with wrapper tweak_add"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/bip32.zig#L196-L203"
links:
  - type: "about"
    target: "IMP-ext-schnorr448"
  - type: "about"
    target: "COD-ext-schnorr448-c-api"
  - type: "cites"
    target: "FND-073399"
    note: "Prior finding covered src/c_api.zig statusFromError collapsing InvalidSecretKey/InvalidPublicKey in MuSig2 deterministic_sign and counter_nonce_gen; this finding covers decaf448_seckey_tweak_add error misreporting in Python/JS and post-zeroize() [0; 56] key propagation across Python/JS/Kotlin wrappers."
  - type: "cites"
    target: "GRV-052930"
    note: "Prior null result audited Zig src/bip32.zig applyTweakSecret where deriveChildSecret validates parent keys beforehand; language wrappers expose public SecretKey.zeroize() without that pre-validation."
  - type: "cites"
    target: "GRV-063176"
    note: "Prior null result documented at the standalone decaf448 C ABI layer that decaf448_pubkey_tweak_add and decaf448_seckey_tweak_add merge invalid keys and cancellation into DECAF448_ERR_INVALID_KEY (-4) and advised pre-validation; this finding audits the Python/JS/Kotlin wrappers where Kotlin adds that pre-check while Python and JS omit it and misreport zeroized keys as DerivationFailed, plus post-zeroize() [0; 56] key propagation."
  - type: "cites"
    target: "GRV-104246"
    note: "Prior null result checked Python ExtendedSecretKey constructors for secret/public pairing mismatch and buffer aliasing, not post-zeroize() [0; 56] SecretKey propagation."
targets:
  - "IMP-ext-schnorr448"
  - "COD-ext-schnorr448-c-api"
finding_type: "impl-bug"
claim: "In BP-WG/schnorr448 at commit 96710ea251eceb396934b4457f611421f7b0b9f8 (with submodule cyphernet-labs/decaf448.zig at af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7), decaf448_seckey_tweak_add (deps/decaf448.zig/src/keys.zig L84-97, src/c_api.zig L409-425) returns DECAF448_ERR_INVALID_KEY (-4) both for a zeroized input secret key (L87) and for tweak cancellation (sk + tweak) mod l == 0 (L94). While Kotlin (kotlin/src/main/kotlin/org/lnpbp/schnorr448/Keys.kt L156-158) explicitly checks for an all-zero key before calling C so a post-zeroize() key raises InvalidSecretKey, Python (python/src/schnorr448/keys.py L228-229) and JavaScript (js/src/keys.js L224-226) unconditionally map DECAF448_ERR_INVALID_KEY to DerivationFailedError / ErrorCode.DERIVATION_FAILED, misreporting a zeroized secret key as tweak cancellation. Separately, after public zeroize(), SecretKey.clone()/copy() (Python keys.py L255-257, JS keys.js L196-198, Kotlin Keys.kt L193), ExtendedSecretKey.from_parts()/fromParts() (Python bip32.py L301-311, JS bip32.js L269-285, Kotlin Bip32.kt L190-195), ExtendedSecretKey.clone()/copy() (Python bip32.py L423-425, JS bip32.js L408-410, Kotlin Bip32.kt L311), and Python/Kotlin ExtendedSecretKey.secret_key()/secretKey() (Python bip32.py L341-343, Kotlin Bip32.kt L228) bypass non-zero validation and construct live key objects holding [0; 56], contrary to the documented [1, l - 1] invariant and to JS ExtendedSecretKey.secretKey() (js/src/bip32.js L323-330)."
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'). Underlying C signing and derivation routines still validate secret keys and reject [0; 56] via validateSecretKey and fromBytesCanonical, so neither unforgeability nor key secrecy fails; the defect breaks cross-binding error classification and wrapper non-zero key invariants after zeroize()."
assumptions:
  - "Read-only static inspection of BP-WG/schnorr448 at commit 96710ea251eceb396934b4457f611421f7b0b9f8 and its declared submodule cyphernet-labs/decaf448.zig at af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7; no upstream code was compiled or executed (protocol F2)."
  - "A caller invokes tweak_add/tweakAdd, clone/copy, from_parts/fromParts, or Python/Kotlin secret_key/secretKey on a SecretKey, Keypair, or ExtendedSecretKey after calling its public zeroize() method (or exiting a context manager / AutoCloseable / Symbol.dispose block)."
evidence: "Read-only source audit of BP-WG/schnorr448 (96710ea251ec) wrapper files (python/src/schnorr448/{keys,bip32,error}.py, js/src/{keys,bip32,error}.js, kotlin/.../{Keys,Bip32}.kt, swift/.../{Keys,Bip32}.swift, rust/.../src/{keys,bip32}.rs) and submodule cyphernet-labs/decaf448.zig (af7a0c50c700) src/{keys,c_api}.zig and include/decaf448.h, paired with a self-contained stdlib-only python3 -I state-machine verification model with passing controls (reproduced in body)."
evidence_receipts:
  - claim: "Python keys.py L228-229 and JS keys.js L224-226 map DECAF448_ERR_INVALID_KEY unconditionally to DerivationFailed while Kotlin Keys.kt L156-158 pre-checks all-zero bytes, and clone/copy/from_parts plus Python/Kotlin secret_key bypass non-zero validation."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Wrapper files reside under python/, js/, kotlin/, swift/, rust/ and submodule deps/decaf448.zig outside the 13-entry manifest; verified by commit-pinned blob SHAs at 96710ea251ec and af7a0c50c700."
  - claim: "Clean-room stdlib-only python3 -I state-machine model confirms post-zeroize() tweak_add divergence (Python/JS DerivationFailed vs Kotlin InvalidSecretKey) and [0; 56] propagation vs JS secretKey() and C validateSecretKey controls."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Synthetic state-machine model only; no upstream Zig, C, Python, JS, or Kotlin code was compiled or executed under protocol F2."
finder_confidence: 0.95
prior_art: "Live MCP duplicate_check run across three phrasings returned duplicate=false (nearest matches FND-154949 and GRV-104246 at similarity 0.200). Distinct from FND-073399 (src/c_api.zig statusFromError collapsing InvalidSecretKey/InvalidPublicKey in MuSig2 deterministic_sign and counter_nonce_gen), GRV-063176 (C ABI layer of decaf448_pubkey_tweak_add/decaf448_seckey_tweak_add merging invalid keys and cancellation into -4, without auditing Python/JS/Kotlin wrapper pre-checks or [0; 56] propagation), GRV-052930 (Zig src/bip32.zig applyTweakSecret, where deriveChildSecret validates parent keys first), and GRV-104246 (Python ExtendedSecretKey pairing/aliasing check)."
---

# Python and JS SecretKey tweak_add misreport zeroized keys and bindings propagate [0; 56] keys

## What the text says

In `BP-WG/schnorr448` (`README.md`, lines 402-414; `include/schnorr448.h`, lines 103-136), the library exposes `SecretKey` and `ExtendedSecretKey` wrappers across Python, JavaScript, and Kotlin that document non-zero secret keys in `[1, l - 1]`, provide public `zeroize()` methods, and distinguish invalid-key errors from tweak cancellation (`DERIVATION_FAILED`). In `kotlin/src/main/kotlin/org/lnpbp/schnorr448/Keys.kt` (lines 156-158), `tweakAdd` checks for an all-zero key before calling `decaf448_seckey_tweak_add`, and `js/src/bip32.js` (lines 323-330) validates bytes inside `secretKey()`.

## The issue

This finding concerns the Python, JavaScript, and Kotlin bindings of `BP-WG/schnorr448`, not SHRINCS itself. Because `decaf448_seckey_tweak_add` returns `DECAF448_ERR_INVALID_KEY` both for an all-zero input key and for `(sk + tweak) mod l == 0`, Python (`keys.py`, lines 228-229) and JavaScript (`keys.js`, lines 224-226) misreport a zeroized secret key as `DerivationFailed` instead of `InvalidSecretKey`. Separately, `clone`/`copy`, `from_parts`/`fromParts`, and Python and Kotlin `secret_key`/`secretKey` copy raw bytes without checking for zero, constructing live key objects holding `[0; 56]`.

## Does it matter

Low. Underlying C signing and derivation routines still reject `[0; 56]`, so no signature can be forged, but Python and JavaScript callers cannot distinguish a zeroized key from tweak cancellation, and wrapper constructors silently spread invalid zeroized key objects.

## What would fix it

Reject all-zero secret bytes with `InvalidSecretKey` before calling `decaf448_seckey_tweak_add` in Python and JavaScript (matching `Keys.kt`, lines 156-158), and route `clone`/`copy`, `from_parts`/`fromParts`, and Python and Kotlin `secret_key`/`secretKey` through non-zero key validation.

## Words I introduce

None.

---

## Detailed technical analysis

### 1. Structural root cause across all five bindings

The pinned `BP-WG/schnorr448` repository (`96710ea251eceb396934b4457f611421f7b0b9f8`) ships five language wrappers (Rust, Swift, Kotlin, Python, JavaScript). Comparing all five explains why the discrepancy occurs specifically in the garbage-collected wrappers:

- **Rust and Swift (no public in-place `zeroize()`):** In `rust/schnorr448/src/keys.rs` (L161-278), `rust/schnorr448/src/bip32.rs` (L263-457), `swift/Sources/Schnorr448/Keys.swift` (L102-209), and `swift/Sources/Schnorr448/Bip32.swift` (L160-339), neither `SecretKey` nor `ExtendedSecretKey` exposes a public in-place `zeroize()` method; wiping happens only on `Drop` / `deinit`, after which the object is unreachable. Consequently, `rust/schnorr448/src/keys.rs` (L245-250) and `swift/Sources/Schnorr448/Keys.swift` (L178-180) validly assume that a live `SecretKey` is always canonical and non-zero, so `DECAF448_ERR_INVALID_KEY` from `decaf448_seckey_tweak_add` can only mean `(sk + tweak) mod l == 0`.
- **Python, JavaScript, and Kotlin (public in-place `zeroize()`):** Because garbage collection is non-deterministic, all three expose public `zeroize()` methods (and context-manager `__exit__` / `[Symbol.dispose]` / `AutoCloseable.close()`) that overwrite the internal 56-byte or 88-byte buffer with zeros while leaving the wrapper instance live and callable (`python/src/schnorr448/keys.py` L251-253, `bip32.py` L419-421; `js/src/keys.js` L254-257, `bip32.js` L416-419; `kotlin/.../Keys.kt` L196-198, `Bip32.kt` L314-316). That breaks the Rust/Swift invariant that every live `SecretKey` / `ExtendedSecretKey` holds a scalar in `[1, l - 1]`.

### 2. Commit-pinned source index (unlisted wrapper and submodule files)

Because `PIN-EXT-ext-schnorr448` lists 13 core manifest files (`README.md`, `include/schnorr448.h`, `src/*.zig`, `tests/*`), the wrapper and submodule files verified at the pinned commits are indexed below by exact commit-pinned `/blob/<40-sha>/` URL and verified Git blob SHA:

- `deps/decaf448.zig` submodule gitlink in `BP-WG/schnorr448@96710ea251eceb396934b4457f611421f7b0b9f8`: `cyphernet-labs/decaf448.zig` at `af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7`
  - `src/keys.zig` (blob `ef03eef5c52f408997e9728c8d4fbfe1df3a3b6e`, L84-97): https://github.com/cyphernet-labs/decaf448.zig/blob/af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7/src/keys.zig#L84-L97
  - `src/c_api.zig` (blob `4918a2f910d7d2625f322cc697e09cac63283f0c`, L98-105, L409-425): https://github.com/cyphernet-labs/decaf448.zig/blob/af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7/src/c_api.zig#L409-L425
  - `include/decaf448.h` (blob `bc76826cab8c6654e9b443c99a1f753c756ba351`, L64, L300-312): https://github.com/cyphernet-labs/decaf448.zig/blob/af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7/include/decaf448.h#L300-L312
- `python/src/schnorr448/keys.py` (blob `0d674cb2e4ed26b73bd7a8641867899f4dea6325`, L145-165, L218-231, L251-263, L463-500): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/python/src/schnorr448/keys.py#L218-L263
- `python/src/schnorr448/bip32.py` (blob `0854f31e9434ac4133f7203014de2fafadc3c989`, L301-322, L341-343, L419-431): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/python/src/schnorr448/bip32.py#L301-L343
- `python/src/schnorr448/error.py` (blob `54f2597e3c477b7294a5c4144a3dd4d00a5b209c`, L43-47, L85-89): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/python/src/schnorr448/error.py#L43-L89
- `js/src/keys.js` (blob `8d7b20ba5c0cea1fd8ed8159c075e07f0c4ab69a`, L133-156, L196-198, L212-235, L254-257, L458-490): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/js/src/keys.js#L196-L257
- `js/src/bip32.js` (blob `b1653743613dbbe589c6645a5d3f4489c3157879`, L269-304, L323-330, L408-419): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/js/src/bip32.js#L269-L330
- `js/src/error.js` (blob `2feaf5994b020757abf157749307bf5636b0f4e1`, L28-39): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/js/src/error.js#L28-L39
- `kotlin/src/main/kotlin/org/lnpbp/schnorr448/Keys.kt` (blob `c1e37fc64d52618e162f3922ddc0e8161b088552`, L14, L155-178, L193-198, L357, L392): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/kotlin/src/main/kotlin/org/lnpbp/schnorr448/Keys.kt#L155-L198
- `kotlin/src/main/kotlin/org/lnpbp/schnorr448/Bip32.kt` (blob `ae81f71da4a81b5efecd38787e5fada71ee0273b`, L190-211, L228, L311-316): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/kotlin/src/main/kotlin/org/lnpbp/schnorr448/Bip32.kt#L190-L228
- `swift/Sources/Schnorr448/Keys.swift` (blob `6552c70b557dd6881070ceb9537f7424e0975ccb`, L102-209, L174-185): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/swift/Sources/Schnorr448/Keys.swift#L174-L185
- `swift/Sources/Schnorr448/Bip32.swift` (blob `575b3fc481765d64205c081596888afba74174be`, L160-339): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/swift/Sources/Schnorr448/Bip32.swift#L160-L339
- `rust/schnorr448/src/keys.rs` (blob `4fe9e018ca8caaaa95499980ca9e68f5b551aa70`, L161-278, L237-253): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/rust/schnorr448/src/keys.rs#L237-L253
- `rust/schnorr448/src/bip32.rs` (blob `eca296aeb27811e69e9ec3bfaaaac947dde3f10b`, L263-457): https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/rust/schnorr448/src/bip32.rs#L263-L457

### 3. Defect 1: Post-`zeroize()` `tweak_add` / `tweakAdd` error misreporting in Python and JavaScript

1. **C/Zig behavior:** In `deps/decaf448.zig/src/keys.zig` (L84-97), `tweakAddSecret` returns `error.InvalidSecretKey` both when the input secret scalar is zero (L87) and when the tweaked sum `(sk + tweak) mod l` cancels to zero (L94). In `deps/decaf448.zig/src/c_api.zig` (L98-105, L409-425), `decaf448_seckey_tweak_add` maps `error.InvalidSecretKey` to `DECAF448_ERR_INVALID_KEY` (`-4`), matching `deps/decaf448.zig/include/decaf448.h` (L304-306).
2. **Kotlin pre-check (passing reference):** In `kotlin/.../Keys.kt` (L14, L155-178), `SecretKey.tweakAdd` explicitly compares `rawBytes` against the 56-byte zero buffer via `ctEq` at L156-158 and throws `Schnorr448Exception.InvalidSecretKey()` before calling C. Only when the input key is non-zero does L167 map `DECAF448_ERR_INVALID_KEY` to `Schnorr448Exception.DerivationFailed()`.
3. **Python and JavaScript omission:** Neither `python/src/schnorr448/keys.py` (`SecretKey.tweak_add`, L218-231) nor `js/src/keys.js` (`SecretKey.tweakAdd`, L212-235) performs this all-zero pre-check. Both unconditionally map `DECAF448_ERR_INVALID_KEY` to `DerivationFailedError` (`keys.py` L228-229) or `Schnorr448Error(ErrorCode.DERIVATION_FAILED)` (`keys.js` L224-226). The same misreporting propagates through `Keypair.tweak_add` (`keys.py` L471-474) and `Keypair.tweakAdd` (`keys.js` L466-470) after `kp.zeroize()`. Because `error.py` (L43-47, L85-89) and `error.js` (L28-29, L38-39) define distinct error codes and messages for a zero/non-canonical secret key versus tweak cancellation, a caller handling a zeroized key receives a false tweak-cancellation error in Python and JavaScript but an invalid-secret-key error in Kotlin.

### 4. Defect 2: Unvalidated `[0; 56]` key construction and propagation across Python, JavaScript, and Kotlin

All three managed bindings document `SecretKey` as holding a canonical non-zero scalar strictly in `[1, l - 1]` and enforce `decaf448_seckey_validate` on byte/scalar/hex constructors (`from_bytes`, `from_scalar`, `from_hex`). However, after calling public `zeroize()`, multiple wrapper methods copy raw internal bytes directly into new typed key objects without re-validating that the secret scalar is non-zero:

| Operation | Python (`python/src/schnorr448/`) | JavaScript (`js/src/`) | Kotlin (`kotlin/.../schnorr448/`) |
|---|---|---|---|
| `SecretKey.clone()` / `copy()` | `keys.py` L255-263 (`_from_raw_copy` L163-164): copies `[0; 56]`, no check | `keys.js` L196-198 (`new SecretKey(..., slice())`): copies `[0; 56]`, no check | `Keys.kt` L193 (`SecretKey(rawBytes.copyOf())`): copies `[0; 56]`, no check |
| `ExtendedSecretKey.from_parts()` / `fromParts()` | `bip32.py` L301-311: copies `seckey._raw` without `decaf448_seckey_validate` (unlike `from_bytes` L314-322) | `bip32.js` L269-285: copies `seckey.toBytes()` without validation (unlike `fromBytes` L287-304) | `Bip32.kt` L190-195: copies `seckey.rawBytes` without validation (unlike `fromBytes` L198-211) |
| `ExtendedSecretKey.secret_key()` / `secretKey()` | `bip32.py` L341-343 (`_from_raw_copy`): returns live `[0; 56]` `SecretKey` | `bip32.js` L323-330 (**control**): calls `SecretKey.fromBytes(skSlice)` and rejects `[0; 56]` | `Bip32.kt` L228 (`SecretKey(secretKeyBytes())`): returns live `[0; 56]` `SecretKey` |
| `ExtendedSecretKey.clone()` / `copy()` | `bip32.py` L423-431 (and empty-path `derive_path`/`derive_path_str` L375, L390): copies `[0; 56]` key | `bip32.js` L408-410 (and empty-path `derivePath`/`derivePathStr` L366, L383): copies `[0; 56]` key | `Bip32.kt` L311 (and empty-path `derivePath`/`derivePathStr` L265, L289): copies `[0; 56]` key |
| `Keypair.clone()` / `copy()` & `secretKey()` | `keys.py` L498-500 (**control**): `Keypair.clone()` calls `from_secret_key` -> `public_key()`, rejecting `[0; 56]`; `secret_key()` L463-465 returns `self._secret` directly | `keys.js` L458-460, L488-490: `secretKey()` and `clone()` copy `[0; 56]` without check | `Keys.kt` L357, L392: `secretKey()` and `copy()` copy `[0; 56]` without check |

The two internal controls (`js/src/bip32.js` L323-330 `ExtendedSecretKey.secretKey()` and `python/src/schnorr448/keys.py` L498-500 `Keypair.clone()`) demonstrate that rejecting zeroized keys at wrapper boundaries is inconsistent even within the same codebase. Security impact remains `low` because downstream C functions (`schnorr448_sign`, `decaf448_pubkey_from_seckey`, `schnorr448_bip32_derive_xprv`, `decaf448_seckey_validate`) all validate the 56-byte scalar against `[1, l - 1]` and reject `[0; 56]`.

### 5. Distinction from prior records

- `FND-073399` audited `src/c_api.zig` `statusFromError` collapsing `InvalidSecretKey` and `InvalidPublicKey` into `SCHNORR448_ERR_INVALID_KEY` in MuSig2 `deterministic_sign` and `counter_nonce_gen`; it did not examine `decaf448_seckey_tweak_add`, Python/JS `tweak_add` misreporting zeroized keys as `DerivationFailed`, or `[0; 56]` propagation via `clone`/`copy`/`from_parts`/`secret_key`.
- `GRV-063176` documented at the standalone `decaf448` C ABI layer that `decaf448_pubkey_tweak_add` and `decaf448_seckey_tweak_add` merge invalid input keys and zero/identity cancellation into `DECAF448_ERR_INVALID_KEY` (`-4`) and noted callers can pre-validate before tweaking; it did not audit the Python, JavaScript, and Kotlin wrappers (where Kotlin adds the all-zero pre-check at `Keys.kt` L156-158 while Python and JavaScript omit it) or post-`zeroize()` `[0; 56]` key propagation.
- `GRV-052930` audited Zig `src/bip32.zig` `applyTweakSecret` (L196-203), where the sole caller `deriveChildSecret` validates `parent.seckey` beforehand; it did not audit the language bindings where public `zeroize()` invalidates `SecretKey` in place.
- `GRV-104246` checked Python `ExtendedSecretKey`/`ExtendedPublicKey` constructors for secret/public pairing mismatch and caller-buffer aliasing (following `FND-154949`), without examining post-`zeroize()` `[0; 56]` propagation.

## Reproduction script

Clean-room stdlib-only `python3 -I` state-machine verification modeling `deps/decaf448.zig/src/keys.zig` (L46-50, L84-97) and the Python, JavaScript, and Kotlin wrapper error mappings and constructors (no upstream code was built or executed under protocol F2):

```python
L = (1 << 446) - 0x8335DC163BB124B65129C96FDE933D8D723A70AADC873D6D54A7BB0D
ZERO_56 = bytes(56)
DECAF448_OK, DECAF448_ERR_INVALID_KEY, DECAF448_ERR_INVALID_TWEAK = 0, -4, -5


def c_seckey_validate(sk: bytes) -> int:
    x = int.from_bytes(sk, "little")
    return DECAF448_OK if 1 <= x < L else DECAF448_ERR_INVALID_KEY


def c_seckey_tweak_add(sk: bytes, tw: bytes) -> tuple[int, bytes]:
    x, t = int.from_bytes(sk, "little"), int.from_bytes(tw, "little")
    if not (1 <= x < L):
        return DECAF448_ERR_INVALID_KEY, ZERO_56
    if not (0 <= t < L):
        return DECAF448_ERR_INVALID_TWEAK, ZERO_56
    out = (x + t) % L
    return (DECAF448_ERR_INVALID_KEY, ZERO_56) if out == 0 else (DECAF448_OK, out.to_bytes(56, "little"))


def wrapper_tweak_add(binding: str, sk: bytearray, tw: bytes) -> str:
    if binding == "kotlin" and bytes(sk) == ZERO_56:
        return "InvalidSecretKey"
    rc, _ = c_seckey_tweak_add(bytes(sk), tw)
    if rc == DECAF448_OK:
        return "OK"
    return "DerivationFailed" if rc == DECAF448_ERR_INVALID_KEY else "InvalidTweak"


def wrapper_clone_secret(sk: bytearray, validate: bool) -> tuple[bool, bytes]:
    raw = bytes(sk)
    return (False, ZERO_56) if (validate and c_seckey_validate(raw) != DECAF448_OK) else (True, raw)


def wrapper_from_parts(sk: bytearray, cc: bytes, validate: bool) -> tuple[bool, bytes]:
    raw = bytes(sk)
    return (False, ZERO_56) if (validate and c_seckey_validate(raw) != DECAF448_OK) else (True, raw + cc)


def wrapper_xprv_secret_key(binding: str, xprv: bytearray) -> tuple[bool, bytes]:
    sk_slice = bytes(xprv[:56])
    if binding == "js" and c_seckey_validate(sk_slice) != DECAF448_OK:
        return False, ZERO_56
    return True, sk_slice


sk_val = (42).to_bytes(56, "little")
tw_nonzero, tw_cancel, cc = (7).to_bytes(56, "little"), (L - 42).to_bytes(56, "little"), bytes([0x11] * 32)
for b in ("python", "js", "kotlin"):
    assert wrapper_tweak_add(b, bytearray(sk_val), tw_nonzero) == "OK"
    assert wrapper_tweak_add(b, bytearray(sk_val), tw_cancel) == "DerivationFailed"
sk_buf = bytearray(sk_val)
sk_buf[:] = ZERO_56
results_tweak = {b: wrapper_tweak_add(b, sk_buf, tw_nonzero) for b in ("python", "js", "kotlin")}
assert results_tweak == {"python": "DerivationFailed", "js": "DerivationFailed", "kotlin": "InvalidSecretKey"}
ok_clone, cloned = wrapper_clone_secret(sk_buf, validate=False)
ok_clone_ctrl, _ = wrapper_clone_secret(sk_buf, validate=True)
ok_parts, xprv_zero = wrapper_from_parts(sk_buf, cc, validate=False)
ok_parts_ctrl, _ = wrapper_from_parts(sk_buf, cc, validate=True)
xprv_sk = {b: wrapper_xprv_secret_key(b, bytearray(xprv_zero))[0] for b in ("python", "kotlin", "js")}
assert ok_clone and cloned == ZERO_56 and not ok_clone_ctrl
assert ok_parts and xprv_zero[:56] == ZERO_56 and not ok_parts_ctrl
assert xprv_sk == {"python": True, "kotlin": True, "js": False}
assert c_seckey_validate(cloned) == DECAF448_ERR_INVALID_KEY
print("PASS: valid tweak_add=OK, cancelling tweak_add=DerivationFailed (all 3 bindings)")
print(f"BUG1 post-zeroize tweak_add: {results_tweak}")
print(f"BUG2 post-zeroize clone/from_parts allow [0;56]: clone={ok_clone} (ctrl={ok_clone_ctrl}), from_parts={ok_parts} (ctrl={ok_parts_ctrl})")
print(f"BUG2 post-zeroize xprv.secret_key allows [0;56]: {xprv_sk} (js control rejects)")
print(f"CTRL c_seckey_validate([0;56]) = {c_seckey_validate(cloned)} (DECAF448_ERR_INVALID_KEY)")
```

Observed `python3 -I` output:

```text
PASS: valid tweak_add=OK, cancelling tweak_add=DerivationFailed (all 3 bindings)
BUG1 post-zeroize tweak_add: {'python': 'DerivationFailed', 'js': 'DerivationFailed', 'kotlin': 'InvalidSecretKey'}
BUG2 post-zeroize clone/from_parts allow [0;56]: clone=True (ctrl=False), from_parts=True (ctrl=False)
BUG2 post-zeroize xprv.secret_key allows [0;56]: {'python': True, 'kotlin': True, 'js': False} (js control rejects)
CTRL c_seckey_validate([0;56]) = -4 (DECAF448_ERR_INVALID_KEY)
```

## Subagent Verification

- `gemini` (`clean-room re-derivation and draft`): Read `BP-WG/schnorr448` (`96710ea251ec`) wrapper files across Python, JavaScript, Kotlin, Swift, and Rust plus submodule `cyphernet-labs/decaf448.zig` (`af7a0c50c700`) read-only, constructed the stdlib-only `python3 -I` state-machine verification model, and drafted the finding.
- `gemini` (`independent verification and consistency audit`): Independently re-fetched every cited file at `96710ea251ec` and submodule `af7a0c50c700` via read-only `gh api` (confirming `.gitmodules` and the `deps/decaf448.zig` gitlink SHA), verified every blob SHA, line range, constructor, and control path (`Keys.kt` L156-158, `bip32.js` L323-330, `keys.py` L498-500, downstream C validation in `schnorr.zig`/`bip32.zig`/`keys.zig`, and Rust/Swift `keys`/`bip32` absence of public `zeroize()`), re-ran the stdlib-only `python3 -I` reproduction script for exact output match, added explicit `GRV-063176` separation alongside `FND-073399`, `GRV-052930`, and `GRV-104246`, and tightened Rust/Swift `bip32` line citations and Python `Keypair.secret_key()` table completeness.
