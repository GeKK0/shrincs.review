---
id: FND-270849
type: finding
title: No unit test parses p2mr@N into P2MRHeight or checks rejection
summary: No unit test builds chain parameters with -testactivationheight=p2mr@N or checks rejection of an unknown or out-of-range height. The only p2mr parse is functional at height 120; existing negative startup cases use other names and omit the upper bound.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-978980
lease: LSE-312676
finding_type: vector-gap
claim: At commit d8b78453, no unit test builds chain parameters with -testactivationheight=p2mr@N and checks consensus.P2MRHeight, and no unit test checks rejection of a misspelled deployment name or an out-of-range height. The only p2mr parse is a functional test at height 120, and no existing test asserts the height < INT_MAX upper bound.
targets:
- COD-net-node-p2mr-buried-deployment
- COD-net-node-p2mr-deployment-options
claimed_severity: informational
assumptions:
- The pinned tree at commit d8b78453361927175ce9c3c4465bd9294659f26a is the complete source under review, and no unlisted unit test adds p2mr parsing coverage.
- Functional tests are excluded because the lead asks specifically about unit tests.
- No compilation or test execution was performed; the finding rests on static reading and grep of the pinned tree.
evidence: '[''PIN-R4-net-node at shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a; blobs: src/chainparams.cpp bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7, src/kernel/chainparams.cpp 485b51301810b5da4cb362e265fe582821df3d91, src/consensus/params.h 2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a, src/deploymentinfo.cpp d2680c06cd3265fb99ee9a7aebaaacbebc4b6c15, src/test/p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5, test/functional/feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882.'', "grep -rn testactivationheight src/test --include=''*.cpp'' --include=''*.h'' returned only txvalidationcache_tests.cpp:20 (-testactivationheight=dersig@102) and fuzz/utxo_total_supply.cpp:44 (-testactivationheight=bip34@2); grep -rn P2MRHeight src/test returned only p2mr_tests.cpp:275 (assert default equals INT_MAX); grep -rn ''p2mr@'' test src/test returned only test/functional/feature_p2mr.py:151 (p2mr@120).", ''src/chainparams.cpp lines 26-46 contain the at-sign check, int32 parse,
  height < 0 and height >= INT_MAX rejection, GetBuriedDeployment lookup and Invalid name throw; src/kernel/chainparams.cpp lines 100-101 assign options.activation_heights.at(DEPLOYMENT_P2MR) to consensus.P2MRHeight; src/deploymentinfo.cpp lines 38-54 list p2mr as the fourth buried deployment name.'', ''src/test/p2mr_tests.cpp lines 267-276 construct chain parameters from default m_node.args for MAIN, TESTNET4, SIGNET and REGTEST and assert p2mr_tripwire_script and P2MRHeight == INT_MAX; no option is supplied. test/functional/feature_p2mr.py lines 149-155 supply -testactivationheight=p2mr@ACTIVATION_HEIGHT (120) and lines 484-488 assert the getdeploymentinfo height.'', ''Existing records GRV-041108 and GRV-112380 were checked against the same pinned lines and state the same unit-test absence, but classify it as harmless/upstream. FND-199222 was read as prior art for omitted deployment-name rejection tests at a different baseline.'']'
finder_confidence: 0.95
prior_art: GRV-041108 and GRV-112380 already state that no C++ unit test parses p2mr heights and that no test passes p2mr@0 or p2mr@2147483647, but they treat the missing unit test as matching upstream and not a defect. This record files the uncovered unit-parse path and the unasserted upper bound and name rejection as a vector gap. FND-199222 reports omitted old and mixed-case deployment-name startup tests at the earlier hashstone baseline; this finding is at d8b78453 and identifies the untested p2mr-specific parse and height bound. GRV-107101 and GRV-158217 establish the unknown-name rejection and chain-parameter defaults but do not cover unit-test parsing.
pins:
- pin: PIN-R4-net-node
  path: src/chainparams.cpp
  blob: bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
  lines: 26-46
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/chainparams.cpp#L26-L46
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.cpp
  blob: 485b51301810b5da4cb362e265fe582821df3d91
  lines: 100-101
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L100-L101
- pin: PIN-R4-net-node
  path: src/consensus/params.h
  blob: 2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a
  lines: 113-120
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/consensus/params.h#L113-L120
- pin: PIN-R4-net-node
  path: src/deploymentinfo.cpp
  blob: d2680c06cd3265fb99ee9a7aebaaacbebc4b6c15
  lines: 38-54
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/deploymentinfo.cpp#L38-L54
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 255-287
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L255-L287
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 146-157
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L146-L157
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 484-488
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L484-L488
links:
- type: about
  target: COD-net-node-p2mr-buried-deployment
