---
id: "FND-356186"
type: "finding"
title: "No P2MR entry in pq_script_assets.json executes OP_CODESEPARATOR, leaving P2MR position binding untested"
summary: "All 4 OP_CODESEPARATOR entries in src/test/data/pq_script_assets.json spend witness v1 Taproot outputs; none of the 36 witness v2 P2MR entries contains opcode 0xab in its leaf script, leaving P2MR code-separator position commitment untested."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high"
      role: "adversarial skeptic verification"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1004551"
lease: "LSE-407475"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: >-
  Matches policy/severity.yaml (severity-4) informational: a concrete, actionable
  test-coverage defect in the pinned upstream vector corpus
  src/test/data/pq_script_assets.json that leaves P2MR OP_CODESEPARATOR
  position commitment untested. The pinned PR 7 interpreter shares
  EvalScriptImpl and SignatureHashSchnorr across P2TR and P2MR and commits
  m_codeseparator_pos properly, so no runtime or consensus bug is claimed.
claim: >-
  In bitcoin-hashstone/bitcoin at PIN-EXT-ext-hashstone-crypto (commit
  99618baa373ec6071356d464ae70a91950b965db, identical blob
  bbd10b27dfb115ee1d99ebb7a78e48ca36281e44 at PIN-EXT-ext-hashstone-rest commit
  b469e9c9409301429f46a1fbeda005df702e7ca0), src/test/data/pq_script_assets.json
  (168 entries: 132 witness version 1 P2TR spends and 36 witness version 2 P2MR
  spends at zero-based indices 86-121) executes OP_CODESEPARATOR (opcode 0xab)
  in only four entries: indices 19-20 (c2/codesep, SHRINCS) and 153-154
  (p521/tapscript, P-521), all four spending witness version 1 (0x51 0x20 ...)
  Taproot outputs. Zero of the 36 P2MR entries (0x52 0x20 ... prevouts: 17 leaf
  0xc0, 11 leaf 0xc2, 4 with 0xc4 control byte, 3 short-witness, 1
  empty-control; 27 with signature opcodes in their leaf script, 19 reaching
  script execution) contain opcode 0xab (or even raw byte 0xab) in their leaf
  script. Because src/test/pq_script_assets_tests.cpp replays only this JSON
  file, a verifier that hardcodes m_codeseparator_pos to 0xFFFFFFFF (or
  miscounts opcode positions) specifically on the witness version 2 P2MR path
  passes all 36 P2MR entries unchanged.
targets:
  - "COD-hashstone-pr6-shared-vectors"
assumptions:
  - >-
    Static source inspection and independent Python decoding of
    src/test/data/pq_script_assets.json (blob
    bbd10b27dfb115ee1d99ebb7a78e48ca36281e44),
    src/test/pq_script_assets_tests.cpp (blob
    be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c), and src/script/interpreter.cpp
    (blob 49112ff94aa1f95e4c4afdda35a0b3d1d7162330) at the pinned commits; no
    upstream or contributor code was compiled or executed.
  - >-
    Entry indices are zero-based into the top-level JSON array of
    src/test/data/pq_script_assets.json (168 entries, lines 1-7490). Leaf
    scripts were extracted after stripping any 0x50 annex (when witness stack
    has at least two elements) and disassembled opcode-by-opcode honoring push
    lengths.
