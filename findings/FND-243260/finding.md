---
id: "FND-243260"
type: "finding"
title: "No rust-miniscript-dev test calls find_derivation_index_for_spk on a non-derivable descriptor, mr() included"
summary: "find_derivation_index_for_spk documents that a non-derivable descriptor is checked once and returned on a match (mod.rs L845-851, L858). Its one test (L1940-1961) uses a wildcard tr(); git grep finds no other call, so that path, which every mr() takes, is untested."
authors: [83616987]
agent:
  tool: "claude-code"
  model: "claude"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - tool: "claude-code"
      model: "claude"
      role: "analysis and draft (Claude Code subagent)"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-969636"
lease: "LSE-282461"
pins:
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "258589b54074038be4c67f9edf8e6d81bf2ef988"
    lines: "845-868"
    symbol: "Descriptor::find_derivation_index_for_spk: doc comment on non-derivable descriptors (849-851); range replaced by 0..1 without a wildcard (858); Ok(None) after the loop (867)"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mod.rs#L845-L868"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "258589b54074038be4c67f9edf8e6d81bf2ef988"
    lines: "1940-1961"
    symbol: "test_find_derivation_index_for_spk: one tr() descriptor whose key ends in /* (1942); calls with 0..1, 0..2 and 0..10 (1952, 1954, 1958)"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mod.rs#L1940-L1961"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "258589b54074038be4c67f9edf8e6d81bf2ef988"
    lines: "655-661"
    symbol: "Descriptor::has_wildcard: for_any_key of the key's has_wildcard (661)"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mod.rs#L655-L661"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "0c4f5d64599007ab1430218d594e7534c4b8be5a"
    lines: "1142-1145"
    symbol: "ForEachKey for Mr: 'No key of the descriptor is a Pk'; returns true without calling the predicate"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mr.rs#L1142-L1145"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "0c4f5d64599007ab1430218d594e7534c4b8be5a"
    lines: "59-60"
    symbol: "module notes: an mr() descriptor has no wildcard and describes exactly one script"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mr.rs#L59-L60"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "0c4f5d64599007ab1430218d594e7534c4b8be5a"
    lines: "966-979"
    symbol: "Mr::witness_program, Mr::script_pubkey (no network), Mr::address (takes the network)"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mr.rs#L966-L979"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "0c4f5d64599007ab1430218d594e7534c4b8be5a"
    lines: "1042-1049"
    symbol: "Mr::translate_pk: returns Ok with a clone of the tree; there is nothing to translate"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mr.rs#L1042-L1049"
links:
  - type: "about"
    target: "COD-net-miniscript-descriptor-mr-variant"
  - type: "cites"
    target: "FND-147346"
    note: "Accepted informational precedent in the same repository: no test exercises parse_tr_tree's internal key args guard on tr(), and deleting both guards leaves all tests green."
  - type: "cites"
    target: "FND-147351"
    note: "Accepted informational precedent in the same repository: no test exercises update_input_with_descriptor's witness vs non-witness UtxoCheck guard; the nearby test hits the txid check instead."
  - type: "cites"
    target: "FND-020902"
    note: "Accepted informational precedent on mr(): no test parses an mr() brace node with one or three children, so deleting MrTree::from_tree's two-argument check keeps all tests green."
  - type: "cites"
    target: "FND-152394"
    note: "Accepted informational precedent on mr(), found by duplicate_check: no rust-miniscript-dev test calls Mr::lift or Descriptor::Mr::lift, and returning Policy::Unsatisfiable or Err at L1138 still passes all tests."
  - type: "cites"
    target: "GRV-151132"
    note: "Null result: on mr() the function replaces any caller range with 0..1 and returns Ok(Some((0, concrete))) on a match, for 5..5 or 10..20 too. It describes the behaviour; it does not say whether a test covers it."
  - type: "cites"
    target: "GRV-106082"
    note: "Null result: on mr() the function checks index 0 only and returns Ok(Some((0, descriptor))) for its own scriptPubKey and Ok(None) otherwise, never an error. It does not address test coverage."
  - type: "cites"
    target: "GRV-087423"
    note: "Null result: the function returns Some((0, concrete)) on mr() for range 5..10, by the design documented at mod.rs L849-851. It does not address test coverage."
  - type: "cites"
    target: "GRV-115054"
    note: "Null result on another mr() test gap: no test builds an Mr via Mr::new or MrTree::combine or reaches MR_MAX_DEPTH or MR_MAX_KEYS, and a stricter sanity_check is tested only on two parsed descriptors."
  - type: "cites"
    target: "GRV-121733"
    note: "Null result on another mr() test gap: no test calls Descriptor::satisfy on an mr() descriptor; the empty scriptSig is asserted one level below, at Mr::get_satisfaction (mr.rs L1318). It called this a test gap rather than a defect."
  - type: "cites"
    target: "GRV-011377"
    note: "Null result (R1) on this path: a matching fixed mr() descriptor returns index zero even for 7..10 or 0..0; the scanner test at mod.rs L1939-1961 uses a ranged taproot descriptor. It proposed a check with a match and a miss across 0..0, 0..1 and 7..10, and identified no defect."
