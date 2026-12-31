---
id: FND-335140
type: finding
title: SignatureHashSchnorr accepts default key_version 0 for 48/66-byte 0xc2 keys unchecked
summary: At hashstone PR 7, SignatureHashSchnorr defaults key_version to 0 (interpreter.h L344) and writes it for TAPSCRIPT_C2 (interpreter.cpp L1681) with no check tying it to key size; a 48-byte SHRINCS caller omitting it gets the 32-byte-key message. No pinned caller does; low interface defect.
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
task: TASK-997835
lease: LSE-384685
finding_type: impl-bug
claim: At bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0, SignatureHashSchnorr declares key_version with default 0 (src/script/interpreter.h L344) and its SigVersion::TAPSCRIPT_C2 branch (src/script/interpreter.cpp L1611-1616) documents 0x00/0x03/0x04 per key type but performs no validation, then serializes key_version at L1681. A caller handling a 48-byte SHRINCS or 66-byte P-521 key that relies on the default silently receives the key_version-0x00 (32-byte-key) signature message, which no accepted verifier path recomputes (CheckShrincsSignature/CheckP521Signature pass 0x03/0x04 at L1923/L1898); no assertion anywhere ties key_version to key size or leaf version. Every pinned caller passes the correct value today and no pinned signing path supports TAPSCRIPT_C2.
targets:
- COD-hashstone-pr7-tapscript-c2
- SPC-hashstone-tapscript-c2
claimed_severity: low
severity_argument: 'Concrete consequence for a direct or future signer: calling SignatureHashSchnorr with SigVersion::TAPSCRIPT_C2 for a 48- or 66-byte key and omitting key_version returns true with a digest carrying 0x00 (interpreter.cpp L1681), while verifiers recompute with 0x03 or 0x04 (L1923, L1898); a signature over it is accepted by no verifier path, and a stateful SHRINCS signing attempt would consume a one-time counter on an unspendable signature. In the pinned tree no signing path supports TAPSCRIPT_C2 (sign.cpp L86, L125, L153, L199 restrict to TAPROOT/TAPSCRIPT; no TAPSCRIPT_C2 token in sign.cpp, descriptor.cpp, psbt.cpp or psbt.h) and all pinned TAPSCRIPT_C2 callers pass the explicit values, so consensus, existing tests and security properties are unaffected. This is an interface precondition enforced only by callers and an omitted check in the public helper, matching the low row and the review rule for unvalidated helper preconditions.'
assumptions:
- PIN-EXT-ext-hashstone-rest is bitcoin-hashstone/bitcoin PR 7 at commit b469e9c9409301429f46a1fbeda005df702e7ca0; blob hashes were recomputed with git hash-object and match sources.txt.
- The question concerns the public C++ helper SignatureHashSchnorr and callers that can supply a public key separate from the helper; the helper itself takes no key length.
- No pinned production caller invokes SignatureHashSchnorr with TAPSCRIPT_C2 and the default key_version; the only TAPSCRIPT_C2 callers are the two verifier checkers, and the only signing helper refuses TAPSCRIPT_C2.
- Static source reading and a call-site/assert scanner only; no C++ build or node run was needed because the defect is the absence of a precondition check and the default argument's value.
- Comparison with shrincsnet/bitcoin-dev at PIN-R4-net-node is prose only and is not cited as a pin of this record.
evidence: 'Read at PIN-EXT-ext-hashstone-rest (bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0), blobs recomputed with git hash-object: src/script/interpreter.h f4d6ea0391e301f09bc3eb04680e8da3b3a525ab (L344 default uint8_t key_version = 0); src/script/interpreter.cpp 49112ff94aa1f95e4c4afdda35a0b3d1d7162330 (L1602-1616 switch with TAPSCRIPT and TAPSCRIPT_C2 merged and the key-type comment, no assert; L1678-1684 writes key_version unconditionally for IsTapscript; L368-411 EvalChecksigTapscript dispatches 48/66-byte keys only under TAPSCRIPT_C2 and only to CheckShrincsSignature/CheckP521Signature; L1855-1928 checkers: CheckSchnorrSignature default at L1876, CheckP521Signature explicit 0x04 at L1898, CheckShrincsSignature explicit 0x03 at L1923, each asserting its key size); src/script/sign.cpp 2eadb594a55c05ed5bae20d6632366d81e0d7e55 (L84-106 ComputeSchnorrSignatureHash asserts TAPROOT or TAPSCRIPT at L86 and calls the helper with the default at L104; L125, L153, L199 repeat
  the same restriction); test/functional/feature_tapscript_c2.py 7663202485a39eaaca42a053ce382aa869c32def (L358 signature over key_version 0 expects Invalid SHRINCS signature); test/functional/feature_p521_tapscript.py 1c7121fdd89c2baf8be839a70de4957ffcd21a39 (L253-256 signatures over key_version 0 and 0x01 expect Invalid P-521 signature). Read at PIN-EXT-ext-hashstone-bips (bitcoin-hashstone/bips 621d3bb8e3ccf8643a1313177a997361cb538d52), blob 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59: bip-tapscript-c2.md L150-159 key-size table (32/0x00, 48/0x03, 66/0x04) and L225-240 signature message definition. Read PIN-R4-net-node src/script/interpreter.cpp (blob 2f3989308d270872db9e1c869b9084d232eb8925) L1598-1625 for the assert comparison (not a pin of this record). Ran python3 check_key_version.py (white-box static scanner; output check_key_version.out): it confirmed L344 default, the C2 branch L1612-1616 with no assert, zero asserts mentioning key_version in interpreter.h/.cpp, all five pinned SignatureHashSchnorr
  call sites (sign.cpp L104; interpreter.cpp L1876, L1898, L1923; test/script_tests.cpp L1705), sign.cpp''s TAPROOT/TAPSCRIPT restriction, and zero TAPSCRIPT_C2 occurrences in sign.cpp, descriptor.cpp, psbt.cpp and psbt.h. No pinned code was compiled or executed.'
