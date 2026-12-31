---
id: "FND-247306"
type: "finding"
title: "walletprocesspsbt omits witness_utxo on wallet-paid P2MR inputs and retains co-spent Taproot parents"
summary: "In shrincsnet/bitcoin-dev, walletprocesspsbt attaches non_witness_utxo from mapWallet via CWallet::FillPSBT, but ProduceSignature omits WITNESS_V2_P2MR so witness_utxo stays null and RemoveUnnecessaryTransactions retains non_witness_utxo on P2MR and co-spent Taproot inputs."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-969811"
lease: "LSE-286250"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml (a deviation with no plausible path to a broken property; edge-case non-interoperability with no security effect): no key secrecy, signature validity, or consensus property is broken, and the retained non_witness_utxo is authenticated. Above informational because CWallet::FillPSBT (src/wallet/wallet.cpp:2246-2248) explicitly documents switching known parent transactions to witness_utxo, yet walletprocesspsbt omits witness_utxo on every initially unfilled wallet-paid P2MR input and disables RemoveUnnecessaryTransactions across all co-spent Taproot inputs even on confirmed -txindex=0 spends where utxoupdatepsbt populates compact witness_utxo cleanly."
claim: "In shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a (and unchanged across the five C++ files at 26-12-08-p2mr-shrincs-p521 HEAD 52785a92f5cbfa7af4be66354b151d7717b0b38f and hashcover HEAD 7c25529b55aecdd5f2d56951ec8996ec750508cd), when a wallet pays a P2MR (OP_2 <32B>) output and a bech32m Taproot output and walletprocesspsbt runs (with sign=false or sign=true) on a PSBT spending both with no initial UTXO fields, CWallet::FillPSBT (src/wallet/wallet.cpp:2241-2250) attaches non_witness_utxo from mapWallet with no UTXO-set fallback, SignStep (src/script/sign.cpp:658-660) returns false for TxoutType::WITNESS_V2_P2MR, ProduceSignature (src/script/sign.cpp:800-808) omits WITNESS_V2_P2MR so sigdata.witness remains false (unlike unsigned Taproot at lines 800-805), SignPSBTInput (src/psbt.cpp:741-746) leaves input.witness_utxo null on the P2MR input, and RemoveUnnecessaryTransactions (src/psbt.cpp:768-771) clears to_drop PSBT-wide — leaving the P2MR input with non_witness_utxo and no witness_utxo and forcing the co-spent Taproot input to retain its full non_witness_utxo parent transaction, contrary to CWallet::FillPSBT's documented witness_utxo switch contract and to the Taproot-only control where walletprocesspsbt populates witness_utxo and strips non_witness_utxo."
targets:
  - "COD-net-node-p2mr-signstep-unimplemented"
  - "IMP-net-node"
assumptions:
  - "Applies to shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node; confirmed byte-identical in the five C++ files at 26-12-08-p2mr-shrincs-p521 HEAD 52785a92f5cbfa7af4be66354b151d7717b0b38f and hashcover HEAD 7c25529b55aecdd5f2d56951ec8996ec750508cd)."
  - "A PSBT spends an unfinalized native P2MR (OP_2 <32B>) output whose funding transaction is in the wallet's mapWallet (for example, paid by the wallet) alongside a wallet Taproot output, with no initial witness_utxo or non_witness_utxo fields."
  - "Verified both statically and dynamically by building bitcoind and bitcoin-cli from pinned source and running an isolated local regtest functional test with P2MR active (-testactivationheight=p2mr@1) and -txindex=0."