- type: cites
  target: GRV-041108
- type: cites
  target: GRV-112380
- type: cites
  target: FND-199222
- type: cites
  target: GRV-107101
- type: cites
  target: GRV-158217
---

# No unit test parses p2mr@N into P2MRHeight or checks rejection

## What the text says

src/chainparams.cpp, lines 26-46, parses -testactivationheight=name@height: it requires an at-sign, parses an integer, rejects heights below 0 or at or above INT_MAX, looks up the buried name, and throws Invalid name for an unknown name. src/kernel/chainparams.cpp, lines 100-101, stores the parsed height in consensus.P2MRHeight. src/test/p2mr_tests.cpp, lines 271-276, asserts only the default P2MRHeight of INT_MAX, passing no p2mr option. test/functional/feature_p2mr.py, lines 151 and 487, passes p2mr@120 in a functional test.

## The issue

This concerns the node implementation's test suite, not the scheme. No unit test builds chain parameters with -testactivationheight=p2mr@N and checks consensus.P2MRHeight. No unit test asserts rejection of a misspelled or differently-cased name or of a height at or above INT_MAX. The only p2mr parse is functional at height 120, and negative cases use other names.

## Does it matter

Without a unit test, a change that removes the height >= INT_MAX check or makes name lookup case-insensitive passes the existing suite: the functional p2mr case uses height 120 and lowercase p2mr, and negative cases use other names. The p2mr parsing contract and its bounds are not pinned by a unit assertion.

## What would fix it

Add a unit test beside the existing chain-parameter case that builds parameters with -testactivationheight=p2mr@<height> and asserts consensus.P2MRHeight. Also assert startup exceptions for the upper bound, a negative height, and a misspelled or uppercase name.

## Words I introduce

Words: unit test, upper bound, case-variant, misspelled (descriptive terms; source vocabulary includes -testactivationheight, src/test, and the error strings).

# TASK-978980 / ASK-021627 working notes

## What the text says

src/chainparams.cpp, lines 26-46, parses -testactivationheight=name@height: it requires an at-sign, parses an integer, rejects heights below 0 or at or above INT_MAX, looks up the buried name, and throws Invalid name for an unknown name. src/kernel/chainparams.cpp, lines 100-101, stores the parsed height in consensus.P2MRHeight. src/test/p2mr_tests.cpp, lines 271-276, asserts only the default P2MRHeight of INT_MAX, passing no p2mr option. test/functional/feature_p2mr.py, lines 151 and 487, passes p2mr@120 in a functional test.

## The issue

This concerns the node implementation's test suite, not the scheme. No unit test builds chain parameters with -testactivationheight=p2mr@N and checks consensus.P2MRHeight. No unit test asserts rejection of a misspelled or differently-cased name or of a height at or above INT_MAX. The only p2mr parse is functional at height 120, and negative cases use other names.

## Does it matter

Without a unit test, a change that removes the height >= INT_MAX check or makes name lookup case-insensitive passes the existing suite: the functional p2mr case uses height 120 and lowercase p2mr, and negative cases use other names. The p2mr parsing contract and its bounds are not pinned by a unit assertion.

## What would fix it

Add a unit test beside the existing chain-parameter case that builds parameters with -testactivationheight=p2mr@<height> and asserts consensus.P2MRHeight. Also assert startup exceptions for the upper bound, a negative height, and a misspelled or uppercase name.

## Words I introduce

Words: unit test, upper bound, case-variant, misspelled (descriptive terms; source vocabulary includes -testactivationheight, src/test, and the error strings).

Detailed wording removed from the answer sections is kept in the evidence and examples below: `src/chainparams.cpp` 26-46 parses each value, rejects `height < 0` and `height >= std::numeric_limits<int>::max()`, calls `GetBuriedDeployment`, and throws `Invalid name`; `src/kernel/chainparams.cpp` 100-101 stores it in `consensus.P2MRHeight`; the upper-bound examples are `p2mr@2147483647` and `p2mr@2147483648`, the negative example is a negative height, and the name examples are `P2MR@1` or `p2mr2@1`.

