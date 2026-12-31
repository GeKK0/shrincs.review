---
id: "FND-304335"
type: "finding"
title: "schnorr448 JS bindings use Buffer.slice() view aliasing, silently zeroing tweaks and keys in Node.js"
summary: "In BP-WG/schnorr448 (96710ea2), all 12 JS crypto classes copy byte inputs via .slice(). Because Node.js Buffer passes instanceof Uint8Array yet Buffer.prototype.slice() returns a shared view, internal finally { zeroize(...) } blocks silently wipe tweaks, scalars, and secret keys to all zeros."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-994349"
lease: "LSE-350069"
pins:
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "402-415"
    symbol: "JS/Wasm Node.js and browser wrapper summary (js/src/{keys,decaf448,bip32,schnorr,musig2}.js)"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L402-L415"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "850-862"
    symbol: "Zeroization and secret lifecycle guarantees across language bindings (L854)"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L850-L862"
links:
  - type: "about"
    target: "IMP-ext-schnorr448"
  - type: "about"
    target: "COD-ext-schnorr448-c-api"
  - type: "cites"
    target: "FND-154948"
targets: ["IMP-ext-schnorr448", "COD-ext-schnorr448-c-api"]
finding_type: "impl-bug"
claim: "In BP-WG/schnorr448 commit 96710ea251eceb396934b4457f611421f7b0b9f8, all twelve JavaScript wrapper classes across js/src/{keys,decaf448,bip32,schnorr,musig2}.js check `bytes instanceof Uint8Array` and call `bytes.slice()` inside `fromBytes()`, `toBytes()`, and `clone()` assuming `.slice()` allocates an independent copy. In Node.js, `Buffer` subclasses `Uint8Array` (so `Buffer.from(...) instanceof Uint8Array` is `true`), yet `Buffer.prototype.slice()` overrides `Uint8Array.prototype.slice()` to return a zero-copy view sharing the same backing `ArrayBuffer`. Because internal methods call `toBytes()` and wipe the returned temporary inside `finally { zeroize(...); }`, passing any Node.js `Buffer` causes: (1) silent zero-tweak corruption where `pk.tweakAdd(tw)` zeroes `tw` to `Tweak.zero()` and the subsequent `sk.tweakAdd(tw)` succeeds silently applying zero, producing permanently mismatched `(sk, pk + tw*G)` keys with no error; (2) silent zero-scalar corruption in `Element.scalarMulBase(Scalar.fromBytes(buf))`; (3) silent all-zero `ExtendedSecretKey` construction in `ExtendedSecretKey.fromBytes(buf)` (wiping `skSlice` before `fromParts`) and bricked `Keypair.fromBytes(buf)` / `Keypair.fromSecretKey(...)`; and (4) post-validation bypass where mutating the caller's `Buffer` or `toBytes()` output mutates internal `#bytes` of validated `PublicKey`, `Signature`, `PubNonce`, `AggNonce`, `PartialSignature`, `KeyAggContext`, `Element`, and `ChainCode` objects in place."
claimed_severity: "medium"
severity_argument: "Fits the medium row of policy/severity.yaml: standard Node.js Buffer inputs trigger silent cryptographic key-tweak mismatch and zero-scalar / all-zero extended-key corruption with zero errors across the published JS/Node wrapper (README.md L404, L411, L854), alongside post-validation state mutation across all 12 classes."
assumptions:
  - "A Node.js caller passes a standard Node.js Buffer (from crypto.randomBytes, fs.readFileSync, Buffer.from, or network/DB drivers) to any schnorr448 JS wrapper constructor such as Tweak.fromBytes, SecretKey.fromBytes, Scalar.fromBytes, ExtendedSecretKey.fromBytes, Keypair.fromBytes, or PublicKey.fromBytes."
