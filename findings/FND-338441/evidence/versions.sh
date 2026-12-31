#!/bin/sh
# Paths: SRC is the pinned source tree, BUILD its CMake build directory, OUT the output directory, TMP scratch.
# IsSegWitOutput, the utxoupdatepsbt UTXO-set branch and its tests in upstream Bitcoin Core releases, against the pin.
# Usage: versions.sh UPSTREAM_GIT_DIR PIN_DIR
U=$1; P=$2
body() { awk '/^bool IsSegWitOutput/,/^}/' | git hash-object --stdin; }
echo "# IsSegWitOutput body, the utxoupdatepsbt gate and the utxoupdatepsbt rows of rpc_psbt.py: upstream Bitcoin Core releases and the pin d8b78453"
for r in v28.0 v29.0 v30.0 v31.0 v32.2 HEAD; do
  b=$(git -C "$U" show "${r}:src/script/sign.cpp" 2>/dev/null | body)
  g=$(git -C "$U" show "${r}:src/rpc/rawtransaction.cpp" 2>/dev/null | grep -c "IsSegWitOutput(provider, coin.out.scriptPubKey)")
  t=$(git -C "$U" show "${r}:test/functional/rpc_psbt.py" 2>/dev/null | grep -c "utxoupdatepsbt")
  tr=$(git -C "$U" show "${r}:test/functional/rpc_psbt.py" 2>/dev/null | grep -c -i "utxoupdatepsbt.*\(tr(\|bech32m\|taproot\)")
  echo "upstream ${r} ($(git -C "$U" rev-parse --short "${r}^{commit}" 2>/dev/null)): IsSegWitOutput body ${b}; gate lines ${g}; rpc_psbt.py lines naming utxoupdatepsbt ${t}, of them with a Taproot input ${tr}"
done
echo "pin d8b78453: IsSegWitOutput body $(body < "$P/src/script/sign.cpp"); gate lines $(grep -c "IsSegWitOutput(provider, coin.out.scriptPubKey)" "$P/src/rpc/rawtransaction.cpp"); rpc_psbt.py lines naming utxoupdatepsbt $(grep -c utxoupdatepsbt "$P/test/functional/rpc_psbt.py"); P2MR tests naming utxoupdatepsbt or witness_utxo $(cat "$P"/test/functional/*p2mr* | grep -c "utxoupdatepsbt\|witness_utxo")"