evidence: "Static inspection of src/script/sign.cpp (L644-660, L747-815, L1008-1025), src/script/solver.cpp (L157-182), src/rpc/rawtransaction.cpp (L173-238), doc/p2mr-pqc.md (L300-309), and unpinned tree files at the same commit d8b78453361927175ce9c3c4465bd9294659f26a: src/wallet/wallet.cpp (blob 40fc833c723822f8c7a14c29a64e7f84929a5f23, L2228-2281), src/wallet/scriptpubkeyman.cpp (blob 436a518183bf12b6c02d820506c3dff622119fcd, L1379-1472), src/wallet/rpc/spend.cpp (blob c179e14f704f17a43e65431c5ecabfd715a894ea, L1590-1672), and src/psbt.cpp (blob 51fb19591a56e0803cf27f77d55bb8d7c4daac2f, L643-795); plus dynamic local-regtest reproduction on a clean build of d8b78453361927175ce9c3c4465bd9294659f26a (-txindex=0, ephemeral regtest chain where tr_addr, block 102 hash, and funding txids are run-specific while p2mr_addr, b64_len 936/496/900/368, and decodepsbt key sets are deterministic) asserting decodepsbt input keys for the two-input PSBT (sign=false and sign=true), Taproot-only control, shared-parent sendmany variant, and utxoupdatepsbt contrast."
evidence_receipts:
  - pin_index: 0
    method: "source"
    claim: "SignStep (src/script/sign.cpp:658-660) returns false for TxoutType::WITNESS_V2_P2MR."
    result: "supports"
    limitations: "Verified at shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a."
  - pin_index: 1
    method: "source"
    claim: "ProduceSignature (src/script/sign.cpp:800-808) sets sigdata.witness=true for unsigned Taproot but omits WITNESS_V2_P2MR."
    result: "supports"
    limitations: "Verified statically and dynamically on local regtest build of d8b78453361927175ce9c3c4465bd9294659f26a."
  - pin_index: 2
    method: "runner"
    claim: "On confirmed -txindex=0 regtest spends, walletprocesspsbt omits P2MR witness_utxo and retains co-spent Taproot non_witness_utxo, while Taproot-only control and utxoupdatepsbt both emit compact witness_utxo without non_witness_utxo."
    result: "supports"
    limitations: "Executed against locally built bitcoind and bitcoin-cli on isolated local regtest with -testactivationheight=p2mr@1 and -txindex=0."
finder_confidence: 0.99
prior_art: "Ran live MCP search across walletprocesspsbt, FillPSBT, witness_utxo, non_witness_utxo, SignStep, P2MR, COD-net-node-p2mr-signstep-unimplemented, and IMP-net-node, plus MCP duplicate_check (duplicate: false, max similarity 0.333). On COD-net-node-p2mr-signstep-unimplemented, GRV-106787 and GRV-108809 confirm that SignStep clears ret and returns false for P2MR without tracing walletprocesspsbt / CWallet::FillPSBT UTXO retention or co-spent Taproot parents. FND-147390 covers ProcessPSBT (utxoupdatepsbt, descriptorprocesspsbt) when the parent is in txindex or mempool (static only) and does not cover walletprocesspsbt / CWallet::FillPSBT from mapWallet, which fails even on confirmed -txindex=0 spends where utxoupdatepsbt succeeds. FND-037255 covers ProcessPSBT stripping authentic non_witness_utxo when a mismatched witness_utxo is already present; FND-148441 covers already-finalized ANYONECANPAY inputs in ProcessPSBT; FND-029222 (answering LEAD-auto-REV-001998-2) covers stripping when witness_utxo is already present; FND-006886 covers raw-tx SignTransaction witness wiping; FND-196009 and GRV-123283 target a different repository (bitcoin-hashstone/bitcoin), with FND-196009 covering non-wallet-owned P2MR inputs where both fields stay null."
pins:
  - pin: "PIN-R4-net-node"
    path: "src/script/sign.cpp"
    blob: "defaf4c9c3bc2d2e78ba837cfd02c62e4cea8685"
    lines: "644-660"
    symbol: "SignStep"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/sign.cpp#L644-L660"
  - pin: "PIN-R4-net-node"
    path: "src/script/sign.cpp"
    blob: "defaf4c9c3bc2d2e78ba837cfd02c62e4cea8685"
    lines: "747-815"
    symbol: "ProduceSignature"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/sign.cpp#L747-L815"
  - pin: "PIN-R4-net-node"
    path: "src/rpc/rawtransaction.cpp"
    blob: "ef643ba153c1d7722846b81e52fcc898bb943d78"
    lines: "173-238"
    symbol: "ProcessPSBT"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/rpc/rawtransaction.cpp#L173-L238"
  - pin: "PIN-R4-net-node"
    path: "src/script/solver.cpp"
    blob: "2fa9f5d7dc0cdf23cebe77a416159173ddc718ef"
    lines: "157-182"
    symbol: "Solver"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/solver.cpp#L157-L182"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "300-309"
    symbol: "Limits"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L300-L309"
