---
id: FND-275296
type: finding
title: No registry or test prevents a future buried deployment reusing a name
summary: 'Nothing ties DeploymentName outputs to distinct strings or to GetBuriedDeployment keys: no registry, static_assert or test checks uniqueness. The present six names are distinct, but a future deployment case returning "p2mr" compiles and passes existing tests.'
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
task: TASK-981242
lease: LSE-317627
finding_type: vector-gap
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, no registry, static_assert, or test enforces that DeploymentName maps distinct buried deployments to distinct strings or that GetBuriedDeployment maps each emitted name back to the same deployment. A future BuriedDeployment with a DeploymentName case returning the already-used string "p2mr" compiles clean and passes the pinned tests, leaving the RPC deployment keys ambiguous and command-line lookup able to resolve one name to only one deployment.
targets:
- COD-net-node-p2mr-buried-deployment
claimed_severity: informational
assumptions:
- The pinned tree at commit d8b78453361927175ce9c3c4465bd9294659f26a is complete for the files listed in sources.txt; a full-tree grep of src/test and test/functional also found no test referring to DeploymentName or GetBuriedDeployment.
- The added future buried deployment is hypothetical; the present six names are distinct and no defect exists at this commit.
- The compiler check used a standalone model with the pinned switch bodies plus a hypothetical enumerator; no node or full unit/functional suite was built or run.
evidence: 'Pinned source PIN-R4-net-node, shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a; blob SHA-1s recomputed with git blob format: src/deploymentinfo.cpp d2680c06cd3265fb99ee9a7aebaaacbebc4b6c15, src/consensus/params.h 2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a, src/chainparams.cpp bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7, src/kernel/chainparams.cpp 485b51301810b5da4cb362e265fe582821df3d91, src/rpc/blockchain.cpp 4a38e20869ca21293f7144323812c437bd57dd5d, test/functional/feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882, src/test/p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5, doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea. (1) What the code says and what it requires. DeploymentName (src/deploymentinfo.cpp L18-36) switches over all six BuriedDeployment values with no default and returns bip34, bip65, bip66, csv, segwit, p2mr; assert(ValidDeployment(dep)) at L20. GetBuriedDeployment (L38-54) is an if/else chain accepting segwit, bip34, dersig,
  cltv, csv, p2mr and returning std::nullopt otherwise. The BuriedDeployment enum and ValidDeployment upper bound are at src/consensus/params.h L26-38. DeploymentHeight (params.h L153-170) and ApplyDeploymentOptions (src/kernel/chainparams.cpp L78-104) have switches over the same enum with no default. The RPC calls SoftForkDescPushBack, which emits softforks.pushKV(DeploymentName(dep), ...) at src/rpc/blockchain.cpp L1343 for each buried deployment passed by DeploymentInfo L1538-1544, including DEPLOYMENT_P2MR at L1543. HandleDeploymentArgs (src/chainparams.cpp L26-46) uses GetBuriedDeployment(deployment_name) at L41 as the only name lookup for -testactivationheight and writes options.activation_heights[*buried_deployment] at L42 or throws Invalid name at L44. doc/p2mr-pqc.md L224 states P2MR is a buried deployment named p2mr and L233 gives testactivationheight=p2mr@1. The cited code therefore gives each deployment one name string used as an RPC object key and makes the name lookup the sole
  selector for a deployment; the cited text states no separate general uniqueness rule. (2) Registry / static_assert / test search. A script and grep over the pinned tree found no registry or name table shared by the two functions: the string literals are duplicated independently in DeploymentName L22-33 and GetBuriedDeployment L40-51. No static_assert mentions DeploymentName, GetBuriedDeployment, or a deployment name in the five cited production files; a grep for static_assert over the full pinned src showed only unrelated authenticity, script-size and vector checks. grep -rn ''DeploymentName\|GetBuriedDeployment'' over the full pinned src, test/functional and contrib found only src/deploymentinfo.cpp L18/L38, src/chainparams.cpp L41, src/rpc/blockchain.cpp L1343/L1398, src/deploymentinfo.h L25/L27/L33; none of the 756 files under src/test and test/functional mentions either function. The pinned tests that touch the deployment output are test/functional/feature_p2mr.py and src/test/p2mr_tests.cpp:
  feature_p2mr.py L150-155 sets -testactivationheight=p2mr@120, L487 asserts deployments[''p2mr''] equals {"type":"buried","active":False,"height":ACTIVATION_HEIGHT}, L488 asserts p2mr is absent on node 2, and L669/L671 assert p2mr active and P2MR in script_flags after activation. p2mr_tests.cpp L271-275 creates chain params for four chains and asserts only the default P2MRHeight == INT_MAX; it never calls DeploymentName or GetBuriedDeployment. So existing tests exercise the present p2mr output and option spelling only; they never enumerate all valid deployments, never assert pairwise distinct names, and never assert round-trip lookup for the name strings. (3) Existing current mappings. The six DeploymentName outputs are pairwise distinct today, and the six GetBuriedDeployment keys are distinct today. The current non-inverse pair (DeploymentName emits bip65 and bip66 while GetBuriedDeployment accepts cltv and dersig) is inherited and already recorded, not this lead''s defect. (4) Plausible
  wrong future implementation and why existing tests miss it. Add a new buried deployment DEPLOYMENT_FUTURE after DEPLOYMENT_P2MR, extend ValidDeployment and add the required switch cases, and in DeploymentName copy the P2MR arm so case DEPLOYMENT_FUTURE also returns "p2mr" while GetBuriedDeployment accepts a distinct new spelling "future". The compiler''s switch warning is satisfied because the new enumerator has a case, and the duplicate returned string is not compared anywhere. No test names DEPLOYMENT_FUTURE or calls DeploymentName, and the new deployment is inactive at INT_MAX in all existing tests, so the pinned tests do not fail. A standalone C++ model with the pinned switch bodies plus this duplicate-name arm compiled clean with clang++ 19.1.7 -std=c++20 -Wall -Wextra -Wswitch -Werror=switch and printed P2MR=p2mr FUTURE=p2mr; a duplicate (''p2mr'', DEPLOYMENT_FUTURE) lookup branch was also compiled without error. Re-pointing the existing p2mr lookup itself would affect feature_p2mr.py,
  which checks the present p2mr option and output, but no test would catch a future deployment returning p2mr in its own name case or colliding under another existing name. Thus this is a genuine missing uniqueness/round-trip assertion, not an already-caught wrong version; no pinned prose states a general uniqueness requirement beyond the code''s one-key-per-deployment and one-deployment-per-name use.'