evidence: >-
  Independent Python parse of all 168 entries in
  src/test/data/pq_script_assets.json (blob
  bbd10b27dfb115ee1d99ebb7a78e48ca36281e44): 132 entries spend 34-byte witness
  v1 outputs (0x51 0x20 ...) and 36 entries (indices 86-121, lines 2787-6536)
  spend 34-byte witness v2 P2MR outputs (0x52 0x20 ...). Exactly four entries
  contain opcode 0xab (OP_CODESEPARATOR) in their leaf script: entry 19
  (L393-412, comment L400, valid, 51B script [0xab, push48, 0xac]), entry 20
  (L413-433, comment L420, invalid, same script), entry 153 (L7174-7193,
  comment L7181, valid, 69B script [0xab, push66, 0xac]), and entry 154
  (L7194-7214, comment L7201, invalid, same script). All four spend witness v1
  (5120...) outputs under leaf version 0xc2. Across the 36 P2MR entries (15
  valid, 21 invalid; 17 leaf 0xc0, 11 leaf 0xc2, 4 with 0xc4 control byte, 3
  short-witness entries 117-119, 1 empty-control entry 120; 27 with signature
  opcodes in their leaf script, 19 reaching script execution), zero leaf
  scripts contain opcode 0xab or raw byte 0xab. In src/script/interpreter.cpp
  (blob 49112ff94aa1f95e4c4afdda35a0b3d1d7162330), VerifyWitnessProgram
  (L2222-2252) dispatches P2MR to ExecuteTapleaf, EvalScriptImpl initializes
  m_codeseparator_pos to 0xFFFFFFFFUL (L561) and updates it on OP_CODESEPARATOR
  (L1160-1169), and SignatureHashSchnorr serializes it for all IsTapscript
  sigversions (L1677-1684). src/test/pq_script_assets_tests.cpp (L75-121)
  replays only pq_script_assets.json.
evidence_receipts:
  - pin_index: 0
    method: "derivation"
    result: "supports"
    claim: "Independent JSON and opcode parse of all 168 entries in pq_script_assets.json finds 132 witness v1 and 36 witness v2 P2MR entries (indices 86-121); 0 of 36 P2MR leaf scripts contain opcode 0xab or raw byte 0xab."
    limitations: "Static Python parse of pinned JSON only; no upstream C++ binary compiled or executed."
  - pin_index: 1
    method: "source"
    result: "supports"
    claim: "Entries 19-20 (L393-433) and 153-154 (L7174-7214) are the only four entries containing OP_CODESEPARATOR (at opcode index 0), and all four spend witness v1 (0x51 0x20) Taproot prevouts."
    limitations: "Entries 153-154 are verified separately in pin_index 2 (L7174-7214)."
  - pin_index: 4
    method: "source"
    result: "supports"
    claim: "EvalScriptImpl initializes m_codeseparator_pos to 0xFFFFFFFFUL (L561) and updates it to opcode_pos on OP_CODESEPARATOR (L1160-1169)."
    limitations: "Static source inspection; L1160-1169 is pinned separately at pin_index 5."
  - pin_index: 6
    method: "source"
    result: "supports"
    claim: "SignatureHashSchnorr (L1677-1684) serializes m_codeseparator_pos for every IsTapscript sigversion."
    limitations: "Static source inspection of pinned interpreter.cpp; confirms no consensus defect in Core."
  - pin_index: 7
    method: "source"
    result: "supports"
    claim: "VerifyWitnessProgram (L2222-2252) dispatches witness version 2 P2MR spends into ExecuteTapleaf (L2251)."
    limitations: "Static source inspection of pinned interpreter.cpp; confirms shared tapleaf execution path."
finder_confidence: 0.98
prior_art: >-
  MCP duplicate_check returned duplicate: false. Prior findings cover distinct
  files or properties: FND-023310 covers the older shrincsnet/bitcoin-dev
  net-node P2MR vector files (p2mr_script_vectors.json and
  p2mr_hybrid_secp256k1_vectors.json at PIN-R1-net-node); FND-187588 covers
  bitcoin-hashstone/bips bip-0360/ref-impl/common/tests/data/p2mr_spending.json;
  FND-187506 covers test/functional/feature_p2mr.py; FND-186819 and FND-198265
  cover position-0 placement in the four existing Taproot OP_CODESEPARATOR
  entries; FND-287204, FND-342149, and FND-343047 cover annex pairing,
  non-default sighashes, and 32-byte x-only keys in leaf 0xc2. Prior graveyard
  null-results GRV-173272, GRV-206314, GRV-211776, GRV-211939, and GRV-215321
  previously noted the same absence in pq_script_assets.json without filing a
  finding record; this finding formalizes the actionable vector-gap on
  COD-hashstone-pr6-shared-vectors with exact leaf-version, execution-reach,
  and opcode counts across all 168 entries.