links:
  - type: "about"
    target: "COD-net-node-p2mr-signstep-unimplemented"
  - type: "about"
    target: "IMP-net-node"
  - type: "cites"
    target: "GRV-106787"
    note: "Prior record on COD-net-node-p2mr-signstep-unimplemented confirming SignStep returns false for WITNESS_V2_P2MR; this finding extends it to the downstream walletprocesspsbt / CWallet::FillPSBT witness_utxo omission and co-spent Taproot non_witness_utxo retention."
  - type: "cites"
    target: "GRV-108809"
    note: "Prior record on COD-net-node-p2mr-signstep-unimplemented tracing SignatureData effects of SignStep returning false; does not cover walletprocesspsbt UTXO switching or RemoveUnnecessaryTransactions."
  - type: "cites"
    target: "FND-147390"
    note: "Covers ProcessPSBT (utxoupdatepsbt, descriptorprocesspsbt) from txindex or mempool; this finding establishes and dynamically reproduces the distinct walletprocesspsbt / CWallet::FillPSBT mapWallet path that triggers even on confirmed -txindex=0 spends where utxoupdatepsbt succeeds."
  - type: "cites"
    target: "FND-037255"
    note: "Covers ProcessPSBT stripping authentic non_witness_utxo when a mismatched witness_utxo is already present; here no UTXO fields are initially set and non_witness_utxo is retained instead."
  - type: "cites"
    target: "FND-148441"
    note: "Covers already-finalized ANYONECANPAY P2MR inputs in ProcessPSBT; distinct from unfinalized wallet-paid P2MR inputs in walletprocesspsbt."
  - type: "cites"
    target: "FND-029222"
    note: "Mirror case when witness_utxo is already present on P2MR inputs so RemoveUnnecessaryTransactions strips non_witness_utxo."
  - type: "cites"
    target: "FND-007217"
    note: "Covers finalizepsbt omitting SCRIPT_VERIFY_P2MR; relevant when coordinating the ProduceSignature fix so witness-only P2MR PSBTs remain finalizable."
  - type: "cites"
    target: "FND-006886"
    note: "Covers the same ProduceSignature line 800 omission in the raw-transaction SignTransaction witness-wipe path."
  - type: "cites"
    target: "FND-196009"
    note: "Covers non-wallet-owned P2MR inputs on bitcoin-hashstone/bitcoin where both UTXO fields stay null; here the wallet paid the P2MR output so mapWallet populates non_witness_utxo."
  - type: "cites"
    target: "GRV-123283"
    note: "Confirms CWallet::FillPSBT attaches non_witness_utxo from mapWallet on bitcoin-hashstone/bitcoin; does not cover co-spent Taproot parent retention or dynamic regtest verification on bitcoin-dev."
  - type: "cites"
    target: "GRV-024540"
    note: "Shows adding SCRIPT_VERIFY_P2MR to PSBTInputSignedAndVerified makes witness_utxo stripping safe for valid P2MR spends."
follow_ups: []
---

## What the text says

In `shrincsnet/bitcoin-dev`, `CWallet::FillPSBT` (`src/wallet/wallet.cpp`, lines 2235–2272), behind `walletprocesspsbt`, attaches `non_witness_utxo` from `mapWallet` for every unsigned input lacking `non_witness_utxo` whose parent transaction the wallet knows, noting that signing code will switch to `witness_utxo` when appropriate. `ProduceSignature` (`src/script/sign.cpp`, lines 800–805) sets `sigdata.witness` true for unsigned Taproot inputs so `SignPSBTInput` adds `witness_utxo` and `RemoveUnnecessaryTransactions` drops `non_witness_utxo`.

## The issue

This finding is about the SHRINCSNET `bitcoin-dev` node wallet, not the SHRINCS scheme itself. When a wallet pays a P2MR output and a Taproot output and `walletprocesspsbt` processes a PSBT spending both without UTXO fields, `SignStep` (`src/script/sign.cpp`, lines 658–660) returns false for `WITNESS_V2_P2MR` and `ProduceSignature` omits it from lines 800–808. `witness_utxo` stays absent on P2MR, and `RemoveUnnecessaryTransactions` keeps full `non_witness_utxo` parents on both P2MR and co-spent Taproot inputs, whereas Taproot alone gets `witness_utxo` and drops `non_witness_utxo`.

## Does it matter

Yes, at low severity for PSBT size and interoperability. Unlike `utxoupdatepsbt`, which sets compact `witness_utxo` on confirmed spends without a transaction index, `walletprocesspsbt` attaches `mapWallet` parents for unsigned wallet-known inputs with no UTXO-set fallback, bloating mixed PSBTs and forcing P2MR signers to parse `non_witness_utxo`.

## What would fix it

In `ProduceSignature` (`src/script/sign.cpp`, lines 800–805), set `sigdata.witness` true for non-P2SH `WITNESS_V2_P2MR` beside `WITNESS_V1_TAPROOT`, coordinated with adding `SCRIPT_VERIFY_P2MR` in `PSBTInputSignedAndVerified` (`src/psbt.cpp`, lines 579–583) so witness-only P2MR PSBTs remain finalizable.

## Words I introduce

None.

---

## Detailed Technical Analysis

Attribution (`PIN-R4-net-node`, Template C):

