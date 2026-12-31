---
id: "FND-272118"
type: "finding"
title: "ProcessPSBT drops authentic non_witness_utxo while keeping unverified witness_utxo on P2MR"
summary: "In bitcoin-hashstone/bitcoin, ProduceSignature omits WITNESS_V2_P2MR, so SignPSBTInput never overwrites an incoming mismatched witness_utxo from non_witness_utxo as it does for Taproot; RemoveUnnecessaryTransactions then drops non_witness_utxo unchecked."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - model: "gemini-4-neon-high"
      tool: "antigravity"
      role: "Adversarial Finding Skeptic"
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-979498"
lease: "LSE-314074"
finding_type: "impl-bug"
claim: "In bitcoin-hashstone/bitcoin at commit b469e9c9409301429f46a1fbeda005df702e7ca0, when ProcessPSBT (via utxoupdatepsbt or descriptorprocesspsbt) processes an unsigned native P2MR (OP_2 <32-byte>) PSBT input carrying an incoming mismatched witness_utxo (with any witness version >= 1 scriptPubKey, such as a wrong nValue) alongside an authentic non_witness_utxo (already attached in the PSBT or fetched from mempool/txindex), Solver classifies the spent output as TxoutType::WITNESS_V2_P2MR (src/script/solver.cpp:170-173), SignStep returns false (src/script/sign.cpp:663-665), and ProduceSignature omits TxoutType::WITNESS_V2_P2MR from its line 805 witness-flag branch, leaving sigdata.witness false. SignPSBTInput (src/psbt.cpp:741-746) therefore skips overwriting input.witness_utxo from non_witness_utxo (unlike Taproot inputs, which always heal witness_utxo). RemoveUnnecessaryTransactions (src/psbt.cpp:760-795) then deletes the authentic non_witness_utxo without checking consistency with witness_utxo whenever all inputs have non-null wit_ver >= 1 witness_utxo and no SIGHASH_ANYONECANPAY, leaving the unverified witness_utxo as the sole UTXO record."
targets:
  - "COD-hashstone-pr7-p2mr-witness"
  - "COD-hashstone-postmerge-core-callers"
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'). P2MR uses BIP 341/342/360 sighashes (SignatureHashSchnorr, src/script/interpreter.cpp:1602-1688), which commit to every spent input's amount and scriptPubKey; a downstream signer misled by the retained mismatched witness_utxo therefore produces a consensus-invalid signature rather than a valid unauthorized spend. However, ProcessPSBT silently removes authentic non_witness_utxo while preserving unverified incoming data, desynchronizes mixed Taproot-plus-P2MR PSBTs processed by descriptorprocesspsbt (which can waste a one-time stateful SHRINCS signature without causing counter reuse), and distorts downstream fee/amount reporting."
assumptions:
  - "Evaluated at PIN-EXT-ext-hashstone-rest (bitcoin-hashstone/bitcoin branch hashstone-rest, PR 7 commit b469e9c9409301429f46a1fbeda005df702e7ca0)."
  - "The incoming PSBT contains an unsigned native P2MR (OP_2 <32-byte>) input carrying a pre-existing mismatched witness_utxo whose scriptPubKey is a witness program with version >= 1 (e.g., the P2MR scriptPubKey with a wrong nValue); the node never fabricates the mismatch itself. An authentic non_witness_utxo is either already attached in the incoming PSBT (and gets deleted) or fetched from mempool/txindex at src/rpc/rawtransaction.cpp:174-185 (and gets attached and re-dropped without healing witness_utxo)."
  - "Every input in the PSBT has a non-null witness_utxo whose scriptPubKey is a witness program with version >= 1 and does not set SIGHASH_ANYONECANPAY, and input.sighash_type does not conflict with ProcessPSBT's sighash_type argument (e.g., both omitted, defaulting to SIGHASH_ALL for P2MR)."
  - "Static source inspection only; no upstream bitcoin-hashstone/bitcoin code was compiled or executed (protocol F2/F3)."