pins:
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/test/data/pq_script_assets.json"
    blob: "bbd10b27dfb115ee1d99ebb7a78e48ca36281e44"
    lines: "2787-6536"
    symbol: "All 36 witness v2 P2MR entries (indices 86-121, prevout 5220...), none containing OP_CODESEPARATOR"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/test/data/pq_script_assets.json#L2787-L6536"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/test/data/pq_script_assets.json"
    blob: "bbd10b27dfb115ee1d99ebb7a78e48ca36281e44"
    lines: "393-433"
    symbol: "Entries 19-20 (c2/codesep): witness v1 Taproot prevouts with OP_CODESEPARATOR at opcode index 0"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/test/data/pq_script_assets.json#L393-L433"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/test/data/pq_script_assets.json"
    blob: "bbd10b27dfb115ee1d99ebb7a78e48ca36281e44"
    lines: "7174-7214"
    symbol: "Entries 153-154 (p521/tapscript): witness v1 Taproot prevouts with OP_CODESEPARATOR at opcode index 0"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/test/data/pq_script_assets.json#L7174-L7214"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/test/pq_script_assets_tests.cpp"
    blob: "be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c"
    lines: "75-121"
    symbol: "pq_script_assets Boost unit test replaying only pq_script_assets.json"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/pq_script_assets_tests.cpp#L75-L121"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "558-563"
    symbol: "EvalScriptImpl initializing m_codeseparator_pos to 0xFFFFFFFFUL"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L558-L563"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "1160-1169"
    symbol: "OP_CODESEPARATOR setting execdata.m_codeseparator_pos = opcode_pos"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1160-L1169"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "1677-1684"
    symbol: "SignatureHashSchnorr serializing m_codeseparator_pos for all IsTapscript sigversions"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1677-L1684"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "2222-2252"
    symbol: "VerifyWitnessProgram witness version 2 P2MR dispatch into ExecuteTapleaf"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2222-L2252"
links:
  - type: "about"
    target: "COD-hashstone-pr6-shared-vectors"
  - type: "cites"
    target: "GRV-173272"
    note: "Earlier graveyard null-result recording the same absence in pq_script_assets.json; this finding formalizes the actionable vector-gap with full leaf-version census and mutation-blindness analysis."
  - type: "cites"
    target: "FND-187588"
    note: "Records the analogous OP_CODESEPARATOR omission in bitcoin-hashstone/bips p2mr_spending.json; this finding covers the shared Bitcoin Core corpus src/test/data/pq_script_assets.json."
  - type: "cites"
    target: "FND-187506"
    note: "Records hardcoded 0xffffffff codeseparator_pos in feature_p2mr.py; this finding covers the shared JSON vector file src/test/data/pq_script_assets.json and pq_script_assets_tests.cpp."
  - type: "cites"
    target: "FND-186819"
    note: "Records that the four existing Taproot OP_CODESEPARATOR entries place the opcode only at index 0; this finding covers the complete absence of OP_CODESEPARATOR across all 36 witness v2 P2MR entries."
  - type: "cites"
    target: "FND-187440"
    note: "Records another P2MR-vs-P2TR coverage asymmetry in src/test/data/pq_script_assets.json (6,000/6,001-byte push boundary); this finding covers OP_CODESEPARATOR position commitment."
---

## What the text says

In `src/script/interpreter.cpp`, `VerifyWitnessProgram` (lines 2222-2252) routes witness version 2 P2MR spends through `ExecuteTapleaf`. During script execution, `m_codeseparator_pos` starts at `0xFFFFFFFF` (line 561), updates to the decoded `opcode_pos` whenever `OP_CODESEPARATOR` runs (lines 1160-1169), and is serialized into the signature hash by `SignatureHashSchnorr` (lines 1677-1684) for every tapscript leaf.

## The issue