> `shrincsnet/bitcoin-dev` at commit `d8b78453361927175ce9c3c4465bd9294659f26a`, https://github.com/shrincsnet/bitcoin-dev/tree/d8b78453361927175ce9c3c4465bd9294659f26a, licensed under the MIT License. First party (ADR 0023): excerpts copied with this attribution; files it copied from SHRINCS upstream keep their own notice.

All five C++ files (`src/script/sign.cpp`, `src/psbt.cpp`, `src/wallet/wallet.cpp`, `src/wallet/scriptpubkeyman.cpp`, `src/wallet/rpc/spend.cpp`) were also diffed against both `26-12-08-p2mr-shrincs-p521` `HEAD` (`52785a92f5cbfa7af4be66354b151d7717b0b38f`) and `hashcover` `HEAD` (`7c25529b55aecdd5f2d56951ec8996ec750508cd`) and confirmed byte-identical. Note that `src/wallet/wallet.cpp` (blob `40fc833c723822f8c7a14c29a64e7f84929a5f23`), `src/wallet/scriptpubkeyman.cpp` (blob `436a518183bf12b6c02d820506c3dff622119fcd`), `src/wallet/rpc/spend.cpp` (blob `c179e14f704f17a43e65431c5ecabfd715a894ea`), and `src/psbt.cpp` (blob `51fb19591a56e0803cf27f77d55bb8d7c4daac2f`) are present in the pinned commit tree at `d8b78453361927175ce9c3c4465bd9294659f26a` but are not enumerated in `baseline/R4/PIN-R4-net-node.md`'s `paths:` table; they are cited below with verified blob hashes and commit-pinned permalinks and omitted from YAML `pins:`.

### 1. Code Path Trace in `walletprocesspsbt` (`d8b78453361927175ce9c3c4465bd9294659f26a`)