Baseline: R4, `PIN-R4-net-node` = `shrincsnet/bitcoin-dev` at `d8b78453361927175ce9c3c4465bd9294659f26a` (47 files listed in `sources.txt`; only those files are cited as pinned).

## Question

Is parsing of `-testactivationheight=p2mr@N` covered by a unit test? Specifically, does any unit test build chain parameters with `p2mr@N` and check `consensus.P2MRHeight`, plus rejection of a misspelled deployment name or an out-of-range height?

## Answer

**Finding (vector-gap, confidence 0.95, severity informational).** No C++ unit test at this baseline builds chain parameters with `-testactivationheight=p2mr@N` or checks `consensus.P2MRHeight` for a configured height. No unit test checks rejection of a misspelled/case-variant deployment name or of an out-of-range height (in particular the upper bound `height >= INT_MAX`). The only p2mr option parse anywhere in the tests is functional (`test/functional/feature_p2mr.py:151`, height 120). Existing functional negative startup cases use other deployment names and a negative height, so the upper bound and name-rejection branches are untested by any unit assertion.

This is recorded as a finding rather than already-reported: existing records `GRV-041108` and `GRV-112380` note the same unit-test absence but dismiss it as matching upstream/not a defect. `GRV-041108` also says a missing negative test that matches upstream is not a defect. Under this task's rule, a missing test case/coverage gap is still a reportable vector gap when a plausible wrong implementation passes the existing suite (see below). The prior records are named in `prior` and the difference is stated in `prior_art`.

## Pinned evidence (checked against PIN-R4-net-node)

Blob IDs via `git hash-object -t blob`:

| File | Blob | Relevant lines |
|---|---|---|
| `src/chainparams.cpp` | `bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7` | 26-46 |
| `src/kernel/chainparams.cpp` | `485b51301810b5da4cb362e265fe582821df3d91` | 78-104, especially 100-101 |
| `src/consensus/params.h` | `2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a` | 113-120 |
| `src/deploymentinfo.cpp` | `d2680c06cd3265fb99ee9a7aebaaacbebc4b6c15` | 38-54 |
| `src/test/p2mr_tests.cpp` | `ca0e2ed550a0428f227bc8214aacd1a8085b41d5` | 255-287 (assertion at 271-276) |
| `test/functional/feature_p2mr.py` | `3e9387acd9aec9119c7053ecd25b466d0b985882` | 146-157, 484-488 |

What the pinned lines say:

- `src/chainparams.cpp` 26-46 (`HandleDeploymentArgs`):
  - requires an `@` in every `-testactivationheight` value;
  - parses the height with `ParseInt32` and rejects `height < 0` or `height >= std::numeric_limits<int>::max()`;
  - resolves the name through `GetBuriedDeployment` (optional) and throws `Invalid name` when not found;
  - writes the accepted height into `options.activation_heights[deployment]`.
- `src/deploymentinfo.cpp` 38-54 lists the buried names (`segwit`, `bip34`, `dersig`, `cltv`, `csv`, `p2mr`); `p2mr` is accepted by `GetBuriedDeployment`.
- `src/kernel/chainparams.cpp` 100-101 (`ApplyDeploymentOptions`) assigns the stored option to `consensus.P2MRHeight`.
- `src/consensus/params.h` 113-120 defines `DEPLOYMENT_P2MR` and `P2MRHeight{INT_MAX}`; default is `INT_MAX`.
- `src/test/p2mr_tests.cpp` 267-276 constructs chain parameters for MAIN, TESTNET4, SIGNET, REGTEST using the fixture's default `m_node.args` (no `-testactivationheight` option) and asserts only the default tripwire script and `P2MRHeight == INT_MAX`. The test passes `INT_MAX` as the default, not a configured `p2mr@N`.
- `test/functional/feature_p2mr.py` 149-155 sets `-testactivationheight=p2mr@120` (and tripwire key) on three regtest nodes; lines 484-488 check `getdeploymentinfo` reports `height: ACTIVATION_HEIGHT`. This is a functional test, not a unit test.

## Search record

From the pinned `PIN-R4-net-node` tree:

```
$ grep -rn "testactivationheight" src/test --include='*.cpp' --include='*.h'
src/test/txvalidationcache_tests.cpp:20:  ... extra_args = {"-testactivationheight=dersig@102"}
src/test/fuzz/utxo_total_supply.cpp:44:   "-testactivationheight=bip34@2",

$ grep -rn "P2MRHeight" src/test --include='*.cpp' --include='*.h'
src/test/p2mr_tests.cpp:275: BOOST_CHECK_EQUAL(params->GetConsensus().P2MRHeight, std::numeric_limits<int>::max());

$ grep -rn "p2mr@" test src/test --include='*.py' --include='*.cpp' --include='*.h'
test/functional/feature_p2mr.py:151: f"-testactivationheight=p2mr@{ACTIVATION_HEIGHT}",
```

No C++ unit test contains `p2mr@`, and no unit test checks `P2MRHeight` other than the default `INT_MAX` assertion. The other C++ option uses are `dersig@102` in a test fixture and `bip34@2` in a fuzz target; neither tests rejection or p2mr.

I also observed, outside `sources.txt` at the same commit, that `test/functional/rpc_blockchain.py` lines 184-193 test generic startup errors `name@2`, `bip34@-2`, and empty value. Those are functional and do not cover p2mr-specific/case-variant rejection or an upper-bound height (`INT_MAX`, `INT_MAX+1`). Because that file is not in `sources.txt`, it is not listed in `pins` and no pinned claim depends on it; the pinned absence of unit-test coverage is established by the `src/test` searches above.

## Plausible wrong implementations not caught

1. Remove or weaken the `height >= std::numeric_limits<int>::max()` rejection in `HandleDeploymentArgs`. Existing tests still pass: `feature_p2mr.py` uses height 120; the functional negative case uses `bip34@-2`; no test uses height `INT_MAX` or above for any name. A unit test asserting `p2mr@2147483647` and `p2mr@2147483648` throw would catch it.
2. Make `GetBuriedDeployment` case-insensitive (or accept a misspelled alias). Existing tests pass: the only valid p2mr test uses lowercase `p2mr`, and no negative test uses an uppercase/misspelled variant of a known name. A unit test asserting `P2MR@1` or `p2mr2@1` throws would catch it.
3. Remove the `P2MRHeight` assignment in `ApplyDeploymentOptions`: the functional feature test's activation checks would likely catch this end to end, but there is no unit-level assertion that a built chain parameter object carries the configured height.

## Prior records checked

- `GRV-041108`: states no C++ unit test parses p2mr heights; also covers `p2mr@0`/`p2mr@1` and config precedence. It calls the missing negative test matching upstream not a defect.
- `GRV-112380`: states no test passes `p2mr@0` or `p2mr@2147483647`, that negative functional cases use other names, and that no C++ unit test parses p2mr heights (citing `GRV-041108`).
- `FND-199222`: reports missing startup tests for old/mixed-case deployment names at a different (hashstone) baseline; prior art for deployment-name rejection testing, not duplicate at d8b78453.
- `GRV-107101`: unknown `-testactivationheight` names are rejected at startup via `GetBuriedDeployment` returning nullopt; establishes the runtime rejection behavior, not unit-test coverage.
- `GRV-158217`: all chainparams constructors share `P2MRHeight` default `INT_MAX` and tripwire script; establishes the default, leaves unit parse coverage open.

Required known records were also read: `FND-065281` (p2mr@0 vs p2mr@1 flags), `FND-165930` (p2mr@0 accepted, default INT_MAX), `FND-168082` (config overrides command line), `GRV-143035`, `GRV-144488`, `GRV-144657` (P2MR/P-521/Tapscript key parsers), `GRV-157922` (single buried p2mr deployment), `GRV-158217`. Additional background records read: `GRV-107041`, `GRV-106639`, `GRV-022791`, `GRV-132140`, `GRV-110016`, `GRV-106764`, `GRV-046850`, `GRV-083618`, `GRV-107618`.

## What was not done

No compilation or test execution was performed; all findings are from static reading and grep of the pinned tree at `d8b78453`. JSON written to `answer.json`; validated with Python (`title` 62 chars, `summary` 251 chars, section word counts 68/55/52/34, total 209 words, within 40-250).