evidence: "Static inspection of js/src/keys.js (L55, 88-101, 155-234, 295-385, 437-446), js/src/decaf448.js (L70-121, 305-387), js/src/bip32.js (L45-57, 276-303), js/src/schnorr.js (L52-174), and js/src/musig2.js, plus live Node.js v22.23.5 execution against unmodified js/src/*.js (evidence/repro_h1_c1_js_buffer_slice.md) confirming all six failure modes without any stub-induced artifact."
evidence_receipts:
  - claim: "fromBytes(), toBytes(), and clone() across js/src/{keys,decaf448,bip32,schnorr,musig2}.js call .slice() after instanceof Uint8Array and wipe toBytes() outputs in finally { zeroize(...); }."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "js/src/*.js sit outside the 13-file manifest of PIN-EXT-ext-schnorr448; verified directly at commit 96710ea251eceb396934b4457f611421f7b0b9f8 anchored to pinned README.md."
  - claim: "Node.js v22.23.5 execution confirms Buffer.prototype.slice() aliasing silently zeroes Tweak, Scalar, ExtendedSecretKey, and Keypair in place and allows post-validation mutation of PublicKey/Signature."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Executed against unmodified js/src/*.js using a minimal Wasm ABI shim because zig is absent in this environment; the aliasing and finally-zeroize wipe occur purely inside JS before/after the Wasm call."
finder_confidence: 0.97
prior_art: "Checked live MCP duplicate_check (duplicate: false) and search. Distinct from FND-154948 (util.js zeroize copying secrets) and FND-154946 (counterNonceGen)."
---


## What the text says

In `BP-WG/schnorr448`, `README.md` (lines 404, 411, and 854) presents the JavaScript WebAssembly bindings for Node.js and browsers and states that wrapper classes manage secret zeroization safely. Across `js/src/keys.js`, `js/src/decaf448.js`, `js/src/bip32.js`, `js/src/schnorr.js`, and `js/src/musig2.js`, all twelve wrapper classes validate inputs with `instanceof Uint8Array`, copy them with `.slice()`, return internal bytes from `toBytes()` with `.slice()`, and wipe temporary `toBytes()` results in `finally` blocks.

## The issue

This finding is about the JavaScript bindings of `BP-WG/schnorr448`, not SHRINCS itself. In Node.js, `Buffer` inherits from `Uint8Array`, so `Buffer` inputs pass every `instanceof Uint8Array` check, yet `Buffer.prototype.slice()` returns a shared view of the same backing memory instead of an independent copy. Because internal methods call `toBytes()` and zeroize the returned slice in `finally`, Node.js `Buffer` inputs alias both internal state and the caller's buffer, causing first-use zeroization to wipe live tweaks, scalars, secret keys, and caller buffers in place without throwing an error.

## Does it matter

Yes. Standard Node.js APIs such as `crypto.randomBytes`, `Buffer.from`, and `fs.readFileSync` return `Buffer`. Tweaking a public key with `Tweak.fromBytes(buf)` silently wipes the tweak to zero so the matching `sk.tweakAdd(tw)` succeeds while applying zero, permanently desynchronizing secret and public keys. Likewise, `ExtendedSecretKey.fromBytes(buf)` silently returns an all-zero secret key, `Keypair.fromBytes(buf)` returns a wiped keypair, `Element.scalarMulBase` zeroes its scalar to compute `0 * G`, and mutating a caller `Buffer` alters validated public keys and signatures after validation.

## What would fix it

Replace every defensive `.slice()` copy on untrusted `Uint8Array` inputs and `toBytes()` / `clone()` outputs with `Uint8Array.prototype.slice.call(bytes)` or `new Uint8Array(bytes)` (which always allocates a fresh plain `Uint8Array` copy even when given a Node.js `Buffer`).

## Words I introduce

None.

---

## Detailed Analysis

### Root Cause
In Node.js, `Buffer.prototype` inherits from `Uint8Array.prototype` (`Buffer.from([1]) instanceof Uint8Array === true`), but overrides `slice()` to return a **non-copying view** into the same underlying `ArrayBuffer` (the opposite of `Uint8Array.prototype.slice()`, which always allocates a new copy).

Across all 12 classes in `BP-WG/schnorr448@96710ea251eceb396934b4457f611421f7b0b9f8`:
- `js/src/keys.js` (L55, L88–93, L97, L101, L155, L166–171, L184–189, L193, L197, L216–234, L295–309, L321, L348, L367–385, L437–446): `SecretKey`, `PublicKey`, `Tweak`, `Keypair`.
- `js/src/decaf448.js` (L70, L117, L121, L305, L330, L348–362, L372–387): `Element`, `Scalar`.
- `js/src/bip32.js` (L45, L57, L276–284, L289–303): `ChainCode`, `ExtendedSecretKey`, `ExtendedPublicKey`.
- `js/src/schnorr.js` (L52, L83, L169–174) & `js/src/musig2.js`: `Signature`, `PubNonce`, `AggNonce`, `PartialSignature`, `KeyAggContext`.

Every constructor stores `this.#bytes = bytes.slice()` (preserving the `Buffer` prototype and backing memory!) and every `toBytes()` returns `this.#bytes.slice()` (another view of the same backing memory!). Internal wrapper methods then do:
```js
const tw = tweak.toBytes();
try { /* call wasm */ } finally { zeroize(tw); }
```
When `#bytes` is a `Buffer`, `zeroize(tw)` overwrites `tweak.#bytes` AND the caller's original `Buffer` with zeros in place.

### Verified Failure Modes (Node.js v22.23.5)
See `evidence/repro_h1_c1_js_buffer_slice.md` for full runnable output against unmodified `js/src/*.js`:
1. **Silent zero-tweak key desynchronization (no error):** `tw = Tweak.fromBytes(buf)`; `pk.tweakAdd(tw)` succeeds and wipes `tw.#bytes` to `00^56`; calling `sk.tweakAdd(tw)` next succeeds silently with tweak `0`, yielding mismatched `(sk, pk + tw*G)`.
2. **Bricked `Keypair`:** `Keypair.fromBytes(buf)` and `Keypair.fromSecretKey(SecretKey.fromBytes(buf))` derive `publicKey()`, whose `finally { zeroize(skBytes); }` immediately wipes `#secret` to all zeros before returning the `Keypair`.
3. **Silent zero-scalar corruption (no error):** `Element.scalarMulBase(Scalar.fromBytes(buf))` zeroes the `Scalar` in `finally`; subsequent uses silently compute `0 * G`.
4. **Silent all-zero `ExtendedSecretKey` (no error):** `ExtendedSecretKey.fromBytes(buf)` calls `skSlice = bytes.subarray(0, 56)` -> `SecretKey.fromBytes(skSlice)` -> wipes `skSlice` in `finally` before `fromParts(sk, cc)` at `bip32.js:299`, returning an all-zero-secret `ExtendedSecretKey` while destroying the caller's `Buffer`.
5. **Self-wiping conversions:** `Tweak.toScalar()`, `SecretKey.toScalar()`, and `SecretKey.fromScalar()` wipe their own source object to zero.
6. **Post-validation mutation bypass:** Mutating the caller's `Buffer` or `obj.toBytes()` directly mutates `#bytes` inside already-validated `PublicKey`, `Signature`, `PubNonce`, `AggNonce`, `PartialSignature`, `KeyAggContext`, `Element`, and `ChainCode`.