finding_type: "vector-gap"
claim: "In shrincsnet/rust-miniscript-dev at 5365f5e1, the doc comment of Descriptor::find_derivation_index_for_spk (src/descriptor/mod.rs L845-851) states that a non-derivable descriptor is simply checked against the script pubkey and returned on a match, the index being meaningless; L858 does this by replacing the caller's range with 0..1 when has_wildcard() is false. Every mr() descriptor takes that path: Mr::for_each_key returns true (mr.rs L1142-1145), so has_wildcard (mod.rs L661) is false. A whole-tree git grep for the function name at the pin (src, tests, bitcoind-tests, examples, fuzz, embedded) finds the definition and one test, test_find_derivation_index_for_spk (L1940-1961), whose three calls all use a tr() descriptor with a wildcard key (L1942). No pinned test calls the function on a non-derivable descriptor, mr() or other, and bdk-dev at the R4 wallet pin has no call to it. So the documented behaviour, including that an empty range such as 0..0 still returns Ok(Some((0, d))) on a match, has no test; in a model of the function, a variant of L858 that keeps the caller's range passes all three existing assertions (inferred; no mutant was compiled)."
targets: ["COD-net-miniscript-descriptor-mr-variant"]
claimed_severity: "informational"
severity_argument: "Informational, the lowest tier: a test-coverage defect only (policy/severity.yaml, informational: a concrete, actionable test-coverage defect in a pinned baseline implementation that can leave a specified requirement untested; here the requirement is the doc comment at L845-851). The pinned code does what its doc comment says, so no output is wrong; the function and its test are inherited unchanged from the merge base 8f54b5e3, and no pinned caller in this repository or in bdk-dev calls it. The accepted precedents FND-147346 and FND-147351 are untested-guard gaps in the same repository on code also present at the merge base 8f54b5e3, and FND-020902 one on the fork's mr() code; each was ruled informational."
assumptions:
  - "The doc comment at mod.rs L849-851 is the stated rule for non-derivable descriptors; an empty range is a range the function accepts (its type is Range<u32>, L856)."
  - "Tests outside the pinned tree (other branches, CI jobs, downstream crates such as bdk_chain) were not searched; the claim is about the pinned trees named."