evidence: "Static control-flow trace across src/rpc/rawtransaction.cpp (L155-231, L1872-1878, L2131-2145), src/psbt.cpp (L267-283, L544-547, L622-641, L643-758, L760-795), src/script/solver.cpp (L170-173), src/script/sign.cpp (L654-666, L752-824), and src/script/interpreter.cpp (L1520-1572, L1602-1688) at commit b469e9c9409301429f46a1fbeda005df702e7ca0, with Taproot control comparison."
finder_confidence: 0.96
prior_art: "Checked /work/repo/findings/, /work/repo/graveyard/, open shrincs.review PRs, and MCP duplicate_check. Distinct from FND-186001, FND-193579, and FND-197551 on PIN-EXT-ext-hashstone-rest (which cover witness wiping on already-signed P2MR inputs in SignTransaction, combinerawtransaction, and bitcoin-tx rather than PSBT UTXO healing and non_witness_utxo pruning on unsigned inputs in ProcessPSBT). Extends GRV-127523 and GRV-127240 on PIN-EXT-ext-hashstone-rest, which examined RemoveUnnecessaryTransactions in isolation and missed that ProcessPSBT skips healing witness_utxo before pruning non_witness_utxo. Cross-repo prior art: FND-037255 reported the analogous ProcessPSBT defect in the separate repository shrincsnet/bitcoin-dev (PIN-R4-net-node), where reviewers confirmed the trace and calibrated severity to low; no prior finding covers bitcoin-hashstone/bitcoin (PIN-EXT-ext-hashstone-rest)."
pins:
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/solver.cpp"
    blob: "cf883f7a0f91f0a81babf2a171e44040fabef0c5"
    lines: "170-173"
    symbol: "Solver (TxoutType::WITNESS_V2_P2MR)"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/solver.cpp#L170-L173"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/sign.cpp"
    blob: "2eadb594a55c05ed5bae20d6632366d81e0d7e55"
    lines: "654-666"
    symbol: "SignStep (WITNESS_V2_P2MR case)"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/sign.cpp#L654-L666"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/sign.cpp"
    blob: "2eadb594a55c05ed5bae20d6632366d81e0d7e55"
    lines: "805-816"
    symbol: "ProduceSignature (witness flag omitted for WITNESS_V2_P2MR)"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/sign.cpp#L805-L816"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/psbt.cpp"
    blob: "222fe2cee5f843b91126c16349eff29067a97275"
    lines: "267-283"
    symbol: "PSBTInput::GetUTXO"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/psbt.cpp#L267-L283"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/psbt.cpp"
    blob: "222fe2cee5f843b91126c16349eff29067a97275"
    lines: "724-758"
    symbol: "SignPSBTInput (witness_utxo update gated on sigdata.witness)"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/psbt.cpp#L724-L758"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/psbt.cpp"
    blob: "222fe2cee5f843b91126c16349eff29067a97275"
    lines: "760-795"
    symbol: "RemoveUnnecessaryTransactions"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/psbt.cpp#L760-L795"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/rpc/rawtransaction.cpp"
    blob: "99bd3d53dcaa91a3995955e45705e059dbcf73a6"
    lines: "155-231"
    symbol: "ProcessPSBT"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/rpc/rawtransaction.cpp#L155-L231"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "1602-1688"
    symbol: "SignatureHashSchnorr"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1602-L1688"
links:
  - type: "about"
    target: "COD-hashstone-pr7-p2mr-witness"
  - type: "about"
    target: "COD-hashstone-postmerge-core-callers"
  - type: "cites"
    target: "FND-186001"
  - type: "cites"
    target: "FND-037255"
  - type: "cites"
    target: "GRV-127523"
  - type: "cites"
    target: "GRV-127240"
evidence_receipts:
  - claim: "Solver classifies native 32-byte witness v2 outputs as TxoutType::WITNESS_V2_P2MR"
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of src/script/solver.cpp lines 170-173; upstream binary not compiled or run."
  - claim: "ProduceSignature sets sigdata.witness = true for non-P2SH WITNESS_V1_TAPROOT even when unsolved, but omits WITNESS_V2_P2MR"
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static inspection of src/script/sign.cpp lines 654-666 and 805-816; upstream binary not compiled or run."
  - claim: "SignPSBTInput authenticates utxo from non_witness_utxo and overwrites input.witness_utxo only when sigdata.witness is true"
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Static inspection of src/psbt.cpp lines 664-674 and 724-758; upstream binary not compiled or run."
  - claim: "RemoveUnnecessaryTransactions clears non_witness_utxo for all wit_ver >= 1 witness_utxo inputs without checking consistency against non_witness_utxo"
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Static inspection of src/psbt.cpp lines 760-795 and src/rpc/rawtransaction.cpp lines 155-231; upstream binary not compiled or run."
follow_ups: []
---

## What the text says