finder_confidence: 0.94
prior_art: GRV-175576 already censused the three BuriedDeployment switches, recorded that no pinned test names DeploymentName, DeploymentHeight, GetBuriedDeployment or DeploymentEnabled, and proved that -Wswitch catches only a missing case when a hypothetical future enumerator is appended; it does not test whether a present case may return a duplicate name string, whether future lookup arms may reuse an existing key, or whether any test asserts name uniqueness, and its mutant only checks switch completeness. GRV-045131 and GRV-106764 establish today's six output names are distinct and that bip65/bip66 versus cltv/dersig is an inherited round-trip mismatch, but they do not ask about future name reuse or registry/test enforcement. GRV-046147 adds one enum-only buried deployment and shows the build and 837 unit tests pass with the new deployment absent from the RPC list, but it adds no duplicate-name case and does not test DeploymentName/GetBuriedDeployment. GRV-109057 covers append-only BuriedDeployment
  integer discriminants, not the string names. GRV-107101 covers rejection of unknown names by GetBuriedDeployment, not uniqueness. FND-270849 covers missing unit tests for p2mr@N parsing and rejection, not tests for deployment names. None answers whether a registry or test prevents a future deployment reusing p2mr; this check adds the explicit uniqueness/round-trip test audit and a duplicate-name future-deployment mutant.