This concerns the shared Bitcoin script test vectors rather than SHRINCS itself. Across all 168 entries of `src/test/data/pq_script_assets.json`, only four entries contain `OP_CODESEPARATOR` (entries 19-20 and 153-154), and all four spend witness version 1 Taproot outputs. None of the 36 witness version 2 P2MR entries (entries 86-121, lines 2787-6536) contains `OP_CODESEPARATOR` in its leaf script.

## Does it matter

The Core interpreter itself commits `m_codeseparator_pos` identically for P2MR and Taproot. However, `pq_script_assets.json` is the shared cross-implementation conformance suite replayed by `src/test/pq_script_assets_tests.cpp`. An independent verifier that hardcodes `0xFFFFFFFF` or miscounts opcode positions specifically on its witness version 2 P2MR path passes all 36 P2MR entries without failure.

## What would fix it

Add a matched pair of witness version 2 P2MR entries to `src/test/data/pq_script_assets.json`: one valid spend executing `OP_CODESEPARATOR` before a signature check (ideally at a non-zero opcode position) and one invalid spend using the same script signed with default position `0xFFFFFFFF`.

## Words I introduce

None.

## Detailed write-up

### Pinned sources and blob verification

All files were fetched read-only at their pinned commits and verified against the external manifest Git blob SHA-1 digests (no upstream code was compiled or executed):

| File | Commit | Manifest Blob SHA-1 | Verified |
| --- | --- | --- | --- |
| `src/test/data/pq_script_assets.json` | `99618baa373ec6071356d464ae70a91950b965db` (`PIN-EXT-ext-hashstone-crypto`, identical blob at `b469e9c9409301429f46a1fbeda005df702e7ca0` `PIN-EXT-ext-hashstone-rest`) | `bbd10b27dfb115ee1d99ebb7a78e48ca36281e44` | Exact match |
| `src/test/pq_script_assets_tests.cpp` | `b469e9c9409301429f46a1fbeda005df702e7ca0` (`PIN-EXT-ext-hashstone-rest`) | `be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c` | Exact match |
| `src/script/interpreter.cpp` | `b469e9c9409301429f46a1fbeda005df702e7ca0` (`PIN-EXT-ext-hashstone-rest`) | `49112ff94aa1f95e4c4afdda35a0b3d1d7162330` | Exact match |

### Complete 168-entry census of `src/test/data/pq_script_assets.json`

Each entry's spent prevout (`prevouts[index]`) encodes `value(8B LE) || varint(len) || scriptPubKey`. Parsing all 168 entries (lines 1-7490) yields:

- **132 witness version 1 (P2TR) entries** (`scriptPubKey` = `0x51 0x20 <32-byte key>`, 34 bytes): indices 0-85 and 122-167.
- **36 witness version 2 (P2MR) entries** (`scriptPubKey` = `0x52 0x20 <32-byte Merkle root>`, 34 bytes): indices 86-121 (lines 2787-6536).

After stripping any optional annex (last witness item starting with `0x50` when witness stack length is at least 2), extracting the leaf script (`witness[-2]`) and control block (`witness[-1]`), and disassembling every leaf script opcode-by-opcode honoring push lengths (`0x01`..`0x4e`):

#### The only 4 entries with `OP_CODESEPARATOR` (`0xab`)

| Index | Lines (comment) | Comment | Prevout | Leaf ver | Leaf script opcodes | Expected |
| --- | --- | --- | --- | --- | --- | --- |
| 19 | L393-412 (L400) | `c2/codesep: signature with codeseparator position 0` | `5120...` (v1 P2TR) | `0xc2` | `0xab`, `push(48B)`, `0xac` | `success` |
| 20 | L413-433 (L420) | `c2/codesep: signature without the codeseparator position` | `5120...` (v1 P2TR) | `0xc2` | `0xab`, `push(48B)`, `0xac` | `failure` |
| 153 | L7174-7193 (L7181) | `p521/tapscript: after OP_CODESEPARATOR, signed at its position 0` | `5120...` (v1 P2TR) | `0xc2` | `0xab`, `push(66B)`, `0xac` | `success` |
| 154 | L7194-7214 (L7201) | `p521/tapscript: after OP_CODESEPARATOR, signed as if none executed` | `5120...` (v1 P2TR) | `0xc2` | `0xab`, `push(66B)`, `0xac` | `failure` |

