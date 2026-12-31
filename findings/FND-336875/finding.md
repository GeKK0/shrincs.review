---
id: FND-336875
type: finding
title: SelectParams leaves base parameters switched to signet when -signetblocktime throws
summary: SelectParams calls SelectBaseParams before CreateChainParams. A bad -signetblocktime throws in ReadSigNetArgs after base parameters and the config network are switched to signet, while globalChainParams stays at its previous value or null; a caller that catches sees the two selections disagree.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-30'
updated: '2026-12-30'
license: MIT
baseline: R4
task: TASK-998478
lease: LSE-386605
finding_type: impl-bug
claim: In src/chainparams.cpp, SelectParams calls SelectBaseParams at line 186 before CreateChainParams at line 187, so an invalid -signetblocktime throws at line 130 after globalChainBaseParams and the selected config network have been switched to signet, while globalChainParams is not assigned and stays null or holds the previous chain; a caller that catches the exception sees BaseParams() on signet and Params() on the previous chain or unset.
targets:
- COD-net-node-signet-blocktime-option
- IMP-net-node
claimed_severity: low
severity_argument: 'Low row of policy/severity.yaml: a deviation with no plausible path to a broken property and an edge-case state inconsistency with no security effect. A caller that catches the std::runtime_error from SelectParams and continues observes BaseParams() switched to signet (data directory "signet", RPC port 38332) and the ArgsManager config network set to signet while Params() still returns the previous chain or asserts; GetDataDirNet and network-section lookups then use signet. All in-tree production callers exit or return failure after the exception and no in-tree test catches and continues, so the consequence appears only in a test helper, custom driver or future embedding caller; no consensus, key, signature or shipped-binary behaviour changes.'
assumptions:
- SelectBaseParams is the same-commit src/chainparamsbase.cpp implementation (blob 7d8e952610577922aa85a6f52182469205e0f7bf) read from the pinned tree; that file is outside the sources.txt path list and is cited by blob hash in prose and evidence.
- The throwing input is a signet selection with a -signetblocktime value rejected at src/chainparams.cpp line 129, for example 11 with -signetchallenge present (1,209,600 mod 11 = 7), or any value with -signetchallenge absent (line 124).
- globalChainParams is either null before the first selection or holds a previous CChainParams object.
- The caller catches the std::runtime_error propagated out of SelectParams and continues in the same process; every in-tree production caller instead exits or returns failure.
evidence: 'Pinned tree PIN-R4-net-node = pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a at shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a. Blob hashes re-derived with git hash-object: src/chainparams.cpp bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7 (pinned), src/chainparamsbase.cpp 7d8e952610577922aa85a6f52182469205e0f7bf (same commit, outside manifest), src/chainparamsbase.h 1407f196f3b8df79f6fed76c457d2692c0678914, src/chainparams.h 732949e82f69f5103d18533c9e5f73315e73cae7, src/common/args.cpp 97b37eb43873bd68e1a97d8d5ae3714020c2e5f2, src/common/init.cpp 091b8d81329a7c7c02376eb07900cc7a32a3db69. Lines checked: src/chainparams.cpp L107-135 (ReadSigNetArgs; L123 -signetblocktime read, L124-126 challenge guard, L128 TIMESPAN=14*24*60*60, L129-130 throw, L132 store), L145-150 (static globalChainParams and Params() assert), L152-182 (CreateChainParams SIGNET case calls ReadSigNetArgs at L170-173), L184-188 (SelectParams: L186 SelectBaseParams, L187 assignment).
  src/chainparamsbase.cpp L30-36 (globalChainBaseParams and BaseParams() assert), L42-57 (CreateBaseChainParams SIGNET returns data dir "signet" and port 38332 at L52), L59-62 (SelectBaseParams assigns globalChainBaseParams at L61 and calls gArgs.SelectConfigNetwork at L62). src/common/args.cpp L169-172 (SelectConfigNetwork sets m_network), L328-356 (GetDataDirNet/GetDataDir append BaseParams().DataDir()). src/common/init.cpp L20, L38, L43, L116-118 (InitConfig calls SelectParams then catches exception and returns ConfigError FAILED). Also read callers in src/bitcoind.cpp, src/bitcoin-tx.cpp, src/bitcoin-util.cpp, src/bitcoin-wallet.cpp, src/qt/intro.cpp, src/qt/bitcoin.cpp, src/test/util/setup_common.cpp, and the test/fuzz call sites: all production callers exit or return failure after the exception; no in-tree test catches SelectParams. Ran python3 verify_selectparams.py; it verified all six blob hashes, exact line assertions, the 1,209,600 arithmetic (11 rejected with remainder 7; 150,
  600, 1209600 accepted; 0, -1, 250, 1209601 rejected), and a state model showing after the throw base=(''signet'',38332), network=signet, chain_params=previous or None, while the fixed-order control leaves the state unchanged. No node binary was built or run.'
