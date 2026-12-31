---
id: FND-275659
type: finding
title: CChainParams::ApplyDeploymentOptions omits the ValidDeployment assert siblings make
summary: At the pinned node commit, ApplyDeploymentOptions switches over the six BuriedDeployment enumerators with no default and no assert(ValidDeployment(dep)); an out-of-range key supplied through DeploymentOptions is silently ignored, while DeploymentName and the status helpers assert ValidDeployment.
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
task: TASK-981413
lease: LSE-318074
finding_type: impl-bug
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, CChainParams::ApplyDeploymentOptions (src/kernel/chainparams.cpp lines 78-104) switches over the six BuriedDeployment enumerators with no default and omits the assert(ValidDeployment(dep)) that sibling DeploymentName (src/deploymentinfo.cpp line 20) makes. A kernel caller that supplies an activation_heights entry keyed by a BuriedDeployment cast from an integer outside the six named enumerators has that entry silently ignored, not rejected.
targets:
- COD-net-node-p2mr-buried-deployment
- COD-net-node-p2mr-deployment-options
claimed_severity: low
severity_argument: This is an interface-validation defect at the shared kernel chain-parameter entry point, matching the low row for a deviation with no plausible path to a broken property and a defence-in-depth check omitted. The public option structs and constructors accept a DeploymentOptions map keyed by BuriedDeployment, and ApplyDeploymentOptions omits the assert(ValidDeployment(dep)) that sibling DeploymentName makes, so a caller supplying a cast key outside the six enumerators gets its activation height silently ignored rather than aborted. All in-tree callers supply valid enumerators today and the C API does not expose these options, so no current consensus behaviour changes; the missing interface check itself remains a defect under the review rule that a helper omitting a check its siblings make is filed at low severity.
assumptions:
- Static source inspection at PIN-R4-net-node d8b78453361927175ce9c3c4465bd9294659f26a; no node build or runtime test was performed.
- BuriedDeployment has fixed underlying type int16_t, so casts within int16_t range are defined and ValidDeployment(dep) is true for exactly the six values -32768 through -32763 and false for -32762 through 32767.
- In-tree callers currently supply only valid enumerators; the affected caller is a programmatic C++ user of the public kernel chain-parameter option structs and constructors.
- Assertions stay active in node builds because the tree rejects NDEBUG, as recorded in GRV-175818.
evidence: 'Pinned files read at PIN-R4-net-node (shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a), blobs recomputed by check_apply_options.py: src/kernel/chainparams.cpp blob 485b51301810b5da4cb362e265fe582821df3d91 (lines 78-104 ApplyDeploymentOptions: loop line 83, switch line 84, six cases lines 85-102, no default, no assert/ValidDeployment, void return; call sites lines 147, 277, 384, 535, 637); src/kernel/chainparams.h blob 24bb3c4ec82831d50fa5b907d42c1a1469ae45f8 (lines 139-144 activation_heights unordered_map<BuriedDeployment,int>; lines 166-183 public MainNetOptions/TestNetOptions/RegTestOptions/SigNetOptions carry dep_opts and public static constructors take them); src/deploymentinfo.cpp blob d2680c06cd3265fb99ee9a7aebaaacbebc4b6c15 (lines 18-36 DeploymentName, assert(ValidDeployment(dep)) at line 20); src/consensus/params.h blob 2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a (lines 26-38 enum BuriedDeployment : int16_t from -32768 to DEPLOYMENT_P2MR -32763, ValidDeployment
  dep <= DEPLOYMENT_P2MR). Same-commit non-pinned corroboration: src/deploymentstatus.h blob 921c7c1877353840e03b8e84e96640b689c85942 asserts ValidDeployment(dep) at lines 16, 29, 42 before calling DeploymentHeight. Command: python3 check_apply_options.py in the work folder; all assertions passed (5 blobs, 6 cases, no default/assert, ValidDeployment true for exactly 6 int16 values, map type, public constructors). No compiler or node run.'
finder_confidence: 0.95
prior_art: GRV-046784 answers the literal question at the same pinned commit (yes, ApplyDeploymentOptions silently ignores an unrecognized BuriedDeployment key; six cases, no default, no ValidDeployment check) but concludes no defect and tells callers to validate keys; this record differs by treating the missing ValidDeployment assertion that sibling DeploymentName makes as the interface-validation defect. FND-198474 reports the same missing assert in ApplyDeploymentOptions at bitcoin-hashstone/bitcoin hashstone-rest b469e9c9 for DEPLOYMENT_HASHSTONE (target COD-hashstone-pr7-policy-deployment), a different repository, commit, enumerator and target; this check establishes it at PIN-R4-net-node d8b78453 for DEPLOYMENT_P2MR. GRV-175818, on this target, establishes that assertions stay on and examines DeploymentName and DeploymentHeight from an NDEBUG premise, not ApplyDeploymentOptions. FND-168082, on this target, examines duplicate activation height precedence through HandleDeploymentArgs,
  not out-of-range enum keys. FND-270849, on this target, records the missing unit parse/negative test, not the shipped missing assertion. GRV-175576, on this target, notes that ApplyDeploymentOptions takes no ValidDeployment assert but attributes that defect to FND-191051 (whose claim is about DeploymentHeight); that record-wording slip is not filed here.