evidence: "Read at 5365f5e14b8cd98ed564e226441faf93ed03565c: src/descriptor/mod.rs L845-868 (function and doc), L655-661 (has_wildcard), L720-726 (derived_descriptor), L668-686 (at_derivation_index), L957-982 (derived_descriptor of the definite descriptor), L635 and L650 (Mr arms of translate_pk and for_each_key), L426-437 (script_pubkey, Mr arm L435), L1940-1961 (the test); src/descriptor/mr.rs L55-62 (module notes), L966-979 (witness_program, script_pubkey, address), L1042-1049 (Mr::translate_pk), L1142-1145 (ForEachKey for Mr). Searches: git grep -n find_derivation_index_for_spk over the whole tree at the pin (5 hits, all in src/descriptor/mod.rs: L852, L1940, L1952, L1954, L1958); the same grep at the merge base 8f54b5e3 (5 hits; the doc, function and test are line-for-line identical); git grep -n find_derivation_index_for_spk at bdk-dev 88a2202a (PIN-R4-net-wallet), 0 hits. The script under Reproduction script prints all of this from git and models the function and a variant without the 0..1 substitution. Nothing pinned was built or run."
finder_confidence: 0.75
prior_art: "MCP search (fixed query set: the function name with mr, range and empty range; the target node; Mr translate_pk; Mr for_each_key has_wildcard; Mr script_pubkey address network) and duplicate_check found null results that describe the behaviour (GRV-151132, GRV-106082, GRV-087423 and others) and none that files it as a finding; GRV-011377 (null result, R1) noted that the one test uses a ranged tr() and proposed a fixed-mr() test with 0..0, 0..1 and 7..10, but identified no defect. An extra search, 'no test find_derivation_index_for_spk non-wildcard descriptor', returned test-gap findings on other functions (FND-147346, FND-147351 and others) and none on this one. duplicate_check on this finding's title and claim: duplicate false; nearest FND-152394 (no test calls Mr::lift, another function), GRV-087423, GRV-126401 and other records on the behaviour. Accepted informational precedents in this repository: FND-147346, FND-147351, FND-020902, FND-152394. Test-gap null results on other mr() paths: GRV-115054, GRV-121733; on this path: GRV-011377."
follow_ups: []
---

# No rust-miniscript-dev test calls find_derivation_index_for_spk on a non-derivable descriptor, mr() included

## What the text says

The documentation of find_derivation_index_for_spk in the rust-miniscript fork (src/descriptor/mod.rs, lines 845-851) says: "If the descriptor is non-derivable then it will simply check the script pubkey against the descriptor and return it if it matches (in this case the index returned will be meaningless)." For such a descriptor, line 858 tries index 0 alone, whatever range is passed.

## The issue

This is about the rust-miniscript fork that adds mr() descriptors, not about SHRINCS itself. Its one test (lines 1940-1961) uses a tr() descriptor whose key ends in a wildcard. No test in the repository calls the function on a non-derivable descriptor, so the documented case, that a match is returned even for an empty range or a range without 0, is never checked. Every mr() descriptor is non-derivable: mr.rs lines 59-60 say it "has no wildcard".

## Does it matter

Only as test coverage: the code does what its documentation says, so no output is wrong today. But if line 858 were changed to use the caller's range for every descriptor, the existing test would still pass (inferred from a model of the function), and a caller looking up an mr() output with an empty range would get nothing back, against the documentation.

## What would fix it

Add a test that calls the function on a non-derivable descriptor, such as an mr() descriptor or a wpkh() with a fixed key, with the ranges 0..0, 0..1 and 5..9. Each should return index 0 and the descriptor on a match, and nothing otherwise.

## Words I introduce

- **Fixed key:** a key with no wildcard and no derivation step left, so the descriptor describes one script; the documentation calls such a descriptor non-derivable.
- **Model of the function:** my own short program that copies the function's control flow, used instead of building the library.

## Technical details

All lines are in `shrincsnet/rust-miniscript-dev` at `5365f5e14b8cd98ed564e226441faf93ed03565c` (`PIN-R4-net-miniscript`). Results marked "script" are printed by the script under "Reproduction script" (full output there).

### The stated rule

