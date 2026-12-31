---
id: "FND-304350"
type: "finding"
title: "bitcoin-dev CreateTransactionInternal checks cluster weight on unsigned tx, burning SHRINCS leaves"
summary: "In shrincsnet/bitcoin-dev (d8b78453), CreateTransactionInternal checks tx_sizes.weight against MAX_STANDARD_TX_WEIGHT when sign=false, but passes unsigned tx (~548 WU) to checkChainLimits. Mandatory external P2MR/SHRINCS PSBTs bypass the 404k-WU cluster limit and burn one-time SHRINCS leaves."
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
task: "TASK-994350"
lease: "LSE-350095"
pins:
  - pin: "PIN-R4-net-node"
    path: "src/policy/policy.h"
    blob: "a852f6290f7189660cb31a3e8ad2690700d4e897"
    lines: "38-75"
    symbol: "MAX_STANDARD_TX_WEIGHT (400,000) and DEFAULT_CLUSTER_SIZE_LIMIT_KVB (101 = 404,000 WU) enforced by wallet/mempool"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/policy/policy.h#L38-L75"
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "1018-1022"
    symbol: "MemPoolAccept CheckMemPoolPolicyLimits -> too-large-cluster (contrasted with src/wallet/spend.cpp:1410-1434 & src/txmempool.cpp:848-857)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L1018-L1022"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "108-136"
    symbol: "SHRINCS witness sizes (4,619B stateful / 5,778B stateless) driving cluster weight growth"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L108-L136"
links:
  - type: "about"
    target: "IMP-net-node"
  - type: "about"
    target: "COD-net-node-p2mr-policy"
  - type: "cites"
    target: "FND-031206"
  - type: "cites"
    target: "GRV-089569"
  - type: "cites"
    target: "FND-004666"
targets: ["IMP-net-node", "COD-net-node-p2mr-policy"]
finding_type: "impl-bug"
claim: "In shrincsnet/bitcoin-dev at pinned commit d8b78453361927175ce9c3c4465bd9294659f26a, wallet::CreateTransactionInternal (src/wallet/spend.cpp:1410-1434) handles unsigned PSBT funding (`sign == false`, used by fundrawtransaction, walletcreatefundedpsbt, psbtbumpfee, and send with add_to_wallet=false — the only node wallet flows supporting external P2MR/SHRINCS inputs via options.input_weights) by checking `tx_sizes.weight > MAX_STANDARD_TX_WEIGHT` at L1415, yet ten lines later at L1426 passes the unsigned `CTransactionRef tx` (empty witness, ~548 WU) to `wallet.chain().checkChainLimits(tx)` -> `CTxMemPool::CheckPolicyLimits(tx)` -> `StageAddition(tx, ..., sigops_cost=0)` (src/node/interfaces.cpp:733-740, src/txmempool.cpp:848-857, 1053-1076). TxGraph therefore stages `GetTransactionWeight(*tx)` (~548 WU) instead of `tx_sizes.weight` (~6,417 WU for one stateless SHRINCS witness). Spending a 398,000-WU unconfirmed SHRINCS parent with a 6,417-WU P2MR/SHRINCS child passes `-walletrejectlongchains=1` (398,548 <= 404,000 WU), burns a change keypool entry, and hands the PSBT to the external SHRINCS signer — causing the signer to irreversibly consume a stateful one-time leaf on a transaction that mempool admission (src/validation.cpp:1019-1020) immediately rejects with `too-large-cluster` (404,417 > 404,000 WU). This directly refutes GRV-089569's conclusion that P2MR-only transactions (sigops_cost == 0) have identical wallet pre-check and mempool admission checks."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml (conservatively bounded below medium, matching precedent FND-031206): causes an operational policy pre-check bypass and potential stateful SHRINCS one-time leaf burn on external-signer P2MR PSBT workflows near the 404,000-WU mempool cluster limit despite -walletrejectlongchains=1, without breaking key secrecy or unforgeability (waiting for ancestors to confirm lets the signed transaction broadcast), while directly refuting GRV-089569."
assumptions:
  - "A caller funds an unsigned P2MR/SHRINCS PSBT via fundrawtransaction, walletcreatefundedpsbt, psbtbumpfee, or send(add_to_wallet=false) with input_weights while spending an unconfirmed parent whose mempool cluster weight sits within one SHRINCS witness (~5,869 WU) of the 404,000-WU cluster limit."
evidence: "Source trace of first-party shrincsnet/bitcoin-dev@d8b78453361927175ce9c3c4465bd9294659f26a across src/wallet/spend.cpp:1410-1434, src/node/interfaces.cpp:733-740, src/txmempool.cpp:848-857/1053-1076, src/policy/policy.h:38-74, and src/validation.cpp:1018-1022, plus an ASan/UBSan C++20 reproducer compiled directly against unmodified src/txgraph.cpp and src/primitives/transaction.cpp (evidence/repro_h2_c1_unsigned_cluster_weight.md) showing CheckPolicyLimits passing at 398,548 WU while signed admission rejects as too-large-cluster at 404,417 WU."
evidence_receipts:
  - claim: "CreateTransactionInternal checks tx_sizes.weight at src/wallet/spend.cpp:1415 but passes unsigned tx to checkChainLimits(tx) at L1426, staging GetTransactionWeight(*tx) into TxGraph."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "src/wallet/spend.cpp and src/txmempool.cpp are first-party repository files at d8b78453361927175ce9c3c4465bd9294659f26a outside the 47-file manifest; anchored to pinned src/policy/policy.h and src/validation.cpp."
  - claim: "Isolated C++20 harness linked against unmodified src/txgraph.cpp and src/primitives/transaction.cpp reproduces IsOversized==false on unsigned 548-WU child vs IsOversized==true (too-large-cluster) on signed 6,417-WU child."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Links real TxGraph and CTransaction weight code directly without booting a full bitcoind regtest daemon."