pins:
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.cpp
  blob: 485b51301810b5da4cb362e265fe582821df3d91
  lines: 78-104
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L78-L104
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.h
  blob: 24bb3c4ec82831d50fa5b907d42c1a1469ae45f8
  lines: 139-144
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.h#L139-L144
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.h
  blob: 24bb3c4ec82831d50fa5b907d42c1a1469ae45f8
  lines: 166-183
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.h#L166-L183
- pin: PIN-R4-net-node
  path: src/deploymentinfo.cpp
  blob: d2680c06cd3265fb99ee9a7aebaaacbebc4b6c15
  lines: 18-36
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/deploymentinfo.cpp#L18-L36
- pin: PIN-R4-net-node
  path: src/consensus/params.h
  blob: 2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a
  lines: 26-38
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/consensus/params.h#L26-L38
links:
- type: about
  target: COD-net-node-p2mr-buried-deployment
- type: cites
  target: GRV-046784
- type: cites
  target: FND-198474
- type: cites
  target: GRV-175818
- type: cites
  target: FND-168082
- type: cites
  target: FND-270849
- type: cites
  target: GRV-175576
- type: cites
  target: FND-191051
---

# CChainParams::ApplyDeploymentOptions omits the ValidDeployment assert siblings make

## What the text says

The kernel chain-parameter header (src/kernel/chainparams.h, lines 139-144) defines DeploymentOptions::activation_heights as a map from BuriedDeployment to an activation height, and the public chain constructors pass those options to CChainParams::ApplyDeploymentOptions. That function (src/kernel/chainparams.cpp, lines 78-104) loops over the map and switches on the key through the six named BuriedDeployment enumerators, with no default label and no assertion. Sibling code asserts the predicate first: DeploymentName (src/deploymentinfo.cpp, line 20), which switches over the same enum, begins with assert(ValidDeployment(dep)), and ValidDeployment (src/consensus/params.h, line 38) accepts only values at or below DEPLOYMENT_P2MR.

## The issue

This is about the node software, not the signature scheme itself. CChainParams::ApplyDeploymentOptions omits the ValidDeployment assertion that DeploymentName makes for the same enum type. A kernel caller that supplies an activation_heights entry keyed by a BuriedDeployment cast from an integer outside the six named enumerators matches no case and returns with the height ignored, while the same value aborts in DeploymentName. Callers in the tree pass only valid enumerators today; the public option structs and constructors accept any key.

## Does it matter

A C++ user of the public kernel chain-parameter options can believe an activation height took effect while ApplyDeploymentOptions silently drops it, and the interface reports the same precondition inconsistently across sibling helpers. No in-tree caller passes an invalid key and the C API does not expose these options, so no current consensus behaviour changes.

## What would fix it

Add assert(ValidDeployment(dep)) before the switch in CChainParams::ApplyDeploymentOptions (src/kernel/chainparams.cpp, lines 83-103), matching DeploymentName and the deployment-status helpers, so an out-of-range key aborts in assertion-enabled builds instead of being ignored.

## Words I introduce

assertion-enabled build: a build in which the assert macro is active, as the node's build is (the node rejects NDEBUG).

# Working notes for LSE-318074 (TASK-981413, baseline R4)

## Question
Does CChainParams::ApplyDeploymentOptions at PIN-R4-net-node
(shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a) silently
ignore an activation_heights entry whose BuriedDeployment key is cast from an
integer outside the six named enumerators rather than rejecting it?

## Answer
Yes, the entry is silently ignored. The behavior is a missing interface check:
ApplyDeploymentOptions omits the assert(ValidDeployment(dep)) that sibling
DeploymentName (and the deployment-status helpers) make. Finding, impl-bug,
low severity.

## Pinned text checked
All blobs recomputed with git blob hashing in check_apply_options.py:

- src/kernel/chainparams.cpp blob 485b51301810b5da4cb362e265fe582821df3d91
  - lines 78-104: `void CChainParams::ApplyDeploymentOptions(const DeploymentOptions& opts)`
    loops `for (const auto& [dep, height] : opts.activation_heights)` at line 83,
    switches at line 84 over exactly six cases (SEGWIT, HEIGHTINCB, DERSIG, CLTV,
    CSV, P2MR) at lines 85-102, no default, no assert, no ValidDeployment call,
    void return.
  - lines 147, 277, 384, 535, 637: each chain constructor calls ApplyDeploymentOptions.