- `src/descriptor/mod.rs` L845-851: the doc comment of `Descriptor::find_derivation_index_for_spk`. For a non-derivable descriptor it checks the script pubkey and returns the descriptor on a match; "in this case the index returned will be meaningless".
- L858: `let range = if self.has_wildcard() { range } else { 0..1 };`. The loop (L860-865) derives each index and returns `Ok(Some((i, concrete)))` on the first match; `Ok(None)` follows the loop (L867).

### Every mr() descriptor takes that path

- `Mr::for_each_key` returns `true` without calling its predicate, with the comment "No key of the descriptor is a `Pk`" (mr.rs L1142-1145; script).
- `has_wildcard` is `for_any_key` of the key's own `has_wildcard` (mod.rs L661; script); `Descriptor::for_each_key` sends Mr to `Mr::for_each_key` (mod.rs L650); and `for_any_key` is the negation of `for_each_key` on the negated predicate (`src/lib.rs` L414-419, blob `6f621860`, a file the pin record does not list), so it is false for a `Descriptor::Mr`, as GRV-087423 and GRV-106082 also found.
- The module notes say that none of these keys can be derived from an extended public key, "so an `mr()` descriptor has no wildcard: it describes exactly one script" (mr.rs L59-60).

### The one test, and the searches

- `git grep -n find_derivation_index_for_spk 5365f5e1` over the whole tree (src, tests, bitcoind-tests, examples, fuzz, embedded) gives 5 hits, all in `src/descriptor/mod.rs`: the definition (L852), the test function `test_find_derivation_index_for_spk` (L1940) and its three calls (L1952, L1954, L1958). There is no other caller, test or non-test (script).
- The test builds one descriptor, a `tr()` whose key ends in `/0/*` (L1942), and passes the ranges 0..1, 0..2 and 0..10 (script). With a wildcard, L858 keeps the caller's range, so the test never reaches the `0..1` branch.
- `git grep -n find_derivation_index_for_spk 88a2202a` in `shrincsnet/bdk-dev` (`PIN-R4-net-wallet`): 0 hits (script). Its dependencies were not searched.
- At the merge base `8f54b5e3` named in the pin record, the doc comment, the function and the test are line-for-line the same as at the pin (script). The gap is inherited from upstream, and the fork's mr() variant adds a descriptor kind that always takes the untested branch.

### What a variant of L858 would do (model)

The script models the function (my own code, not pinned code) and a variant that keeps the caller's range for every descriptor:

| Call | Pinned L858 | Variant | Caught by |
|---|---|---|---|
| existing test, wildcard, 0..1 | `None` | `None` | neither |
| existing test, wildcard, 0..2 | `Some(1)` | `Some(1)` | neither |
| existing test, wildcard, 0..10 | `Some(1)` | `Some(1)` | neither |
| proposed, non-derivable, 0..0, match | `Some(0)` | `None` | proposed test |
| proposed, non-derivable, 0..1, match | `Some(0)` | `Some(0)` | neither |
| proposed, non-derivable, 5..9, match | `Some(0)` | `Some(5)` | proposed test |
| proposed, non-derivable, any of the three, no match | `None` | `None` | neither |

So the existing assertions cannot tell the variant from the pinned line (inferred from the model; no mutant was compiled), and the proposed test's 0..0 and 5..9 calls can. Only the 0..0 result goes against the doc comment: for 5..9 the variant still returns the descriptor, at index 5, and the doc calls the index meaningless. The 5..9 assertion pins the index 0 that L858 returns today.

### The task's question, answered

The question asked whether, for an mr() descriptor, a range containing 0 returns `Some((0, descriptor))` while an empty range returns `Ok(None)`, for every supported Network.