In `src/rpc/rawtransaction.cpp` (lines 155-231), `ProcessPSBT` loads each unsigned input's `non_witness_utxo` from the mempool or `txindex`, runs `SignPSBTInput` (`src/psbt.cpp`, lines 643-758), and calls `RemoveUnnecessaryTransactions` (lines 760-795). For unsigned Taproot inputs (`src/script/sign.cpp`, lines 805-810), `ProduceSignature` sets `sigdata.witness = true`, so `SignPSBTInput` (lines 741-746) overwrites `input.witness_utxo` from `non_witness_utxo` before pruning.

## The issue

This finding concerns P2MR PSBT handling in `bitcoin-hashstone/bitcoin` rather than the SHRINCS signature algorithm itself. The P2MR implementation classifies 32-byte witness v2 outputs as `TxoutType::WITNESS_V2_P2MR` (`src/script/solver.cpp`, lines 170-173) and returns `false` from `SignStep` (`src/script/sign.cpp`, lines 663-665), but omits `WITNESS_V2_P2MR` from `ProduceSignature` (lines 805-813). Thus `sigdata.witness` stays `false`, `SignPSBTInput` skips overwriting an incoming mismatched `witness_utxo`, and `RemoveUnnecessaryTransactions` deletes the authentic `non_witness_utxo` unchecked whenever all inputs have witness version 1 or higher without `SIGHASH_ANYONECANPAY`.

## Does it matter

P2MR sighashes commit to all spent amounts and scriptPubKeys (`src/script/interpreter.cpp`, lines 1602-1688), so a signer misled by a wrong `witness_utxo` produces an invalid signature rather than a valid unauthorized spend. Still, `ProcessPSBT` silently drops authentic UTXO data while keeping unverified data, desynchronizes mixed Taproot and P2MR PSBTs (potentially wasting a one-time stateful signature without counter reuse), and distorts downstream fee calculations.

## What would fix it

Include `TxoutType::WITNESS_V2_P2MR` alongside `WITNESS_V1_TAPROOT` in `ProduceSignature` (`src/script/sign.cpp`, line 805), and verify in `RemoveUnnecessaryTransactions` that `witness_utxo` matches `non_witness_utxo->vout[prev_out]` before clearing `non_witness_utxo`.

## Words I introduce

None.

## Detailed write-up

### 1. Direct answer to the assigned question (`ASK-021993`)

Before auditing `COD-hashstone-pr7-p2mr-witness` for defects, we verified `ASK-021993` against `src/script/interpreter.cpp` (blob `49112ff94aa1f95e4c4afdda35a0b3d1d7162330`, lines 2166-2251) and `bip-0360.mediawiki` (blob `7f8ab5f1fad8ee4957d25e1133816dd5d113cb7b`, lines 219-239):

- **Empty witness (`stack.size() == 0`):** `VerifyWitnessProgram` returns `SCRIPT_ERR_WITNESS_PROGRAM_WITNESS_EMPTY` for P2MR at line 2225, matching P2TR (line 2192) and P2WSH (line 2169).
- **One-element witness (`stack.size() == 1`) and two-element annex-only witness (`stack.size() == 2` where the first byte of the last element is `ANNEX_TAG` `0x50`):** Because P2MR has no key path, `VerifyWitnessProgram` rejects both with `SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH` (lines 2226 and 2229), whereas P2TR enters key-path Schnorr verification when `stack.size() == 1` (lines 2202-2207). BIP 360 specifies only failure (not internal `ScriptError` codes) when the witness stack has fewer than two elements or has exactly two elements with the first byte of the last element equal to `0x50` (`bip-0360.mediawiki` lines 224-225), and `test/functional/feature_p2mr.py` (lines 246-254, test tuples at lines 246-249) explicitly tests these exact error strings. There is no defect in `VerifyWitnessProgram` lines 2225-2229.

### 2. Defect trace: `ProcessPSBT` strips authentic `non_witness_utxo` while keeping unverified `witness_utxo` on unsigned P2MR inputs

Auditing `COD-hashstone-pr7-p2mr-witness` (`TxoutType::WITNESS_V2_P2MR` in `src/script/solver.cpp:170-173` and `SignatureHashSchnorr` in `src/script/interpreter.cpp:1602-1688`) alongside its PSBT callers in `PIN-EXT-ext-hashstone-rest` reveals a concrete `impl-bug` in `ProcessPSBT` (`utxoupdatepsbt` at `src/rpc/rawtransaction.cpp:1872-1878` and `descriptorprocesspsbt` at `src/rpc/rawtransaction.cpp:2131-2136`). This behavior is inherited from upstream Bitcoin Core (where `OP_2 <32-byte>` was previously an unsolved `WITNESS_UNKNOWN` program): PR 7 added `TxoutType::WITNESS_V2_P2MR` to `Solver` and `SignStep` without adding a Taproot-style `sigdata.witness = true` branch in `ProduceSignature` (`src/script/sign.cpp:805`).