finder_confidence: 0.9
prior_art: 'FND-186932 reported the missing assert(key_version == 0) in the SigVersion::TAPSCRIPT branch and non-zero key_version reaching a 0xc0 message, and its first follow-up explicitly left open whether SignatureHashSchnorr guards key_version for TAPSCRIPT_C2; this check answers that open part for the C2 branch and the 48/66-byte default. FND-021374 is the analogous earlier finding on PIN-R4-net-node: SignatureHashSchnorr defaulted key_version=0 and lacked any key_version assertion in its P2MR_PQC branch (key_version 0 never valid there); reviews accepted it at low. Here 0x00 is valid for 32-byte keys in C2, so the C2 branch needs the key type or length to validate, and the pinned signing helper supports only TAPROOT/TAPSCRIPT. GRV-128287 only counted that existing C2 callsites pass 0x03/0x04 and did not examine the default argument or a missing assertion. Required prior records on the target read for context: GRV-195825 reads SignatureHashSchnorr''s precomputed-data layout but not
  key_version validation; FND-328675 concerns shared-vector lock-time/sequence coverage; FND-187440 and the other listed records concern vector coverage, not helper key_version preconditions. No prior record reports this default/unvalidated C2 precondition defect in hashstone PR 7.'
pins:
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.h
  blob: f4d6ea0391e301f09bc3eb04680e8da3b3a525ab
  lines: 341-345
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.h#L341-L345
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1602-1616
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1602-L1616
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1676-1684
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1676-L1684
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1855-1928
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1855-L1928
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 368-411
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L368-L411
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/sign.cpp
  blob: 2eadb594a55c05ed5bae20d6632366d81e0d7e55
  lines: 84-106
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/sign.cpp#L84-L106
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 150-159
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L150-L159
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 225-240
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L225-L240
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 355-360
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_tapscript_c2.py#L355-L360
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_p521_tapscript.py
  blob: 1c7121fdd89c2baf8be839a70de4957ffcd21a39
  lines: 248-257
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_p521_tapscript.py#L248-L257
links:
- type: about
  target: COD-hashstone-pr7-tapscript-c2