- A range containing 0 returns `Ok(Some((0, concrete)))` when the script pubkey passed in is the descriptor's own, and `Ok(None)` otherwise.
- An empty range does not return `Ok(None)` on a match: 0..0, like any other range, is replaced by 0..1 (L858), so a match gives `Ok(Some((0, concrete)))`. This is the case the question had wrong, and the case no test covers.
- Index 0 cannot fail for mr(): `derived_descriptor` (mod.rs L720-726) calls `at_derivation_index` (L668-686, `translate_pk` at L684), then `derived_descriptor` (L957-982, `translate_pk` at L977); `Descriptor::translate_pk` sends Mr to `Mr::translate_pk` (L635), and `Mr::translate_pk` returns `Ok` with a clone of the tree (mr.rs L1042-1049). The concrete descriptor is over `bitcoin::PublicKey`, with the same tree.
- No Network enters: the function has no network parameter and its body names none (script: 0 occurrences). `Descriptor::script_pubkey` sends mr() to `Mr::script_pubkey` (mod.rs L435), which takes no network; only `Mr::address` takes one (mr.rs L976-979). So the answer is the same on every network.

### Severity

Informational, the lowest tier: a test-coverage defect, with no wrong output. The function and the test are inherited unchanged from upstream, and no pinned caller in this repository or in bdk-dev calls the function. The precedents below are untested-guard gaps in the same repository, all accepted at informational.

### Relation to earlier records

- **Precedents (accepted, informational).** FND-147346: no rust-miniscript-dev test exercises `parse_tr_tree`'s internal key args guard on `tr()`; deleting both guards leaves all tests green. FND-147351: no test exercises `update_input_with_descriptor`'s witness vs non-witness `UtxoCheck` guard; the nearby test hits the txid check instead. FND-020902: no test parses an mr() brace node with one or three children, so deleting `MrTree::from_tree`'s two-argument check keeps all tests green. Each is accepted, at informational. FND-152394, the nearest record that duplicate_check returned, is a fourth: no test calls `Mr::lift` or `Descriptor::Mr::lift`, and returning `Policy::Unsatisfiable` or `Err` at L1138 still passes all tests; it is about another function. This finding is the same kind: a stated rule, one branch of which no test reaches.
- **Null results on the behaviour.** GRV-151132 found that on mr() the function replaces any caller range with 0..1 and returns `Ok(Some((0, concrete)))` on a match, for 5..5 or 10..20 too. GRV-106082 found that it checks index 0 only, returns `Ok(Some((0, descriptor)))` for its own scriptPubKey and `Ok(None)` otherwise, never an error. GRV-087423 found `Some((0, concrete))` for 5..10, by the design documented at L849-851. This finding agrees with all three on the behaviour; none of them says whether a test covers it.
- **Test gaps recorded as null results.** GRV-011377 (R1) is on this very path: it found that a matching fixed mr() descriptor returns index zero even for `7..10` or `0..0`, noted that the scanner test at L1939-1961 uses a ranged taproot descriptor, proposed a check with a match and a miss across `0..0`, `0..1` and `7..10`, and identified no defect. GRV-115054 found that no test builds an `Mr` through `Mr::new` or `MrTree::combine` or reaches `MR_MAX_DEPTH` or `MR_MAX_KEYS`, and answered its question "No" as a null result. GRV-121733 found that no test calls `Descriptor::satisfy` on an mr() descriptor and called it "a test gap rather than a defect". How this differs: GRV-115054 asked whether a stricter `sanity_check`, which does not exist, would be caught, and its depth and key-count checks do run in the suite, on small inputs; GRV-121733's empty scriptSig is asserted one level below, at `Mr::get_satisfaction` (mr.rs L1318). Here no test at any level reaches the branch, and the rule it would check is stated in the function's own doc comment. GRV-011377 and GRV-121733 show that some contributors record a test gap as a null result; the accepted findings above show that reviewers accept one as an informational finding. This is still filed as a finding although GRV-011377 covers the same path: a null result does not stand in for a finding (another contributor can overturn it into one), GRV-011377 answered a different question and filed no defect, and the requirement is stated in the function's own doc comment and still has no test at the pin.