1. **RPC entry point (`src/wallet/rpc/spend.cpp`, blob `c179e14f704f17a43e65431c5ecabfd715a894ea`, [L1590-L1672](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/wallet/rpc/spend.cpp#L1590-L1672)):**
   `walletprocesspsbt` decodes the base64 PSBT and invokes `wallet.FillPSBT(psbtx, {.sign = sign, .sighash_type = nHashType, .finalize = finalize, .bip32_derivs = bip32derivs}, complete)` at line 1650.
2. **Unconditional `mapWallet` attachment (`src/wallet/wallet.cpp`, blob `40fc833c723822f8c7a14c29a64e7f84929a5f23`, [L2228-L2281](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/wallet/wallet.cpp#L2228-L2281)):**
   In lines 2235–2251, for every unsigned input lacking `non_witness_utxo`, `CWallet::FillPSBT` looks up `input.prev_txid` in `mapWallet`. Because the wallet paid the P2MR output (as well as its own Taproot output), both funding transactions are in `mapWallet` regardless of confirmation count or `-txindex=0`. Lines 2246–2248 attach `input.non_witness_utxo = wtx.GetTx();` with the comment: *"We only need the non_witness_utxo, which is a superset of the witness_utxo. The signing code will switch to the smaller witness_utxo if this is ok."* Unlike `ProcessPSBT` (`src/rpc/rawtransaction.cpp`, [L173-L206](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/rpc/rawtransaction.cpp#L173-L206)), `CWallet::FillPSBT` has no `FindCoins` UTXO-set fallback.
3. **Delegation to `ScriptPubKeyMan` and `SignPSBTInput` (`src/wallet/scriptpubkeyman.cpp`, blob `436a518183bf12b6c02d820506c3dff622119fcd`, [L1379-L1472](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/wallet/scriptpubkeyman.cpp#L1379-L1472); `src/psbt.cpp`, blob `51fb19591a56e0803cf27f77d55bb8d7c4daac2f`, [L643-L758](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/psbt.cpp#L643-L758)):**
   For each `ScriptPubKeyMan`, `DescriptorScriptPubKeyMan::FillPSBT` reads `script` from `input.non_witness_utxo->vout[input.prev_out].scriptPubKey` (lines 1395–1399) and calls `SignPSBTInput` (line 1448), tolerating `PSBTError::INCOMPLETE` (line 1449). Inside `SignPSBTInput`, line 724 sets `sigdata.witness = false;` and line 730 calls `ProduceSignature`.
4. **Asymmetry in `SignStep` and `ProduceSignature` (`src/script/solver.cpp`, [L157-L182](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/solver.cpp#L157-L182); `src/script/sign.cpp`, [L644-L660](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/sign.cpp#L644-L660), [L747-L815](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/sign.cpp#L747-L815)):**
   - For the Taproot input (`OP_1 <32B>`), `Solver` returns `TxoutType::WITNESS_V1_TAPROOT` (line 168). Even when `sign=false` (`hide_secret=true`, so `SignStep` returns `solved == false`), `ProduceSignature` lines 800–805 check `else if (whichType == TxoutType::WITNESS_V1_TAPROOT && !P2SH)` without requiring `solved` and set `sigdata.witness = true;`. `SignPSBTInput` lines 741–742 then set `input.witness_utxo = utxo;`.
   - For the P2MR input (`OP_2 <32B>`), `Solver` returns `TxoutType::WITNESS_V2_P2MR` (line 172). `SignStep` hits `case TxoutType::WITNESS_V2_P2MR: return false;` (lines 658–660). Because `ProduceSignature` lines 800–808 omit `TxoutType::WITNESS_V2_P2MR`, `sigdata.witness` remains `false`, `SignPSBTInput` skips line 742, and `input.witness_utxo` stays null.
5. **PSBT-wide stripping aborted (`src/wallet/wallet.cpp`, [L2272](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/wallet/wallet.cpp#L2272); `src/psbt.cpp`, [L760-L795](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/psbt.cpp#L760-L795)):**
   `CWallet::FillPSBT` calls `RemoveUnnecessaryTransactions(psbtx)` at line 2272. On the P2MR input, `input.witness_utxo.IsNull()` is true at `src/psbt.cpp` line 768, triggering `to_drop.clear(); break;` (lines 770–771). Consequently, neither the P2MR input nor any co-spent Taproot input has its `non_witness_utxo` dropped. In the Taproot-only control, `witness_utxo` is populated with `wit_ver == 1`, so line 793 sets `non_witness_utxo = nullptr`.

### 2. Why This Is Distinct From Prior Records and `doc/p2mr-pqc.md`

- **Contrast with `FND-147390` (`ProcessPSBT`):** `FND-147390` covers `utxoupdatepsbt` and `descriptorprocesspsbt` (`src/rpc/rawtransaction.cpp:173-236`), which only exhibit the omission when `-txindex=1` or the funding transaction is in `node.mempool`. On a default `-txindex=0` node with confirmed outputs, `utxoupdatepsbt` misses `txindex` and `mempool`, falls back to `FindCoins` + `IsSegWitOutput` (`src/script/sign.cpp:1008-1012`), and populates compact `witness_utxo` with no `non_witness_utxo` for both P2MR and Taproot (verified in the `utxoupdatepsbt` contrast below: 368 base64 chars vs. 936 for `walletprocesspsbt`). A fix confined to `ProcessPSBT` leaves `walletprocesspsbt` affected.
- **Scope note on `doc/p2mr-pqc.md` ([L306-L308](https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L306-L308)):** While `doc/p2mr-pqc.md` states the wallet/PSBT lack P2MR signing support, `CWallet::FillPSBT` actively handles wallet-paid P2MR prevouts by attaching their full parent transactions under an explicit switch-to-`witness_utxo` contract, and silently disables `RemoveUnnecessaryTransactions` on co-spent wallet Taproot inputs.
- **Scope note on downstream signers:** Per `policy/severity.yaml`, this is `low` severity (no consensus, signature, or key property fails; `bdk-dev`'s `psbt_prevouts` falls back to `non_witness_utxo`, while any witness-only consumer or size-constrained transport must handle full parent transactions).
- **Fix coordination with `FND-007217` / `FND-029222` / `GRV-024540`:** Once `ProduceSignature` marks non-P2SH `WITNESS_V2_P2MR` with `sigdata.witness = true`, `RemoveUnnecessaryTransactions` will strip `non_witness_utxo` from P2MR inputs; `PSBTInputSignedAndVerified` (`src/psbt.cpp:579-583`) must also pass `SCRIPT_VERIFY_P2MR` so `finalizepsbt` accepts witness-only P2MR PSBTs.

### 3. Reproduction Script

Clean-room Python 3 stdlib script executed against `bitcoind` and `bitcoin-cli` built from `shrincsnet/bitcoin-dev` commit `d8b78453361927175ce9c3c4465bd9294659f26a` on an isolated local regtest node (`-regtest -txindex=0 -testactivationheight=p2mr@1`, test coins and ephemeral test keys only):

```python
#!/usr/bin/env python3
"""Clean-room regtest functional verification of walletprocesspsbt on P2MR + Taproot PSBTs.

Targets shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node).
Uses only Python stdlib + locally built bitcoind / bitcoin-cli on an isolated local regtest node.
"""
import hashlib
import json
import os
import shutil
import socket
import subprocess
import tempfile
import time

BUILD_BIN = os.environ.get("BITCOIN_BIN_DIR", "./build/bin")
BITCOIND = os.path.join(BUILD_BIN, "bitcoind")
BITCOIN_CLI = os.path.join(BUILD_BIN, "bitcoin-cli")


def free_port() -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


def cli(datadir: str, rpcport: int, *args, wallet: str | None = None):
    cmd = [BITCOIN_CLI, "-regtest", f"-datadir={datadir}", f"-rpcport={rpcport}"]
    if wallet:
        cmd.append(f"-rpcwallet={wallet}")
    cmd.extend(str(a) for a in args)
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(f"bitcoin-cli {' '.join(args)} failed: {proc.stderr.strip()}")
    out = proc.stdout.strip()
    try:
        return json.loads(out)
    except json.JSONDecodeError:
        return out


def wait_for_rpc(datadir: str, rpcport: int, timeout: float = 30.0):
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            cli(datadir, rpcport, "getblockcount")
            return
        except RuntimeError:
            time.sleep(0.25)
    raise RuntimeError("bitcoind RPC did not become ready")


def main():
    datadir = tempfile.mkdtemp(prefix="p2mr_walletpsbt_regtest_")
    rpcport = free_port()
    p2pport = free_port()
    proc = subprocess.Popen(
        [
            BITCOIND, "-regtest", "-server", "-listen=0", "-dnsseed=0",
            "-txindex=0", "-fallbackfee=0.0001", "-testactivationheight=p2mr@1",
            f"-datadir={datadir}", f"-rpcport={rpcport}", f"-port={p2pport}",
        ],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
    )
    try:
        wait_for_rpc(datadir, rpcport)
        dep = cli(datadir, rpcport, "getdeploymentinfo")
        p2mr_info = dep["deployments"]["p2mr"]
        assert p2mr_info["active"] is True
        print(f"[setup] p2mr active={p2mr_info['active']} min_activation_height={p2mr_info.get('min_activation_height')} height={p2mr_info.get('height')}")

        wname = "testwallet"
        cli(datadir, rpcport, "createwallet", wname)
        mine_addr = cli(datadir, rpcport, "getnewaddress", "", "bech32m", wallet=wname)
        cli(datadir, rpcport, "generatetoaddress", 101, mine_addr)
        print(f"[setup] regtest height={cli(datadir, rpcport, 'getblockcount')}, wallet={wname} funded")

        merkle_root = hashlib.sha256(b"clean-room-p2mr-walletprocesspsbt-root").hexdigest()
        p2mr_spk = "5220" + merkle_root
        decoded_p2mr = cli(datadir, rpcport, "decodescript", p2mr_spk)
        assert decoded_p2mr["type"] == "witness_v2_p2mr"
        p2mr_addr = decoded_p2mr["address"]
        tr_addr = cli(datadir, rpcport, "getnewaddress", "", "bech32m", wallet=wname)
        tr_info = cli(datadir, rpcport, "getaddressinfo", tr_addr, wallet=wname)
        tr_spk = tr_info["scriptPubKey"]
        print(f"[setup] p2mr_addr={p2mr_addr} (type={decoded_p2mr['type']})")
        print(f"[setup] tr_addr={tr_addr} (iswitness={tr_info['iswitness']}, witness_version={tr_info['witness_version']})")

        txid_p2mr = cli(datadir, rpcport, "sendtoaddress", p2mr_addr, "1.0", wallet=wname)
        txid_tr = cli(datadir, rpcport, "sendtoaddress", tr_addr, "1.0", wallet=wname)
        block_hashes = cli(datadir, rpcport, "generatetoaddress", 1, mine_addr)
        fund_height = cli(datadir, rpcport, "getblockcount")
        fund_hash = block_hashes[0]

        tx_p2mr = cli(datadir, rpcport, "decoderawtransaction", cli(datadir, rpcport, "gettransaction", txid_p2mr, wallet=wname)["hex"])
        tx_tr = cli(datadir, rpcport, "decoderawtransaction", cli(datadir, rpcport, "gettransaction", txid_tr, wallet=wname)["hex"])
        vout_p2mr = next(v["n"] for v in tx_p2mr["vout"] if v["scriptPubKey"]["hex"] == p2mr_spk)
        vout_tr = next(v["n"] for v in tx_tr["vout"] if v["scriptPubKey"]["hex"] == tr_spk)
        print(f"[funded] block={fund_height} hash={fund_hash} (-txindex=0)")
        print(f"[funded] p2mr_utxo={txid_p2mr}:{vout_p2mr}")
        print(f"[funded] tr_utxo={txid_tr}:{vout_tr}")

        dest_addr = cli(datadir, rpcport, "getnewaddress", "", "bech32m", wallet=wname)

        two_in_raw = cli(
            datadir, rpcport, "createpsbt",
            json.dumps([{"txid": txid_p2mr, "vout": vout_p2mr}, {"txid": txid_tr, "vout": vout_tr}]),
            json.dumps([{dest_addr: 1.999}]),
        )
        res_two = cli(datadir, rpcport, "walletprocesspsbt", two_in_raw, "false", wallet=wname)
        dec_two = cli(datadir, rpcport, "decodepsbt", res_two["psbt"])
        print(f"[two-input walletprocesspsbt sign=false] complete={res_two['complete']} b64_len={len(res_two['psbt'])}")
        print(f"  input[0] (P2MR)    keys={sorted(dec_two['inputs'][0].keys())}")
        print(f"  input[1] (Taproot) keys={sorted(dec_two['inputs'][1].keys())}")
        assert "non_witness_utxo" in dec_two["inputs"][0] and "witness_utxo" not in dec_two["inputs"][0]
        assert "non_witness_utxo" in dec_two["inputs"][1] and "witness_utxo" in dec_two["inputs"][1]

        tr_only_raw = cli(
            datadir, rpcport, "createpsbt",
            json.dumps([{"txid": txid_tr, "vout": vout_tr}]),
            json.dumps([{dest_addr: 0.999}]),
        )
        res_tr = cli(datadir, rpcport, "walletprocesspsbt", tr_only_raw, "false", wallet=wname)
        dec_tr = cli(datadir, rpcport, "decodepsbt", res_tr["psbt"])
        print(f"[taproot-only control walletprocesspsbt sign=false] complete={res_tr['complete']} b64_len={len(res_tr['psbt'])}")
        print(f"  input[0] (Taproot) keys={sorted(dec_tr['inputs'][0].keys())}")
        assert "witness_utxo" in dec_tr["inputs"][0] and "non_witness_utxo" not in dec_tr["inputs"][0]

        res_two_sign = cli(datadir, rpcport, "walletprocesspsbt", two_in_raw, "true", wallet=wname)
        dec_two_sign = cli(datadir, rpcport, "decodepsbt", res_two_sign["psbt"])
        print(f"[two-input walletprocesspsbt sign=true] complete={res_two_sign['complete']} b64_len={len(res_two_sign['psbt'])}")
        print(f"  input[0] (P2MR)    keys={sorted(dec_two_sign['inputs'][0].keys())}")
        print(f"  input[1] (Taproot) keys={sorted(dec_two_sign['inputs'][1].keys())}")
        assert "non_witness_utxo" in dec_two_sign["inputs"][0] and "witness_utxo" not in dec_two_sign["inputs"][0]
        assert "non_witness_utxo" in dec_two_sign["inputs"][1] and "witness_utxo" in dec_two_sign["inputs"][1]

        res_utxo = cli(datadir, rpcport, "utxoupdatepsbt", two_in_raw)
        dec_utxo = cli(datadir, rpcport, "decodepsbt", res_utxo)
        print(f"[contrast: two-input utxoupdatepsbt on confirmed -txindex=0] b64_len={len(res_utxo)}")
        print(f"  input[0] (P2MR)    keys={sorted(dec_utxo['inputs'][0].keys())}")
        print(f"  input[1] (Taproot) keys={sorted(dec_utxo['inputs'][1].keys())}")
        assert "witness_utxo" in dec_utxo["inputs"][0] and "non_witness_utxo" not in dec_utxo["inputs"][0]
        assert "witness_utxo" in dec_utxo["inputs"][1] and "non_witness_utxo" not in dec_utxo["inputs"][1]

        txid_both = cli(datadir, rpcport, "sendmany", "", json.dumps({p2mr_addr: 1.0, tr_addr: 1.0}), wallet=wname)
        cli(datadir, rpcport, "generatetoaddress", 1, mine_addr)
        tx_both = cli(datadir, rpcport, "decoderawtransaction", cli(datadir, rpcport, "gettransaction", txid_both, wallet=wname)["hex"])
        vb_p2mr = next(v["n"] for v in tx_both["vout"] if v["scriptPubKey"]["hex"] == p2mr_spk)
        vb_tr = next(v["n"] for v in tx_both["vout"] if v["scriptPubKey"]["hex"] == tr_spk)
        both_raw = cli(
            datadir, rpcport, "createpsbt",
            json.dumps([{"txid": txid_both, "vout": vb_p2mr}, {"txid": txid_both, "vout": vb_tr}]),
            json.dumps([{dest_addr: 1.999}]),
        )
        res_both = cli(datadir, rpcport, "walletprocesspsbt", both_raw, "false", wallet=wname)
        dec_both = cli(datadir, rpcport, "decodepsbt", res_both["psbt"])
        print(f"[shared-parent two-input walletprocesspsbt sign=false] complete={res_both['complete']}")
        print(f"  input[0] (P2MR)    keys={sorted(dec_both['inputs'][0].keys())}")
        print(f"  input[1] (Taproot) keys={sorted(dec_both['inputs'][1].keys())}")
        assert "non_witness_utxo" in dec_both["inputs"][0] and "witness_utxo" not in dec_both["inputs"][0]
        assert "non_witness_utxo" in dec_both["inputs"][1] and "witness_utxo" in dec_both["inputs"][1]

        print("ALL ASSERTIONS PASSED")
    finally:
        try:
            cli(datadir, rpcport, "stop")
        except Exception:
            proc.terminate()
        try:
            proc.wait(timeout=15)
        except subprocess.TimeoutExpired:
            proc.kill()
        shutil.rmtree(datadir, ignore_errors=True)


if __name__ == "__main__":
    main()
```

### 4. Exact Verbatim Output (Local Regtest, `d8b78453361927175ce9c3c4465bd9294659f26a`)

Note: `tr_addr`, block 102 `hash`, and funding `txid:vout` values are run-specific to each fresh ephemeral regtest chain, while `p2mr_addr`, `b64_len` (`936`, `496`, `900`, `368`), `decodepsbt` key sets, and all assertions are deterministic across runs.

```text
[setup] p2mr active=True min_activation_height=None height=1
[setup] regtest height=101, wallet=testwallet funded
[setup] p2mr_addr=bcrt1zd4rx3gy547kjp3fgcnkfqfs3f3z78qk8hh4e4p95dvazt0vw4n3sqtjfs9 (type=witness_v2_p2mr)
[setup] tr_addr=bcrt1pv0dz3aypkpz9cdudftfqavdntkw5l5w0sv2mw20llmee3f9qfc8sgpzddv (iswitness=True, witness_version=1)
[funded] block=102 hash=01e693e2b04d3e878c52c658492433e7ea932b786fc9fb0299dac33f8025fef3 (-txindex=0)
[funded] p2mr_utxo=4ee9e3979a4ccafb3c08a30078318d3432d0c9a5b4cafa4a0ad02c6ba1b4b408:1
[funded] tr_utxo=3f96f4edb230fa568bdc0ea32df9efb014f044677d128512b2806b40fd5761ef:0
[two-input walletprocesspsbt sign=false] complete=False b64_len=936
  input[0] (P2MR)    keys=['non_witness_utxo', 'previous_txid', 'previous_vout', 'sequence']
  input[1] (Taproot) keys=['non_witness_utxo', 'previous_txid', 'previous_vout', 'sequence', 'taproot_bip32_derivs', 'taproot_internal_key', 'witness_utxo']
[taproot-only control walletprocesspsbt sign=false] complete=False b64_len=496
  input[0] (Taproot) keys=['previous_txid', 'previous_vout', 'sequence', 'taproot_bip32_derivs', 'taproot_internal_key', 'witness_utxo']
[two-input walletprocesspsbt sign=true] complete=False b64_len=900
  input[0] (P2MR)    keys=['non_witness_utxo', 'previous_txid', 'previous_vout', 'sequence']
  input[1] (Taproot) keys=['final_scriptwitness', 'non_witness_utxo', 'previous_txid', 'previous_vout', 'sequence', 'witness_utxo']
[contrast: two-input utxoupdatepsbt on confirmed -txindex=0] b64_len=368
  input[0] (P2MR)    keys=['previous_txid', 'previous_vout', 'sequence', 'witness_utxo']
  input[1] (Taproot) keys=['previous_txid', 'previous_vout', 'sequence', 'witness_utxo']
[shared-parent two-input walletprocesspsbt sign=false] complete=False
  input[0] (P2MR)    keys=['non_witness_utxo', 'previous_txid', 'previous_vout', 'sequence']
  input[1] (Taproot) keys=['non_witness_utxo', 'previous_txid', 'previous_vout', 'sequence', 'taproot_bip32_derivs', 'taproot_internal_key', 'witness_utxo']
ALL ASSERTIONS PASSED
```

## Subagent verification

All static code inspection, blob SHA-1 checks, branch-HEAD parity diffs, MCP deduplication queries, C++ compilation of `shrincsnet/bitcoin-dev` at `d8b78453361927175ce9c3c4465bd9294659f26a`, and local regtest functional reproduction were executed and independently verified by the operator without delegating to other models.