pins:
- pin: PIN-R4-net-node
  path: src/deploymentinfo.cpp
  blob: d2680c06cd3265fb99ee9a7aebaaacbebc4b6c15
  lines: 18-54
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/deploymentinfo.cpp#L18-L54
- pin: PIN-R4-net-node
  path: src/consensus/params.h
  blob: 2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a
  lines: 26-38
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/consensus/params.h#L26-L38
- pin: PIN-R4-net-node
  path: src/consensus/params.h
  blob: 2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a
  lines: 153-170
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/consensus/params.h#L153-L170
- pin: PIN-R4-net-node
  path: src/chainparams.cpp
  blob: bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
  lines: 26-46
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/chainparams.cpp#L26-L46
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.cpp
  blob: 485b51301810b5da4cb362e265fe582821df3d91
  lines: 78-104
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L78-L104
- pin: PIN-R4-net-node
  path: src/rpc/blockchain.cpp
  blob: 4a38e20869ca21293f7144323812c437bd57dd5d
  lines: 1331-1344
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/rpc/blockchain.cpp#L1331-L1344
- pin: PIN-R4-net-node
  path: src/rpc/blockchain.cpp
  blob: 4a38e20869ca21293f7144323812c437bd57dd5d
  lines: 1535-1546
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/rpc/blockchain.cpp#L1535-L1546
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
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 667-671
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L667-L671
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 255-287
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L255-L287
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 222-240
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L222-L240
links:
- type: about
  target: COD-net-node-p2mr-buried-deployment
- type: cites
  target: GRV-175576
- type: cites
  target: GRV-045131
- type: cites
  target: GRV-106764
- type: cites
  target: GRV-046147
- type: cites
  target: GRV-109057
- type: cites
  target: FND-270849
- type: cites
  target: GRV-107101
---

# No registry or test prevents a future buried deployment reusing a name

## What the text says

The deployment name function returns one short string per buried deployment, and the lookup function accepts short names for the command-line activation option. The RPC uses the returned string as its object key; the command-line parser uses the lookup to select one deployment. The P2MR text says P2MR is a buried deployment named p2mr.

## The issue

This concerns the node software, not the signature scheme. There is no registry, compile-time assertion, or test requiring the emitted names to stay distinct or requiring each emitted name to resolve back to its deployment. The compiler warns only when a new buried deployment lacks a switch case; it does not compare returned strings. Six emitted names are distinct today, so no collision exists now.

## Does it matter

The name is the RPC object key and the command-line selector for one deployment, so distinct deployments need distinct names for those uses to be unambiguous; no cited text adds another requirement. A future deployment could return p2mr from its name case while disabled, leaving current tests passing. Once enabled, the RPC object would carry two entries under one key, and lookup would reach one deployment. Existing tests check only the present p2mr entry, never enumerate names.

## What would fix it

Add a unit test that visits every valid buried deployment, asserts the returned names are pairwise distinct, and asserts the lookup maps each returned name back to that deployment. Defining the names once and deriving both functions from one table would let a static assertion reject duplicates.

## Words I introduce

Registry: a single table listing each deployment and its name. Pairwise distinct: no two deployments return the same name. Collision: two deployments resolving to one name. Object key: the name string used in the RPC result object.

# Working notes for LSE-317627 (TASK-981242, ASK-023132, baseline R4)

## Question

Buried deployment name collisions with future deployments: `DeploymentName` returns short
strings such as `csv`, `segwit` and `p2mr` from `src/deploymentinfo.cpp` lines 18-36. Is
there a registry or test preventing a future buried deployment from reusing the name `p2mr`
or a name that `GetBuriedDeployment` already maps to a different value?

## Outcome

**Finding, type `vector-gap`, severity `informational`, confidence 0.94.**