### The strongest case against this finding

The branch is one line, inherited from upstream, documented, and correct today; a reviewer could call a missing test for it trivial, as when GRV-121733 (a nearby gap) and GRV-011377 (this very gap) were recorded as null results. The answer is that this is the exact behaviour the task's question got wrong (it expected `Ok(None)` for an empty range), that every mr() descriptor depends on it, and that the accepted precedents above are gaps of the same kind: one branch of a stated check that no test reaches.

### Limits

- Nothing pinned was built or run. The claim that a variant of L858 passes the existing test is inferred from my model of the function, not from a compiled mutant.
- The search covers the whole tree of rust-miniscript-dev at the pin and at the merge base, and the bdk-dev tree at `88a2202a`. Other branches, CI jobs and crates that bdk-dev depends on were not searched.
- The model tries the ranges 0..0, 0..1, 0..2, 0..10 and 5..9. That every range behaves the same for a non-derivable descriptor follows from L858 not reading the range, not from running more ranges.
- Which Network values exist is defined by the rust-bitcoin dependency, which was not read; the answer does not depend on it, because the function uses no network.

## Subagent verification

A claude subagent researched and drafted this record, a second claude subagent checked every statement against the pin and its corrections are applied, and the operator checked the key line citations against the pin.

## Reproduction script

Run as `python3 -I spk_test_gap.py <rust-miniscript-dev git dir> <bdk-dev git dir>`. Python standard library only; it reads the pinned trees with `git show` and `git grep` and runs no pinned code.