- src/kernel/chainparams.h blob 24bb3c4ec82831d50fa5b907d42c1a1469ae45f8
  - lines 139-144: DeploymentOptions::activation_heights is
    std::unordered_map<Consensus::BuriedDeployment, int>.
  - lines 166-183: public MainNetOptions/TestNetOptions/RegTestOptions/SigNetOptions
    carry DeploymentOptions dep_opts and public static constructors take them.
- src/deploymentinfo.cpp blob d2680c06cd3265fb99ee9a7aebaaacbebc4b6c15
  - lines 18-36: DeploymentName asserts ValidDeployment(dep) at line 20 before
    its switch over the same enum and has no default.
- src/consensus/params.h blob 2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a
  - lines 26-38: BuriedDeployment : int16_t, six enumerators from INT16_MIN
    (-32768 = DEPLOYMENT_HEIGHTINCB) through DEPLOYMENT_P2MR (-32763);
    ValidDeployment(dep) is dep <= DEPLOYMENT_P2MR, true for exactly -32768..-32763
    and false for -32762..32767.
  - lines 153-171: DeploymentHeight switch also has no assert and falls through
    to INT_MAX; not the subject of this finding.

Same-commit non-pinned corroboration (not in sources.txt, not pins):
src/deploymentstatus.h blob 921c7c1877353840e03b8e84e96640b689c85942 asserts
Consensus::ValidDeployment(dep) at lines 16, 29 and 42 in the buried deployment
status helpers before calling DeploymentHeight.

## Consequence and scope
A programmatic C++ caller using the public kernel options structs can insert a
cast BuriedDeployment value (e.g. static_cast<Consensus::BuriedDeployment>(-32762)
or 0) into activation_heights. ApplyDeploymentOptions matches no case and
returns with the height silently dropped, while the same value aborts at
DeploymentName's assert in assertion-enabled builds. In-tree callers
(-testactivationheight via HandleDeploymentArgs/GetBuriedDeployment) supply only
valid enumerators, and the libbitcoinkernel C API does not set dep_opts
(GRV-045398). Assertions stay on in node builds: util/check.h rejects NDEBUG and
CMake strips -DNDEBUG (GRV-175818). No current consensus behavior changes.

## Prior work and relation
- GRV-046784 (PIN-R4-net-node d8b78453, subject COD-net-node-p2mr-deployment-options)
  directly answered "yes, silently ignored" and concluded "No defect in literal
  behavior; callers should validate keys if they want loud failure." This record
  differs by reporting the missing ValidDeployment assertion as the interface
  validation defect that sibling DeploymentName makes, per the review rule that
  a helper omitting a check its siblings make is a defect even when callers
  enforce it today.
- FND-198474 reports the same missing assert in ApplyDeploymentOptions at
  bitcoin-hashstone/bitcoin hashstone-rest b469e9c9 for DEPLOYMENT_HASHSTONE
  (target COD-hashstone-pr7-policy-deployment). Different repository, commit,
  enumerator and target; this finding establishes it at PIN-R4-net-node d8b78453
  for DEPLOYMENT_P2MR.
- GRV-175818 ("No NDEBUG node build exists...") is on the same target and
  confirms assertions stay on; it checks DeploymentName and DeploymentHeight from
  an NDEBUG premise and does not examine ApplyDeploymentOptions.
- FND-168082 is on the same target and examines duplicate activation height
  precedence through HandleDeploymentArgs; it does not examine out-of-range
  enum keys or ApplyDeploymentOptions' missing assertion.
- FND-270849 is on the same target and records the absent unit test that parses
  p2mr@N or checks unknown-name/height rejection; this check is about the
  shipped missing assertion, not test coverage.