All four spend witness v1 (`5120...`) outputs; although their `flags` string includes `P2MR` alongside `TAPROOT` and `TAPSCRIPT_C2`, `VerifyWitnessProgram` selects witness v1 Taproot based on the prevout `scriptPubKey`, not the `P2MR` flag.

#### Breakdown of all 36 witness v2 P2MR entries (indices 86-121)

| P2MR category | Count | Indices | Contains `OP_CODESEPARATOR` (`0xab`) |
| --- | ---: | --- | ---: |
| Leaf version `0xc0` | 17 | 86-88, 90-92, 94-95, 97-99, 111-112, 114-116, 121 | 0 |
| Leaf version `0xc2` | 11 | 100-110 | 0 |
| Leaf version `0xc4` control byte (3 future-leaf entries 89, 96, 113; 1 mismatched-path entry 93) | 4 | 89, 93, 96, 113 | 0 |
| Short witness (`<2` items post-annex) | 3 | 117-119 | 0 |
| Empty control block | 1 | 120 | 0 |
| **Total P2MR entries** | **36** | **86-121** | **0** |

Of the 36 P2MR entries, 15 are valid (`success`), 21 are invalid (`failure`), 4 carry an annex (entries 94-96, 119), and 27 contain signature opcodes (`OP_CHECKSIG`/`OP_CHECKSIGVERIFY`/`OP_CHECKSIGADD`) in their leaf script (19 reach script execution; 8 fail earlier witness/control/initial-stack checks at entries 90, 91, 92, 93, 111, 112, 116 or run with `P2MR` inactive at entry 121). Neither opcode `0xab` nor raw byte `0xab` appears in any of the 36 P2MR leaf scripts.

### Mutation-blindness analysis

In `src/script/interpreter.cpp`, `VerifyWitnessProgram` (L2222-2252) handles `witversion == 2` P2MR spends and calls `ExecuteTapleaf` (L2251). `EvalScriptImpl` initializes `execdata.m_codeseparator_pos = 0xFFFFFFFFUL` (L561), sets it to `opcode_pos` on `OP_CODESEPARATOR` (L1167), and `SignatureHashSchnorr` serializes it at L1683 for every `IsTapscript(sigversion)` check. Because none of the 36 P2MR entries ever executes `OP_CODESEPARATOR`, `m_codeseparator_pos` stays `0xFFFFFFFF` throughout every P2MR spend in `src/test/data/pq_script_assets.json`. Consequently, an implementation whose witness v2 P2MR path hardcodes `0xFFFFFFFF` or uses a wrong opcode-position base (e.g., byte offset or 1-based indexing) passes all 36 P2MR entries in `pq_script_assets_tests.cpp` (L75-121).

### Relationship to prior records

Prior findings establish related but distinct gaps: `FND-023310` covers the older `shrincsnet/bitcoin-dev` (`PIN-R1-net-node`) P2MR JSON files; `FND-187588` covers `bitcoin-hashstone/bips` `p2mr_spending.json`; `FND-187506` covers `test/functional/feature_p2mr.py`; `FND-186819` and `FND-198265` cover position-0 placement in the four Taproot `OP_CODESEPARATOR` entries; `FND-287204`, `FND-342149`, and `FND-343047` cover annex pairing, non-default sighash types, and 32-byte x-only keys in leaf `0xc2`; and `FND-187440` covers P2MR omission of 6,000/6,001-byte push boundaries in `pq_script_assets.json`. Prior graveyard null-results (`GRV-173272`, `GRV-206314`, `GRV-211776`, `GRV-211939`, `GRV-215321`) noted this P2MR omission without filing a finding record on `COD-hashstone-pr6-shared-vectors`; this record formalizes the verified `vector-gap` finding.