No registry, `static_assert`, or test in the pinned tree enforces that buried deployment
names are unique or that `DeploymentName`/`GetBuriedDeployment` agree on each name. The six
names emitted today are pairwise distinct, and the lookup keys are distinct, so there is no
current collision. The unaddressed case is a future buried deployment that is added with a
name case returning an already-used string (for example `"p2mr"` while the lookup accepts a
new spelling), or a future lookup arm reusing an existing key. The compiler's `-Wswitch`
only requires the new enumerator to have a case; it does not compare returned strings. A
plausible duplicate-name future deployment compiles clean and does not fail the pinned tests
because no test enumerates deployment names or calls either function directly.

## Pinned source checked (PIN-R4-net-node, shrincsnet/bitcoin-dev d8b78453)

Pin root: `PIN-R4-net-node `.

| File | Blob | Lines used |
|---|---|---|
| `src/deploymentinfo.cpp` | `d2680c06cd3265fb99ee9a7aebaaacbebc4b6c15` | 18-54 |
| `src/consensus/params.h` | `2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a` | 26-38, 153-170 |
| `src/chainparams.cpp` | `bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7` | 26-46 |
| `src/kernel/chainparams.cpp` | `485b51301810b5da4cb362e265fe582821df3d91` | 78-104 |
| `src/rpc/blockchain.cpp` | `4a38e20869ca21293f7144323812c437bd57dd5d` | 1331-1344, 1535-1546 |
| `test/functional/feature_p2mr.py` | `3e9387acd9aec9119c7053ecd25b466d0b985882` | 146-157, 484-488, 667-671 |
| `src/test/p2mr_tests.cpp` | `ca0e2ed550a0428f227bc8214aacd1a8085b41d5` | 255-287 |
| `doc/p2mr-pqc.md` | `3b020bd70810c933a4b8315e2915e1bd0ffa10ea` | 222-240 |

What the code does:

- `DeploymentName` (`src/deploymentinfo.cpp` L18-36) asserts `ValidDeployment(dep)` at L20,
  switches over all six `Consensus::BuriedDeployment` enumerators with no `default`, and
  returns `bip34`, `bip65`, `bip66`, `csv`, `segwit`, `p2mr` (L22-33); trailing `return ""`
  at L35.
- `GetBuriedDeployment` (`src/deploymentinfo.cpp` L38-54) is an independent if/else chain
  accepting `segwit`, `bip34`, `dersig`, `cltv`, `csv`, `p2mr` (L40-51), returning
  `std::nullopt` otherwise (L53). The string literals are duplicated, not shared with
  `DeploymentName`.
- `BuriedDeployment` is `int16_t` from `std::numeric_limits<int16_t>::min()` through
  `DEPLOYMENT_P2MR` (`src/consensus/params.h` L26-37); `ValidDeployment(dep)` is
  `dep <= DEPLOYMENT_P2MR` (L38).
- The other two switches over the same enum are (`src/consensus/params.h` L153-170) and
  `ApplyDeploymentOptions` (`src/kernel/chainparams.cpp` L78-104); both have no `default`
  and handle all six enumerators.
- `SoftForkDescPushBack` calls `softforks.pushKV(DeploymentName(dep), ...)` at
  `src/rpc/blockchain.cpp` L1343; `DeploymentInfo` passes all six buried enumerators by
  name at L1538-1543 (P2MR at L1543) plus `DEPLOYMENT_TESTDUMMY` at L1544.
- `HandleDeploymentArgs` (`src/chainparams.cpp` L26-46) calls
  `GetBuriedDeployment(deployment_name)` at L41 and stores the returned enum in
  `options.activation_heights[*buried_deployment]` at L42, else throws `Invalid name` at
  L44. This is the only configuration parser for buried deployment names.
- `doc/p2mr-pqc.md` L224 says P2MR is a buried deployment named `p2mr`, and L233 uses
  `testactivationheight=p2mr@1`.