- type: cites
  target: FND-186932
- type: cites
  target: FND-021374
- type: cites
  target: GRV-128287
- type: cites
  target: GRV-195825
- type: cites
  target: FND-328675
- type: cites
  target: FND-187440
---

# SignatureHashSchnorr accepts default key_version 0 for 48/66-byte 0xc2 keys unchecked

## What the text says

The leaf-version rule assigns each public-key type its own one-byte key_version in the signature message: 0x00 for 32-byte keys, 0x03 for 48-byte SHRINCS keys and 0x04 for 66-byte P-521 keys. The helper that builds this message takes key_version as its last argument, defaults it to 0, and writes it into every tapscript message.

## The issue

This is about one implementation. The helper accepts leaf version 0xc2 without checking key_version against the key type and receives no key length. Called with the default for a 48- or 66-byte key, it returns the message carrying 0x00, the value assigned only to 32-byte keys. No assertion ties the argument to key size or leaf version; pinned verification callers pass the explicit values and no pinned signing path builds 0xc2 signatures.

## Does it matter

A signer or wallet that builds a 0xc2 signature through this helper and omits the argument receives the 0x00 message and produces a signature that no verifier using the key-type value accepts. Pinned callers pass the correct values, so consensus and existing tests are unaffected; a future or external signer is exposed.

## What would fix it

Pass the key type or key length into the helper and check key_version against the table, or require the argument explicitly for 0xc2 callers so the existing verifier checkers can share one checked mapping.

## Words I introduce

None beyond the source's own terms: key_version, public key type, leaf version, signature message.

# Working notes — LSE-384685 / TASK-997835 / ASK-033345

Baseline R4; target `COD-hashstone-pr7-tapscript-c2`; primary pin
`PIN-EXT-ext-hashstone-rest` (bitcoin-hashstone/bitcoin b469e9c94093).

## Answer in one paragraph