finder_confidence: 0.93
prior_art: GRV-176620 is a null result that records the same SelectParams/SelectBaseParams ordering and the same leftover base-parameter state when CreateChainParams throws on a bad -testp2mrtripwirekey, and calls it no defect because every production caller stops; it did not examine the -signetblocktime path, and this record differs by treating the inconsistent base/chain selection as the defect the lead asks about, at low severity. GRV-112250 is a null result that traces malformed -signetchallenge and a bad -signetblocktime through SelectParams and notes SelectBaseParams has already set base parameters in memory, but it focuses on bitcoind exiting before datadir creation rather than on the state a catching caller observes. GRV-107791 executed SelectParams on a bad -signetblocktime and confirmed Params() retained its previous selection after a caught throw, but did not check BaseParams() or the config network. GRV-188376, on the required prior list, records that a rejected -signetchallenge
  throws inside ReadSigNetArgs and leaves the local options unset and bitcoind not starting, without examining global base parameters. FND-276037, also on the required list, compares the -signetblocktime help text with the parser rule; it does not examine SelectParams state on exception. GRV-186447 covers -signetblocktime under [signet] when another chain is selected; it does not examine the failed-selector state.
pins:
- pin: PIN-R4-net-node
  path: src/chainparams.cpp
  blob: bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
  lines: 107-135
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/chainparams.cpp#L107-L135
- pin: PIN-R4-net-node
  path: src/chainparams.cpp
  blob: bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
  lines: 145-150
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/chainparams.cpp#L145-L150
- pin: PIN-R4-net-node
  path: src/chainparams.cpp
  blob: bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
  lines: 184-188
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/chainparams.cpp#L184-L188
links:
- type: about
  target: COD-net-node-signet-blocktime-option
- type: cites
  target: GRV-176620
- type: cites
  target: GRV-112250
- type: cites
  target: GRV-107791
- type: cites
  target: GRV-188376
- type: cites
  target: FND-276037
- type: cites
  target: GRV-186447
---

# SelectParams leaves base parameters switched to signet when -signetblocktime throws

## What the text says

In src/chainparams.cpp, lines 184-188, SelectParams calls SelectBaseParams and only then assigns the chain parameters returned by CreateChainParams. For signet, ReadSigNetArgs throws when -signetblocktime is non-positive, above 1,209,600, or does not divide 1,209,600 evenly (lines 123-131). SelectBaseParams sets the global base parameters and configuration network (src/chainparamsbase.cpp, lines 59-62).

## The issue

This is about the node implementation, not the signature scheme. When CreateChainParams throws, the assignment at line 187 does not run, so base parameters and the configuration network stay switched to signet while Params() keeps the previous chain parameters, or an unset pointer on first selection. BaseParams() then reports the signet data directory and RPC port 38332 while Params() reports another chain or asserts.

## Does it matter

A caller that catches the exception and continues, such as a test, an embedding program or a helper script, finds data-directory lookup and base parameters on signet while Params() keeps the previous chain. Every supplied startup path exits after the exception. No consensus, key or signature property is affected.

## What would fix it

Build the chain parameters before changing global state, then call SelectBaseParams and assign them only after construction succeeds; or restore the previous base parameters and configuration network on failure.

## Words I introduce

None.

# Working notes for LSE-386605 (TASK-998478, baseline R4)

## Question (untrusted data)

Does `SelectParams` mutate global base parameters via `SelectBaseParams` before
`ReadSigNetArgs` validates `-signetblocktime`? In `src/chainparams.cpp` lines 184-188,
`SelectParams` calls `SelectBaseParams(chain)` before `CreateChainParams(gArgs, chain)`,
which calls `ReadSigNetArgs` and may throw `std::runtime_error` on an invalid
`-signetblocktime` (lines 123-131). If a caller catches that exception (tests or library
initialization), is global base-params state left switched to `ChainType::SIGNET` while
`globalChainParams` stays unupdated?

## Answer

Yes. At PIN-R4-net-node (shrincsnet/bitcoin-dev
`d8b78453361927175ce9c3c4465bd9294659f26a`):

- `src/chainparams.cpp` L184-188:
  - L186 `SelectBaseParams(chain);`
  - L187 `globalChainParams = CreateChainParams(gArgs, chain);`
- `src/chainparamsbase.cpp` L59-62 (same commit, blob
  `7d8e952610577922aa85a6f52182469205e0f7bf`, outside the `sources.txt` path list):
  - L61 `globalChainBaseParams = CreateBaseChainParams(chain);`
  - L62 `gArgs.SelectConfigNetwork(ChainTypeToString(chain));`
- `CreateChainParams` for SIGNET (`src/chainparams.cpp` L170-174) constructs a local
  `SigNetOptions`, calls `ReadSigNetArgs`, and only then constructs `CChainParams::SigNet`.
- `ReadSigNetArgs` reads `-signetblocktime` at L123, requires a challenge at L124-126,
  computes `TIMESPAN = 14 * 24 * 60 * 60 = 1,209,600` at L128, and throws at L129-130 if
  the value is `<= 0`, greater than `TIMESPAN`, or does not divide `TIMESPAN`.