```python
#!/usr/bin/env python3
"""Test coverage of the non-wildcard path of Descriptor::find_derivation_index_for_spk
(rust-miniscript-dev 5365f5e1). Own stdlib script: it reads pinned files with git show and git grep,
prints line numbers and booleans, and models the function's control flow. Nothing pinned is built or run.

Usage: python3 -I spk_test_gap.py <rust-miniscript-dev git dir> <bdk-dev git dir>
"""
import re
import subprocess
import sys

PIN = "5365f5e14b8cd98ed564e226441faf93ed03565c"   # PIN-R4-net-miniscript
BASE = "8f54b5e3fb7129ed9fbed53f1cb9e6e62ea4c151"  # merge base named in the pin record
WALLET = "88a2202a87c4cce92db474c5c0c4997ada2d4cab"  # PIN-R4-net-wallet (bdk-dev)
FN = "find_derivation_index_for_spk"
MS, BDK = sys.argv[1], sys.argv[2]


def git(repo, *args):
    r = subprocess.run(["git", "-C", repo] + list(args), capture_output=True, text=True)
    return r.stdout


def show(repo, rev, path):
    return git(repo, "show", "%s:%s" % (rev, path)).split("\n")


def span(lines, start_rx, end_rx):
    a = next(i for i, l in enumerate(lines) if re.search(start_rx, l))
    b = next(i for i in range(a, len(lines)) if re.search(end_rx, lines[i]))
    return a, b


print("== 1. whole-tree git grep -n %s at %s" % (FN, PIN[:8]))
hits = [h for h in git(MS, "grep", "-n", FN, PIN).split("\n") if h]
for h in hits:
    print("  " + h.split(":", 1)[1])
mod = show(MS, PIN, "src/descriptor/mod.rs")
ta, tb = span(mod, r"fn test_%s\(" % FN, r"^    \}$")
print("  hits: %d; files: %s" % (len(hits), sorted({h.split(":")[1] for h in hits})))
calls = [int(h.split(":")[2]) for h in hits if " fn " not in h]
print("  definitions: %s" % ["L" + h.split(":")[2] for h in hits if " fn " in h])
print("  calls inside test_%s (L%d-%d): %d of %d"
      % (FN, ta + 1, tb + 1, sum(ta + 1 <= c <= tb + 1 for c in calls), len(calls)))
desc = [(i + 1, l) for i, l in enumerate(mod[ta:tb + 1], ta) if "Descriptor::from_str(\"" in l]
for n, l in desc:
    print("  L%d descriptor built: kind %s, key ends in /* (a wildcard): %s"
          % (n, re.search(r'"(\w+)\(', l).group(1), l.rstrip().endswith('/*)").unwrap();')))
uses = sorted({re.search(r"(\w+)\.%s" % FN, mod[c - 1]).group(1) for c in calls})
print("  receiver of every call: %s" % uses)
ranges = [re.search(r"(\d+\.\.\d+)\)", mod[c - 1]).group(1) for c in calls]
print("  ranges passed: %s" % ranges)

print("\n== 2. the function at %s (mod.rs)" % PIN[:8])
fa, fb = span(mod, r"pub fn %s<" % FN, r"^    \}$")
da = fa
while mod[da - 1].strip().startswith("///"):
    da -= 1
doc = " ".join(l.strip()[3:].strip() for l in mod[da:fa])
print("  doc comment L%d-%d; function L%d-%d" % (da + 1, fa, fa + 1, fb + 1))
print("  doc says a non-derivable descriptor is checked and returned on a match, index meaningless: %s"
      % ("non-derivable" in doc and "return it if it matches" in doc and "meaningless" in doc))
rl = next(i for i in range(fa, fb) if "has_wildcard()" in mod[i])
print("  L%d: range kept only with a wildcard, else 0..1: %s"
      % (rl + 1, bool(re.search(r"if self\.has_wildcard\(\) \{ range \} else \{ 0\.\.1 \}", mod[rl]))))
print("  'Network' in the function: %d" % sum("Network" in l for l in mod[fa:fb + 1]))
hw = next(i for i, l in enumerate(mod) if "pub fn has_wildcard(&self)" in l)
print("  L%d has_wildcard = for_any_key(key.has_wildcard()): %s"
      % (hw + 1, "self.for_any_key(|key| key.has_wildcard())" in mod[hw]))
mr = show(MS, PIN, "src/descriptor/mr.rs")
ea, eb = span(mr, r"ForEachKey<Pk> for Mr<Pk>", r"^\}$")
print("  mr.rs L%d-%d Mr::for_each_key ignores _pred and returns true: %s"
      % (ea + 1, eb + 1, bool(re.search(r"_pred: F\) -> bool \{ true \}", "\n".join(mr[ea:eb + 1])))))

print("\n== 3. merge base %s" % BASE[:8])
bmod = show(MS, BASE, "src/descriptor/mod.rs")
bfa, bfb = span(bmod, r"pub fn %s<" % FN, r"^    \}$")
bda = bfa
while bmod[bda - 1].strip().startswith("///"):
    bda -= 1
bta, btb = span(bmod, r"fn test_%s\(" % FN, r"^    \}$")
print("  doc and function identical: %s" % (bmod[bda:bfb + 1] == mod[da:fb + 1]))
print("  test identical: %s" % (bmod[bta:btb + 1] == mod[ta:tb + 1]))
print("  base is an ancestor of the pin: %s" % (git(MS, "merge-base", PIN, BASE).strip() == BASE))
print("  grep hits at base: %d" % len([h for h in git(MS, "grep", "-n", FN, BASE).split("\n") if h]))

print("\n== 4. bdk-dev at %s: git grep -n %s" % (WALLET[:8], FN))
print("  commit present: %s; files in tree: %d"
      % (git(BDK, "cat-file", "-t", WALLET).strip() == "commit", len(git(BDK, "ls-tree", "-r", "--name-only", WALLET).split())))
print("  hits: %d" % len([h for h in git(BDK, "grep", "-n", FN, WALLET).split("\n") if h]))


print("\n== 5. model of the function (own code), and a variant without the 0..1 substitution")


def find(has_wildcard, spk_at, target, rng, keep_range):
    """spk_at(i) is the script at index i; keep_range models a changed L858."""
    r = rng if (has_wildcard or keep_range) else range(0, 1)
    for i in r:
        if spk_at(i) == target:
            return ("Some", i)
    return None


fixed = lambda i: "OP_2 <root>"           # descriptor without a wildcard: one script
wild = lambda i: "spk[%d]" % i             # wildcard descriptor: one script per index
print("  existing test (wildcard, script of index 1):")
for lo, hi in [(0, 1), (0, 2), (0, 10)]:
    a = find(True, wild, "spk[1]", range(lo, hi), False)
    b = find(True, wild, "spk[1]", range(lo, hi), True)
    print("    %d..%d  pinned %s  variant %s  same: %s" % (lo, hi, a, b, a == b))
print("  proposed test (no wildcard):")
for lo, hi in [(0, 0), (0, 1), (5, 9)]:
    for match in (True, False):
        t = "OP_2 <root>" if match else "other"
        a = find(False, fixed, t, range(lo, hi), False)
        b = find(False, fixed, t, range(lo, hi), True)
        print("    %d..%d match=%-5s  pinned %-12s variant %-12s differ: %s"
              % (lo, hi, match, a, b, a != b))
```

