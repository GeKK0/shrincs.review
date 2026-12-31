# C++20 Reproducer Transcript — `shrincsnet/bitcoin-dev@d8b78453` Unsigned Cluster Weight Bypass

Compiled with `g++ -std=c++20 -O1 -fsanitize=address,undefined` directly against unmodified `src/txgraph.cpp`, `src/primitives/transaction.cpp`, `src/uint256.cpp`, and `src/util/check.cpp` at commit `d8b78453361927175ce9c3c4465bd9294659f26a`.

## Observed Output (Exit Code `0`, `0` ASan/UBSan errors)
```text
Pinned commit: d8b78453361927175ce9c3c4465bd9294659f26a
Cluster weight limit (DEFAULT_CLUSTER_SIZE_LIMIT_KVB * 4000): 404000 WU
Unconfirmed SHRINCS parent weight in mempool: 398000 WU
Child P2MR/SHRINCS unsigned GetTransactionWeight(*tx): 548 WU
Child P2MR/SHRINCS signed   GetTransactionWeight(*tx) (= tx_sizes.weight via input_weights): 6417 WU
SigOps cost for P2MR-only child: 0 (identical in both paths)

[Wallet pre-check CheckPolicyLimits(unsigned tx)]
  Staged cluster weight: 398548 WU <= 404000 WU -> TxGraph::IsOversized(TOP) = false (PASSES -walletrejectlongchains=1!)

[Mempool admission CheckMemPoolPolicyLimits(signed tx)]
  Staged cluster weight: 404417 WU > 404000 WU -> TxGraph::IsOversized(TOP) = true (REJECTED: too-large-cluster!)
PASS: Reproducer confirmed unsigned cluster weight bypass and GRV-089569 refutation.
```