Contract for uniqueness: the name is used as the RPC object key (one key per enabled
deployment) and as the sole command-line selector (one deployment per accepted name). No
pinned prose states a separate general uniqueness rule; that role is the only requirement
the cited code shows. There is no registry/table shared by the two functions.

## Search for a registry or test

`check_names.py` (kept in this directory) recomputes the blob hashes and parses the pinned
`DeploymentName` and `GetBuriedDeployment` arms. Output stored in `check_names.out`:

```
output_names_distinct True lookup_names_distinct True
non_roundtrip_emitted ['DEPLOYMENT_CLTV', 'DEPLOYMENT_DERSIG']
non_roundtrip_accepted [('cltv', 'DEPLOYMENT_CLTV'), ('dersig', 'DEPLOYMENT_DERSIG')]
src/test hits 0 []
test/functional hits 0 []
... static_assert_mentions_deployment_name False
```

- `grep -rn 'DeploymentName\|GetBuriedDeployment'` over the full pinned `src`,
  `test/functional` and `contrib` finds only `src/deploymentinfo.cpp` (L18, L38),
  `src/chainparams.cpp` (L41), `src/rpc/blockchain.cpp` (L1343, L1398), and
  `src/deploymentinfo.h` (L25, L27, L33). None of the 756 files under `src/test` and
  `test/functional` mentions either function.
- No `static_assert` in the five cited production files mentions either function or a
  deployment name. A grep over pinned `src` shows no deployment-name uniqueness assertion.
- Nearest existing tests:
  - `test/functional/feature_p2mr.py` L150-155 passes `-testactivationheight=p2mr@120`;
    L487 asserts `getdeploymentinfo()["deployments"]["p2mr"]` equals
    `{"type": "buried", "active": False, "height": ACTIVATION_HEIGHT}`; L488 asserts
    `p2mr` is absent on node 2; L669 and L671 assert `p2mr` active and `P2MR` in
    `script_flags` after activation. These check only the present `p2mr` output and option
    spelling, not pairwise distinctness or all deployments.
  - `src/test/p2mr_tests.cpp` L271-275 constructs parameters for four chain types and
    asserts only the default `P2MRHeight == INT_MAX`. It never calls `DeploymentName` or
    `GetBuriedDeployment`.
- Current six emitted names are distinct, and current six lookup keys are distinct. The
  existing non-inverse pair (`bip65`/`bip66` emitted versus `cltv`/`dersig` accepted) is
  inherited and already covered by prior records; it is not this lead's defect.

## Why a wrong future implementation passes existing tests

Plausible mutant: add `DEPLOYMENT_FUTURE` after `DEPLOYMENT_P2MR`, widen
`ValidDeployment`, add the required switch cases, and in `DeploymentName` copy the P2MR arm
so `DEPLOYMENT_FUTURE` also returns `"p2mr"` while `GetBuriedDeployment` accepts a new
spelling `"future"` for it. The compiler's `-Wswitch` is satisfied. No test names the new
enumerator or calls either function; the new deployment is inactive (`INT_MAX`) in existing
tests, so no existing assertion sees it. A standalone model `compile_check.cpp` with the
pinned switch bodies plus the future case compiled clean with:

```
clang++ 19.1.7 (x86_64) -std=c++20 -Wall -Wextra -Wswitch -Werror=switch compile_check.cpp
./compile_check_clang
P2MR=p2mr FUTURE=p2mr lookup(p2mr)=-32763 lookup(future)=-32762
```

A duplicate `"p2mr"` lookup arm for the future deployment also compiled without error.
Re-pointing the existing `p2mr` lookup itself would affect `feature_p2mr.py`, which uses
the present p2mr option and output, but no test catches a future deployment returning
`p2mr` in its own name case, or a collision on a name not directly asserted.

## Prior records checked