1. **Incoming PSBT setup and `non_witness_utxo` handling (`src/rpc/rawtransaction.cpp:174-199`):**
   Suppose an incoming PSBT spends an unsigned native P2MR (`OP_2 <32-byte>`) output and already carries an unverified/mismatched `witness_utxo` whose `scriptPubKey` is any witness program with version `>= 1` (for example, the real P2MR `scriptPubKey` paired with a wrong `nValue`, or another `OP_2`/`OP_1` witness program). The node itself never fabricates a mismatched `witness_utxo`. If an authentic `non_witness_utxo` already arrived in the incoming PSBT, line 176 keeps it; otherwise lines 179-181 fetch it from the mempool or `-txindex=1`. Because `input.non_witness_utxo` is now non-null, the UTXO-set fallback at lines 188-199 skips overwriting `input.witness_utxo` (`if (!input.non_witness_utxo)` at line 192).

2. **`PrecomputePSBTData` hashes the authentic `non_witness_utxo` (`src/rpc/rawtransaction.cpp:201-205`, `src/psbt.cpp:267-283, 622-641`):**
   `PrecomputePSBTData` calls `input.GetUTXO(...)` on every input. At `src/psbt.cpp:269-276`, `PSBTInput::GetUTXO` prefers `non_witness_utxo`, checks `prev_out < vout.size()` and `non_witness_utxo->GetHash() == prev_txid`, and returns `non_witness_utxo->vout[prev_out]`. Thus `txdata` (passed to `SignPSBTInput` at `rawtransaction.cpp:217`) commits to the authentic `non_witness_utxo` amounts and scripts. In a mixed Taproot + P2MR PSBT processed by `descriptorprocesspsbt`, any descriptor-signable Taproot input is signed over these authentic values.

3. **`SignPSBTInput` authenticates `utxo` from `non_witness_utxo` and calls `ProduceSignature` (`src/psbt.cpp:544-547, 643-731`):**
   For the unsigned P2MR input, `PSBTInputSigned` (`src/psbt.cpp:544-547`, called at `rawtransaction.cpp:208`) is `false`, so `ProcessPSBT` calls `SignPSBTInput(provider, psbtx, i, &txdata, ...)`. `PSBTInputSignedAndVerified` (line 652) returns `false` on the empty witness; lines 664-674 verify `input.non_witness_utxo->GetHash() == prevout.hash` and set `utxo = input.non_witness_utxo->vout[prevout.n]` (leaving `require_witness_sig = false`). With default `sighash_type` (`std::nullopt` on both `input` and `options`, or matching `SIGHASH_ALL`), `sighash` resolves to `SIGHASH_ALL` (line 690) without hitting `SIGHASH_MISMATCH`. At line 724, `SignPSBTInput` resets `sigdata.witness = false` and calls `ProduceSignature(provider, creator, utxo.scriptPubKey, sigdata)` (line 730).

4. **`ProduceSignature` omits `TxoutType::WITNESS_V2_P2MR`, leaving `sigdata.witness == false` (`src/script/solver.cpp:170-173`, `src/script/sign.cpp:654-666, 752-824`):**
   `SignStep` calls `Solver(utxo.scriptPubKey, vSolutions)` (`src/script/solver.cpp:170-173`), which returns `TxoutType::WITNESS_V2_P2MR`. `SignStep` returns `false` at `src/script/sign.cpp:663-665` (`case TxoutType::WITNESS_V2_P2MR: return false;`). In `ProduceSignature` (`src/script/sign.cpp:805-813`):
   - Line 805 (`else if (whichType == TxoutType::WITNESS_V1_TAPROOT && !P2SH)`) sets `sigdata.witness = true` even when `solved == false`, but matches only Taproot and omits `WITNESS_V2_P2MR`.
   - Line 811 (`else if (solved && whichType == TxoutType::WITNESS_UNKNOWN)`) is also false (`solved` is `false` and `whichType` is `WITNESS_V2_P2MR`).
   Hence `sigdata.witness` remains `false`.