At the pinned PR 7 tree, `SignatureHashSchnorr` declares `uint8_t key_version = 0`
(`src/script/interpreter.h` L344, blob f4d6ea0391e301f09bc3eb04680e8da3b3a525ab).
Its `SigVersion::TAPSCRIPT_C2` branch is merged with `TAPSCRIPT` at
`src/script/interpreter.cpp` L1611-1616 (blob 49112ff94aa1f95e4c4afdda35a0b3d1d7162330),
states the key-type mapping in a comment ("key_version is 0 for 32-byte keys, and in
leaf version 0xc2 ... 0x03 for SHRINCS keys and 0x04 for P-521 keys"), and performs no
assertion or validation of `key_version`. At L1678-1684 the function writes
`ss << key_version` whenever `IsTapscript(sigversion)` holds, so a call with
`SigVersion::TAPSCRIPT_C2` that omits the argument writes `0x00`. No other part of the
signature-message computation depends on the public key type: the digest is therefore
identical to the digest for a 32-byte key in the same leaf, code-separator and annex
context. There is no assertion anywhere in the pinned tree tying `key_version` to key
size or leaf version (`grep` over interpreter.h/.cpp returns none; script
`check_key_version.py`).

BIP text `bip-tapscript-c2.md` (blob 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59) L150-159
fixes key type by key length with key_version 0x00 / 0x03 / 0x04, and L225-240 defines
msg with key_version from that table. A signature over the 0x00 message for a 48-byte
key is accepted by no verifier path: `EvalChecksigTapscript` dispatches 48-byte keys to
`CheckShrincsSignature` and 66-byte keys to `CheckP521Signature` only under
`TAPSCRIPT_C2` (interpreter.cpp L378-380, L404-411), and those checkers pass
`/*key_version=*/0x03` and `/*key_version=*/0x04` explicitly (L1923, L1898).
Pinned negative tests confirm that signature over key_version 0 fails:
`test/functional/feature_tapscript_c2.py` L358 (blob
7663202485a39eaaca42a053ce382aa869c32def) and
`test/functional/feature_p521_tapscript.py` L253-256 (blob
1c7121fdd89c2baf8be839a70de4957ffcd21a39).

## What the pinned tree does and does not reach

- Only five `SignatureHashSchnorr` call sites exist in the pinned tree:
  - `src/script/sign.cpp` L104 (blob 2eadb594a55c05ed5bae20d6632366d81e0d7e55), inside
    `ComputeSchnorrSignatureHash`, which asserts
    `sigversion == SigVersion::TAPROOT || sigversion == SigVersion::TAPSCRIPT` at L86
    and therefore cannot be called with `TAPSCRIPT_C2`. No TAPSCRIPT_C2 token appears
    in sign.cpp, descriptor.cpp, psbt.cpp or psbt.h.
  - interpreter.cpp L1876 (`CheckSchnorrSignature`, 32-byte key, default 0), L1898
    (`CheckP521Signature`, explicit 0x04), L1923 (`CheckShrincsSignature`, explicit
    0x03). Each checker asserts its key length and sigversion (L1858-1860, L1886-1888,
    L1908-1910).
  - test/script_tests.cpp L1705 (TAPROOT).
- Thus all pinned callers pass correct values, and no pinned signing path supports
  SHRINCS/P-521 0xc2 signatures. The defect is the public helper's default/invariant:
  the key-type mapping is documented at L1614-1616 but not enforced anywhere, so a
  direct/future signing caller that omits the argument silently gets a wrong digest.
- Comparison with PIN-R4-net-node `src/script/interpreter.cpp` (blob
  2f3989308d270872db9e1c869b9084d232eb8925): L1612 asserts `key_version == 0` for
  TAPSCRIPT, L1624 asserts `key_version == 0 || hybrid` for P2MR_ECC; its P2MR_PQC
  branch (L1614-1618) also has no assert, which FND-021374 already reported at low.
  The hashstone PR 7 TAPSCRIPT assert was dropped (FND-186932); the C2 branch has no
  check at all and this is the follow-up FND-186932 raised.

## Why a finding, not null-result / already-reported

- FND-186932 reports the missing `assert(key_version == 0)` in the `TAPSCRIPT`
  (leaf 0xc0) branch and non-zero key_version on TAPSCRIPT; it explicitly leaves the
  TAPSCRIPT_C2 key_version guard open in its first follow-up. This lead asks exactly
  that C2 question (default 0 for 48-byte key, no assertion tying key_version to key
  size or leaf version), so it is not a duplicate.
- GRV-128287 only counted that pinned TAPSCRIPT_C2 callsites pass 0x03/0x04; it did
  not examine the default parameter, the absence of an assertion, or a caller omitting
  the argument.
- FND-021374 is the same class of helper defect on a different pin/implementation
  (net-node P2MR_PQC): default key_version 0 is never valid there, whereas in hashstone
  0 is valid for 32-byte keys in C2, so the helper cannot infer key type at all. The
  consequence is the same low-severity interface footgun: a signer omitting the
  argument silently gets a digest no verifier accepts. Reviews of FND-021374 accepted
  `low`.
- Required-list prior record GRV-195825 also reads SignatureHashSchnorr (Init and
  call layout) but does not examine key_version defaults; FND-328675 and the other
  required records concern vector coverage, not this API precondition.

## Fix direction

Pass key type/key length into `SignatureHashSchnorr` (or a wrapper) and validate
key_version against the table (0x00/0x03/0x04 for 32/48/66-byte keys in 0xc2), or make
the argument mandatory for TAPSCRIPT_C2 callers so the mapping lives in one checked
place. Note an assert that key_version is in {0,0x03,0x04} alone would not catch a
48-byte key with 0x00; the key type must be supplied or checked at the caller that has
the public key.

## Commands / files

- `git hash-object` on pinned interpreter.h, interpreter.cpp, sign.cpp,
  feature_tapscript_c2.py, feature_p521_tapscript.py, bip-tapscript-c2.md; blobs match
  sources.txt.
- `python3 check_key_version.py` (output `check_key_version.out`) performs the static
  census: default L344, C2 branch L1612-1616 with no assert, all 5 call sites, no
  `assert` mentioning key_version anywhere, sign.cpp restricted to TAPROOT/TAPSCRIPT,
  zero TAPSCRIPT_C2 tokens in the signing/descriptor/PSBT files.
- No pinned code compiled or executed; no arithmetic beyond line/serialization
  reading was needed.


## Script check_key_version.py

```python
#!/usr/bin/env python3
"""Static census of key_version handling in the pinned hashstone PR 7 tree.
Reads pinned files only; runs no pinned code.
"""
import pathlib, re, subprocess

PIN = pathlib.Path("pins/bitcoin-hashstone--bitcoin-b469e9c9409301429f46a1fbeda005df702e7ca0")
BIP = pathlib.Path("pins/bitcoin-hashstone--bips-621d3bb8e3ccf8643a1313177a997361cb538d52")

def blob(p):
    return subprocess.check_output(["git", "hash-object", str(p)], text=True).strip()

h = (PIN/"src/script/interpreter.h").read_text()
c = (PIN/"src/script/interpreter.cpp").read_text()
s = (PIN/"src/script/sign.cpp").read_text()

hl = h.splitlines()
cl = c.splitlines()
print("blob interpreter.h", blob(PIN/"src/script/interpreter.h"))
print("blob interpreter.cpp", blob(PIN/"src/script/interpreter.cpp"))
print("blob sign.cpp", blob(PIN/"src/script/sign.cpp"))
print("blob bip-tapscript-c2.md", blob(BIP/"bip-tapscript-c2.md"))

# 1. default in header
for i, line in enumerate(hl, 1):
    if "SignatureHashSchnorr" in line and "key_version = 0" in line:
        print(f"header default L{i}: {line.strip()}")

# 2. C2 switch branch and first assert after it
for i, line in enumerate(cl, 1):
    if "case SigVersion::TAPSCRIPT_C2:" in line and i > 1600:
        print(f"C2 branch starts L{i}")
        for j in range(i, min(i+10, len(cl))+1):
            print(f"  L{j}: {cl[j-1]}")
        break

# 3. is any assert mentioning key_version anywhere in interpreter files?
for name, text in [("interpreter.h", h), ("interpreter.cpp", c)]:
    hits = [(i, l.strip()) for i, l in enumerate(text.splitlines(), 1)
            if "key_version" in l and "assert" in l]
    print(f"asserts mentioning key_version in {name}: {hits}")

# 4. every call site in the pinned tree
calls = []
for p in PIN.rglob("*"):
    if p.is_file() and p.suffix in {".cpp", ".h", ".cc", ".hpp"}:
        try:
            t = p.read_text()
        except Exception:
            continue
        for i, l in enumerate(t.splitlines(), 1):
            if re.search(r"\bSignatureHashSchnorr\s*\(", l) and "bool SignatureHashSchnorr" not in l and "template bool" not in l:
                calls.append((str(p.relative_to(PIN)), i, l.strip()))
print("call sites:", len(calls))
for x in calls:
    print(" ", x)

# 5. signing helper restriction
for i, l in enumerate(s.splitlines(), 1):
    if "ComputeSchnorrSignatureHash" in l or ("assert" in l and "TAPROOT" in l) or "SignatureHashSchnorr" in l:
        print(f"sign.cpp L{i}: {l.strip()}")

# 6. no C2 in signing stack
for rel in ["src/script/sign.cpp", "src/script/descriptor.cpp", "src/psbt.cpp", "src/psbt.h"]:
    t = (PIN/rel).read_text()
    print(f"TAPSCRIPT_C2 in {rel}:", t.count("TAPSCRIPT_C2"))
```