Output:

```text
== 1. whole-tree git grep -n find_derivation_index_for_spk at 5365f5e1
  src/descriptor/mod.rs:852:    pub fn find_derivation_index_for_spk<C: secp256k1::Verification>(
  src/descriptor/mod.rs:1940:    fn test_find_derivation_index_for_spk() {
  src/descriptor/mod.rs:1952:        assert_eq!(descriptor.find_derivation_index_for_spk(&secp, &script_at_0_1, 0..1), Ok(None));
  src/descriptor/mod.rs:1954:            descriptor.find_derivation_index_for_spk(&secp, &script_at_0_1, 0..2),
  src/descriptor/mod.rs:1958:            descriptor.find_derivation_index_for_spk(&secp, &script_at_0_1, 0..10),
  hits: 5; files: ['src/descriptor/mod.rs']
  definitions: ['L852', 'L1940']
  calls inside test_find_derivation_index_for_spk (L1940-1961): 3 of 3
  L1942 descriptor built: kind tr, key ends in /* (a wildcard): True
  receiver of every call: ['descriptor']
  ranges passed: ['0..1', '0..2', '0..10']

== 2. the function at 5365f5e1 (mod.rs)
  doc comment L845-851; function L852-868
  doc says a non-derivable descriptor is checked and returned on a match, index meaningless: True
  L858: range kept only with a wildcard, else 0..1: True
  'Network' in the function: 0
  L661 has_wildcard = for_any_key(key.has_wildcard()): True
  mr.rs L1142-1145 Mr::for_each_key ignores _pred and returns true: True

== 3. merge base 8f54b5e3
  doc and function identical: True
  test identical: True
  base is an ancestor of the pin: True
  grep hits at base: 5

== 4. bdk-dev at 88a2202a: git grep -n find_derivation_index_for_spk
  commit present: True; files in tree: 110
  hits: 0

== 5. model of the function (own code), and a variant without the 0..1 substitution
  existing test (wildcard, script of index 1):
    0..1  pinned None  variant None  same: True
    0..2  pinned ('Some', 1)  variant ('Some', 1)  same: True
    0..10  pinned ('Some', 1)  variant ('Some', 1)  same: True
  proposed test (no wildcard):
    0..0 match=True   pinned ('Some', 0)  variant None         differ: True
    0..0 match=False  pinned None         variant None         differ: False
    0..1 match=True   pinned ('Some', 0)  variant ('Some', 0)  differ: False
    0..1 match=False  pinned None         variant None         differ: False
    5..9 match=True   pinned ('Some', 0)  variant ('Some', 5)  differ: True
    5..9 match=False  pinned None         variant None         differ: False
```