- `GRV-175576`: censuses the three `BuriedDeployment` switches, records that no pinned test
  names `DeploymentName`, `DeploymentHeight`, `GetBuriedDeployment` or `DeploymentEnabled`,
  and shows `-Wswitch` catches a missing future case. It does not test duplicate returned
  strings, duplicate lookup keys, or any uniqueness/round-trip assertion; its mutant only
  checks case completeness.
- `GRV-045131`, `GRV-106764`: current six names distinct; four round-trip and two inherited
  mismatches (`bip65`/`cltv`, `bip66`/`dersig`). No future-reuse or registry/test question.
- `GRV-046147`: adds one enum-only buried deployment; build, 837 unit tests and
  `rpc_blockchain.py` pass, with the new deployment absent from `getdeploymentinfo`. No
  duplicate-name case and no `DeploymentName`/`GetBuriedDeployment` test.
- `GRV-109057`: append-only enum discriminants, not string names.
- `GRV-107101`: unknown-name rejection at startup, not duplicate names.
- `FND-270849`: missing unit tests for parsing `p2mr@N` and rejection of invalid names or
  heights, not deployment-name uniqueness.
- Other records read and found unrelated to this specific gap: `FND-065281`,
  `FND-168082`, `FND-268699`, `GRV-172878`, `GRV-175576`, `GRV-175818`, `GRV-176053`,
  `GRV-176530`, `GRV-046357`.

## Verification limits

- Static reading and grep of the pinned tree plus the standalone C++ model above; no full
  node, unit test binary, or functional test was built or run.
- Only commit `d8b78453361927175ce9c3c4465bd9294659f26a` was checked.
- The future deployment is hypothetical; no current collision exists at this commit.
- g++ is not installed in this environment; clang++ 19.1.7 was used for the compile check.


## Script check_names.py

```python
import hashlib, os, re
base='pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a/'
files=['src/deploymentinfo.cpp','src/consensus/params.h','src/chainparams.cpp','src/kernel/chainparams.cpp','src/rpc/blockchain.cpp','test/functional/feature_p2mr.py','src/test/p2mr_tests.cpp','doc/p2mr-pqc.md']
for f in files:
    b=open(base+f,'rb').read()
    print(f, hashlib.sha1(f'blob {len(b)}\0'.encode()+b).hexdigest())
text=open(base+'src/deploymentinfo.cpp').read()
dn=re.findall(r'case Consensus::(DEPLOYMENT_\w+):\s*return "([^"]+)";',text)
gb=re.findall(r'(?:if|else if) \(name == "([^"]+)"\) \{\s*return Consensus::BuriedDeployment::(DEPLOYMENT_\w+);',text)
print('DeploymentName', dn)
print('GetBuriedDeployment', gb)
print('output_names_distinct', len(dn)==len({n for _,n in dn}), 'lookup_names_distinct', len(gb)==len({n for n,_ in gb}))
inv={name:dep for dep,name in dn}
lookup=dict(gb)
print('non_roundtrip_emitted', sorted(dep for dep,name in dn if lookup.get(name)!=dep))
print('non_roundtrip_accepted', sorted((name,dep) for name,dep in gb if inv.get(name)!=dep))
for root in ['src/test','test/functional']:
    hits=[]
    for dp,_,fs in os.walk(base+root):
        for fn in fs:
            if fn.endswith(('.cpp','.h','.py')):
                p=os.path.join(dp,fn)
                if re.search(r'DeploymentName|GetBuriedDeployment',open(p,errors='replace').read()):
                    hits.append(os.path.relpath(p,base))
    print(root,'hits',len(hits),hits)
for f in ['src/deploymentinfo.cpp','src/consensus/params.h','src/chainparams.cpp','src/kernel/chainparams.cpp','src/rpc/blockchain.cpp']:
    t=open(base+f).read()
    print(f,'static_assert_mentions_deployment_name',bool(re.search(r'static_assert[^;]*(DeploymentName|GetBuriedDeployment)',t)))
```