- GRV-175576 is on the same target and censuses the three BuriedDeployment
  switches; it notes ApplyDeploymentOptions "takes no ValidDeployment assert"
  but attributes ownership to FND-191051, whose claim is actually about
  DeploymentHeight. That attribution slip is not filed as a finding here (per
  the rule against filing other records' wording/ citation mistakes); mention
  only for whoever reviews GRV-175576.

## Commands run
`python3 check_apply_options.py` in the work folder. It recomputes the five
blob hashes, extracts the six cases, verifies absence of default/assert/
ValidDeployment/return in ApplyDeploymentOptions lines 78-104, verifies
DeploymentName's assert line, checks ValidDeployment's truth set over all 32768
int16 values, checks the map type, public constructors, and all in-file call
sites. No compiler or node build was used; the question is about C++ source
control flow and an assertion, not compiled constant-time behavior.

## What held / where verification stopped
Static source inspection plus script arithmetic. No full node was built and no
runtime test was run; the C++ semantics of static_cast on the fixed int16_t enum
and the absence of the assertion are established from the pinned source and the
enum range. The C++ public API reachability is established from the public
nested option structs and constructors in src/kernel/chainparams.h; the C API
does not expose them.


## Script check_apply_options.py

```python
#!/usr/bin/env python3
"""Re-check the pinned text for LSE-318074 (TASK-981413) at PIN-R4-net-node."""
import hashlib, pathlib, re, sys
P = pathlib.Path("pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a")
EXPECT = {
    "src/kernel/chainparams.cpp": "485b51301810b5da4cb362e265fe582821df3d91",
    "src/kernel/chainparams.h":   "24bb3c4ec82831d50fa5b907d42c1a1469ae45f8",
    "src/consensus/params.h":     "2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a",
    "src/deploymentinfo.cpp":     "d2680c06cd3265fb99ee9a7aebaaacbebc4b6c15",
    "src/deploymentstatus.h":     "921c7c1877353840e03b8e84e96640b689c85942",
}
def blob_sha(path):
    data = path.read_bytes()
    h = hashlib.sha1()
    h.update(b"blob %d\0" % len(data))
    h.update(data)
    return h.hexdigest()
for rel, want in EXPECT.items():
    got = blob_sha(P / rel)
    assert got == want, (rel, got, want)
print("blobs ok:", len(EXPECT))

def lines(rel, a, b):
    return (P / rel).read_text().splitlines()[a-1:b]

kcp = lines("src/kernel/chainparams.cpp", 78, 104)
assert kcp[0].startswith("void CChainParams::ApplyDeploymentOptions")
body = "\n".join(kcp)
assert "assert" not in body and "ValidDeployment" not in body and "default:" not in body
cases = re.findall(r"case Consensus::BuriedDeployment::(DEPLOYMENT_\w+):", body)
print("ApplyDeploymentOptions cases:", cases)
assert cases == ["DEPLOYMENT_SEGWIT","DEPLOYMENT_HEIGHTINCB","DEPLOYMENT_DERSIG","DEPLOYMENT_CLTV","DEPLOYMENT_CSV","DEPLOYMENT_P2MR"]
assert "return" not in body  # void function, no rejection path
print("ApplyDeploymentOptions: 6 cases, no default, no assert/ValidDeployment, no return/rejection")

di = lines("src/deploymentinfo.cpp", 18, 36)
assert "assert(ValidDeployment(dep));" in di[2] and "switch (dep)" in di[3]
print("DeploymentName assert line 20:", di[2].strip())
ds = lines("src/deploymentstatus.h", 14, 44)
asserts = [(14+i, l.strip()) for i,l in enumerate(ds) if "assert(Consensus::ValidDeployment(dep))" in l]
print("deploymentstatus.h asserts:", asserts)
assert [n for n,_ in asserts] == [16,22,29,35,42]

# Enum range and ValidDeployment: BuriedDeployment : int16_t, six enumerators from INT16_MIN
# DEPLOYMENT_HEIGHTINCB = -32768, P2MR = -32763. ValidDeployment(dep) == dep <= P2MR.
p2mr = -32763
valid = [v for v in range(-32768, 32768) if v <= p2mr]
print("ValidDeployment true for exactly", len(valid), "int16 values:", valid[0], "..", valid[-1])
assert valid == list(range(-32768, -32762))
# Out-of-range cast key examples within int16_t:
for v in (-32762, -1, 0, 42, 32767):
    assert not (v <= p2mr)
print("Out-of-range keys within int16_t (e.g. -32762, 0, 42) all fail ValidDeployment; cast is defined for int16_t")

# activation_heights map type
kh = lines("src/kernel/chainparams.h", 139, 144)
assert "std::unordered_map<Consensus::BuriedDeployment, int> activation_heights{};" in "\n".join(kh)
print("DeploymentOptions activation_heights:", kh[2].strip())

# public constructors take options
kh2 = "\n".join(lines("src/kernel/chainparams.h", 166, 183))
assert "static std::unique_ptr<const CChainParams> Main(const MainNetOptions& options);" in kh2
print("public MainNetOptions/Main constructor takes DeploymentOptions")

# call sites: all constructors call ApplyDeploymentOptions
calls = [(i+1, l.strip()) for i,l in enumerate((P/"src/kernel/chainparams.cpp").read_text().splitlines()) if "ApplyDeploymentOptions(" in l]
print("ApplyDeploymentOptions references in kernel/chainparams.cpp:", calls)
```