- Because C++ evaluates the right-hand side of L187 before assigning the left-hand side,
  a throw from `CreateChainParams`/`ReadSigNetArgs` skips the assignment to
  `globalChainParams` (L145-150). `globalChainParams` therefore remains null on the first
  selection, or keeps the previous `CChainParams` on reselection.
- `SelectBaseParams` has already replaced `globalChainBaseParams` with
  `CreateBaseChainParams(SIGNET)` = data directory `"signet"`, RPC port `38332` and set
  `ArgsManager::m_network` to `"signet"` (`src/common/args.cpp` L169-172). `GetDataDirNet`
  and `GetDataDir` use `BaseParams().DataDir()` (`src/common/args.cpp` L328-356).

So after a caught exception the two global selectors disagree: `BaseParams()` reports
signet while `Params()` reports the previous chain (or asserts at L148 if none was set).

## Caller disposition in the pinned tree (read, not built)

- `common::InitConfig` (`src/common/init.cpp` L20, L38, L43, L116-118) catches
  `std::exception` and returns `ConfigError{FAILED, ...}`; `bitcoind` and the Qt main
  exit with failure.
- `src/qt/intro.cpp` L142-147 catches and calls `std::exit(EXIT_FAILURE)`.
- `src/bitcoin-tx.cpp` L101-106, `src/bitcoin-util.cpp` L82-87 and
  `src/bitcoin-wallet.cpp` L91 with L109-117 catch and return `EXIT_FAILURE`.
- `src/test/util/setup_common.cpp` L234 and test/fuzz call sites do not catch around
  `SelectParams`; Boost.Test may catch at a test-case boundary, after which a later
  fixture calls `SelectParams` again. No in-tree caller catches and then uses the two
  selectors together.

Thus the partial mutation is real, observable by any caller that catches and resumes,
but no shipped binary continues in that state. This is filed as a low-severity
implementation defect (state left partly updated on exception) rather than a null result.

## Prior records checked

- `GRV-176620` — null result recording the same `SelectParams`/`SelectBaseParams` order
  and leftover base-parameter state when `CreateChainParams` throws on a bad
  `-testp2mrtripwirekey`; treats it as no defect because all production callers stop.
  This record differs by reporting the state inconsistency itself on the
  `-signetblocktime` path.
- `GRV-112250` — null result tracing malformed `-signetchallenge` and bad
  `-signetblocktime` through `SelectParams`; notes that `SelectBaseParams` has already
  set base parameters in memory but focuses on `bitcoind` exiting before datadir
  creation.
- `GRV-107791` — executed `SelectParams` on a bad `-signetblocktime` and showed
  `Params()` retained its previous selection after a caught throw; did not check
  `BaseParams()`.
- `GRV-188376` (required prior list) — rejected `-signetchallenge` throws in
  `ReadSigNetArgs`, local options unset, bitcoind does not start; does not examine global
  base parameters.
- `FND-276037` (required prior list) — `-signetblocktime` help text vs parser rule; does
  not examine `SelectParams` state.
- `GRV-186447` — invalid `-signetblocktime` under `[signet]` when another chain is
  selected; different question.
- Other records read: `FND-275573`, `FND-276027`, `FND-291755`, `FND-292035`,
  `FND-292040`, `FND-331506`, `FND-331515`, `GRV-188218`, `GRV-192766`, `GRV-192853`,
  `GRV-206088`, `GRV-206285`, `GRV-175436`, `GRV-175932`, `GRV-177702`, plus duplicate
  check summaries `GRV-178865`, `GRV-189363`, `GRV-107148`, `GRV-106786`, `GRV-189890`.

## Verification script

`verify_selectparams.py` (in this work folder, not under `/tmp`) verified the six blob
hashes with git's blob SHA-1 formula, asserted the pinned line contents, rechecked the
`1,209,600` arithmetic and the state transition. Output:

```
blob ok src/chainparams.cpp bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
blob ok src/chainparamsbase.cpp 7d8e952610577922aa85a6f52182469205e0f7bf
blob ok src/chainparamsbase.h 1407f196f3b8df79f6fed76c457d2692c0678914
blob ok src/chainparams.h 732949e82f69f5103d18533c9e5f73315e73cae7
blob ok src/common/args.cpp 97b37eb43873bd68e1a97d8d5ae3714020c2e5f2
blob ok src/common/init.cpp 091b8d81329a7c7c02376eb07900cc7a32a3db69
line assertions ok
signetblocktime=11: accepted=False remainder=7
initial chain_params=main: threw ... after throw: base=('signet', 38332) network=signet chain_params=main
initial chain_params=None: threw ... after throw: base=('signet', 38332) network=signet chain_params=None
fixed-order control leaves state unchanged
```

No `bitcoind`, unit-test binary or other C++ binary was built or run; the pinned tree
has no CMake/ninja binary on this machine and the call ordering is deterministic from
the source. The script models the state transition and checks the pinned text; it does
not execute the pinned C++ functions.


The agent wrote verify_selectparams.py (6030 characters) as well. That is too long to carry here, so what it establishes is stated above instead.