5. **`SignPSBTInput` skips healing `input.witness_utxo` (`src/psbt.cpp:741-758`, `src/rpc/rawtransaction.cpp:217-220`):**
   Back in `SignPSBTInput`:
   ```cpp
   if (sigdata.witness) {
       input.witness_utxo = utxo;
   }
   ```
   Because `sigdata.witness` is `false`, line 742 is skipped and the pre-existing mismatched `input.witness_utxo` is left intact. `SignPSBTInput` returns `PSBTError::INCOMPLETE` at line 756, which `ProcessPSBT` ignores at `src/rpc/rawtransaction.cpp:218-220` (it throws only on `PSBTError::SIGHASH_MISMATCH`).
   *(Side note: when `input.witness_utxo` starts null instead of mismatched, the same skipped line 742 leaves `input.witness_utxo` null, causing `RemoveUnnecessaryTransactions` at line 768 to abort pruning `non_witness_utxo` across every input in the PSBT, including co-spent Taproot inputs.)*

6. **`RemoveUnnecessaryTransactions` deletes authentic `non_witness_utxo` unchecked (`src/rpc/rawtransaction.cpp:228`, `src/psbt.cpp:760-795`):**
   `RemoveUnnecessaryTransactions` checks each input:
   - `!input.witness_utxo.IsNull()` and `input.witness_utxo.scriptPubKey.IsWitnessProgram(wit_ver, wit_prog)` (line 768) — true for any `wit_ver >= 1` witness program (including `wit_ver == 2` P2MR).
   - `if (wit_ver == 0)` (line 773) — false for `wit_ver >= 1`.
   - `input.sighash_type` does not set `SIGHASH_ANYONECANPAY` (line 781) — true.
   - `if (input.non_witness_utxo) to_drop.push_back(i);` (lines 786-788) — records every input with `non_witness_utxo`, with **no check** that `input.witness_utxo == input.non_witness_utxo->vout[input.prev_out]`.
   At lines 792-794, `psbtx.inputs.at(i).non_witness_utxo = nullptr;` deletes the authentic `non_witness_utxo` (or re-drops the one just fetched from mempool/`txindex`), leaving the unverified/mismatched `witness_utxo` as the sole UTXO record in the output PSBT. In `descriptorprocesspsbt` (`src/rpc/rawtransaction.cpp:2139-2144`), the post-processing `PrecomputePSBTData` / `PSBTInputSignedAndVerified` loop runs on the stripped PSBT and merely sets `complete = false` (already expected because the P2MR input is unsigned), silently masking the Taproot signature verification failure against the retained mismatched `witness_utxo`.

### 3. Matched Taproot control

Under identical preconditions on an unsigned native Taproot (`OP_1 <32-byte>`) input carrying a mismatched `witness_utxo` and an authentic `non_witness_utxo`:
- `ProduceSignature` matches `whichType == TxoutType::WITNESS_V1_TAPROOT && !P2SH` (`src/script/sign.cpp:805`) and sets `sigdata.witness = true` (line 806) even though `solved` is `false`.
- `SignPSBTInput` executes `input.witness_utxo = utxo;` (`src/psbt.cpp:741-742`), replacing the mismatched `witness_utxo` with the output authenticated from `non_witness_utxo`.
- `RemoveUnnecessaryTransactions` then drops `non_witness_utxo`, leaving an authentic `witness_utxo`.

### 4. Prior work and severity calibration

- **Distinct from prior `bitcoin-hashstone/bitcoin` records:** `FND-186001`, `FND-193579`, and `FND-197551` all cover witness wiping on *already-signed* P2MR inputs through `DataFromTransaction` -> `ProduceSignature` (`sign.cpp:815`) -> `UpdateInput` in `SignTransaction`, `combinerawtransaction`, and `bitcoin-tx`. Here the input is *unsigned*, `DataFromTransaction` is not called, and the defect is the interaction between `ProduceSignature` (`sigdata.witness == false`), `SignPSBTInput` skipping `witness_utxo` overwrite (`psbt.cpp:741-742`), and `RemoveUnnecessaryTransactions` unconditionally pruning `non_witness_utxo` (`psbt.cpp:760-795`). `GRV-127523` and `GRV-127240` inspected `RemoveUnnecessaryTransactions` on `PIN-EXT-ext-hashstone-rest` in isolation assuming `witness_utxo` was authentic and therefore missed this `ProcessPSBT` path.
- **Cross-repo prior art:** `FND-037255` reported the analogous defect in `shrincsnet/bitcoin-dev` (`PIN-R4-net-node`), a separate repository; reviewers verified the trace and calibrated severity to `low` because `SignatureHashSchnorr` commits to all spent amounts and scriptPubKeys. This record documents the unfixed instance in `bitcoin-hashstone/bitcoin` (`PIN-EXT-ext-hashstone-rest`) at `low` severity.