finder_confidence: 0.94
prior_art: "Distinct from prior COD-net-node-p2mr-policy record FND-004666 (P2MR policy rules). Checked live MCP duplicate_check (duplicate: false) and search. Distinct from FND-031206 (m_max_tx_weight / TRUC weight caps) and directly refutes GRV-089569 (which examined only sigops_cost=0 and concluded P2MR-only wallet pre-check and mempool admission checks are identical)."
---


## What the text says

In `shrincsnet/bitcoin-dev` (`src/policy/policy.h`, lines 38–74; `src/validation.cpp`, lines 1018–1022), mempool admission rejects any transaction whose cluster exceeds 404,000 weight units (`DEFAULT_CLUSTER_SIZE_LIMIT_KVB * 4000`) with `too-large-cluster`. In `src/wallet/spend.cpp` (lines 1410–1434), `CreateTransactionInternal` checks `tx_sizes.weight > MAX_STANDARD_TX_WEIGHT` at line 1415 when `sign` is false, then passes `tx` to `checkChainLimits(tx)` at line 1426 to enforce `-walletrejectlongchains`.

## The issue

This finding is about the SHRINCSNET node (`shrincsnet/bitcoin-dev`), not the SHRINCS cryptographic scheme itself. When `sign` is false—as in `fundrawtransaction`, `walletcreatefundedpsbt`, `psbtbumpfee`, and `send` with `add_to_wallet=false`, the only wallet RPCs that fund external P2MR/SHRINCS inputs via `input_weights`—`tx` still has empty witnesses (~548 WU). Passing that unsigned `tx` into `checkChainLimits` -> `CheckPolicyLimits` -> `StageAddition` stages `GetTransactionWeight(*tx)` (~548 WU) instead of `tx_sizes.weight` (~6,417 WU for a single stateless SHRINCS witness), silently undercounting the cluster by nearly 6,000 WU per input.

## Does it matter

Yes. Because external P2MR/SHRINCS signing requires funding unsigned PSBTs, a child spending a 398,000-WU unconfirmed SHRINCS parent passes `-walletrejectlongchains=1` (398,548 <= 404,000 WU), reserves change, and reaches the external SHRINCS signer. The signer then irreversibly burns a stateful one-time leaf signing a transaction that mempool admission immediately rejects as `too-large-cluster` (404,417 > 404,000 WU). This also contradicts the earlier null claim that zero-sigop P2MR transactions have identical pre-check and mempool admission checks.

## What would fix it

Extend `interfaces::Chain::checkChainLimits` and `CTxMemPool::CheckPolicyLimits` with an optional estimated-weight parameter so `CreateTransactionInternal` passes `tx_sizes.weight` when `sign` is false and `StageAddition` stages `std::max(GetTransactionWeight(*tx), weight_override)`.

## Words I introduce

None.

---

## Detailed Analysis

### Code Trace (`shrincsnet/bitcoin-dev@d8b78453361927175ce9c3c4465bd9294659f26a`)
1. `src/wallet/spend.cpp:1414-1415`: `CreateTransactionInternal` explicitly uses `tx_sizes.weight` (which accounts for caller-supplied `input_weights` on external P2MR/SHRINCS inputs when `sign == false`) to enforce `MAX_STANDARD_TX_WEIGHT`.
2. `src/wallet/spend.cpp:1424-1430`: When `gArgs.GetBoolArg("-walletrejectlongchains", DEFAULT_WALLET_REJECT_LONG_CHAINS)` is enabled, it calls `wallet.chain().checkChainLimits(tx)` with the **unsigned** `CTransactionRef tx` (empty witness stack).
3. `src/node/interfaces.cpp:733-740` -> `src/txmempool.cpp:848-857, 1053-1076, 1120-1128`: `CheckPolicyLimits` calls `StageAddition(tx, ..., /*sigops_cost=*/0)`, which computes `GetTransactionWeight(*tx)` (`548 WU`) and inserts that tiny weight into `TxGraph`.
4. `src/validation.cpp:1019-1020`: Once signed externally with a 5,778-byte SHRINCS witness (plus control block and script, `6,417 WU`), mempool admission stages the true weight (`398,000 + 6,417 = 404,417 WU > 404,000 WU`) and rejects the signed transaction with `too-large-cluster` — after the stateful SHRINCS leaf has already been irreversibly burned.

### Refutation of `GRV-089569`
`GRV-089569` analyzed only `sigops_cost == 0` in `CheckPolicyLimits` and concluded that P2MR-only transactions face identical wallet pre-checks and mempool admission checks. Even with `sigops_cost == 0` in both paths, the missing witness weight on `!sign` PSBTs creates a ~5,869-WU-per-input gap between wallet pre-check and mempool admission.
