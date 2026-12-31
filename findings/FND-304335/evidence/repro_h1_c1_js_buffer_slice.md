# Live Node.js v22.23.5 Reproduction — `BP-WG/schnorr448@96710ea2` JS `Buffer.prototype.slice()` View Aliasing

Verified against unmodified `js/src/{keys,decaf448,bip32,schnorr,musig2}.js` at commit `96710ea251eceb396934b4457f611421f7b0b9f8` using Node.js v22.23.5 with a minimal Wasm ABI shim (the aliasing and `finally { zeroize(...) }` wipe happen completely in JavaScript).

## Observed Output
```text
[PASS] 1A: Tweak.fromBytes(Buffer) silently zeroes tweak on first use -> second tweakAdd silently applies 0 (key mismatch, no error)!
[PASS] 1B: Keypair.fromSecretKey(SecretKey.fromBytes(Buffer)) immediately wipes secret and returns bricked Keypair (throws INVALID_SECRET_KEY)!
[PASS] 1C: Scalar.fromBytes(Buffer) silently zeroes scalar on Element.scalarMulBase -> subsequent call silently computes 0*G!
[PASS] 1D: ExtendedSecretKey.fromBytes(Buffer) destroys caller input Buffer in place and returns all-zero secret ExtendedSecretKey with no error!
[PASS] 1E: Tweak.toScalar() / SecretKey.toScalar() / SecretKey.fromScalar() silently wipe source object to zero on Buffer input!
[PASS] 1F: Mutating caller Buffer or .toBytes() mutates validated PublicKey / Signature / ChainCode #bytes in place!
```

## Minimal Standalone JS Mechanism Proof (Zero External Dependencies)
```js
const buf = Buffer.from([1, 2, 3, 4]);
console.log(buf instanceof Uint8Array); // true
const stored = buf.slice();             // Buffer.prototype.slice() -> SHARED VIEW
const tmp = stored.slice();             // SHARED VIEW again
tmp.fill(0);                            // simulates finally { zeroize(tmp); }
console.log([...stored], [...buf]);     // [0, 0, 0, 0] [0, 0, 0, 0]
```
