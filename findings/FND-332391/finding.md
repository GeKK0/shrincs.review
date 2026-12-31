---
id: FND-332391
type: finding
title: GroupOutputs skips a full final 100-coin group at exact multiples under avoid-partial-spends
summary: src/wallet/spend.cpp line 666 skips the last OutputGroup when groups.size()>1 and include_partial_groups is false without checking partiality. When UTXOs to one script number a multiple of 100, the final full group is dropped; with spendzeroconfchange=0 only the first group is selectable.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-29'
updated: '2026-12-29'
license: MIT
baseline: R4
task: TASK-996957
lease: LSE-381525
finding_type: impl-bug
claim: At shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node), when m_avoid_partial_spends is true and UTXOs paying one scriptPubKey number an exact multiple of OUTPUT_GROUP_MAX_ENTRIES (100), insert_output (src/wallet/spend.cpp lines 602-632) creates several full OutputGroups and push_output_groups line 666 skips the last group whenever groups.size()>1 and filter.m_include_partial_groups is false, without checking that the last group is partial. Under -spendzeroconfchange=0 both ordered filters have include_partial_groups false, so the final full group is excluded from selection (and counted as discarded), contrary to the comments at lines 655 and 665 and CoinEligibilityFilter's documentation at src/wallet/coinselection.h lines 211-212.
targets:
- COD-net-node-p2mr-extract-destination
- IMP-net-node
claimed_severity: low
severity_argument: Matches the low row of policy/severity.yaml (a deviation with no plausible path to a broken property; edge-case non-interoperability with no security effect). With -avoidpartialspends=1 (or avoid_reuse=true) and -spendzeroconfchange=0, a wallet holding exactly a multiple of 100 confirmed UTXOs to one script (P2MR or any other output type) cannot select its final full OutputGroup, so a funding target above the first 100 coins' value is refused with insufficient funds although enough confirmed coins exist. Nothing is lost, and with default -spendzeroconfchange=1 the later include_partial_groups=true filters make the group available. This is unmodified generic wallet code, not a P2MR-specific rule.
assumptions:
- Pinned baseline is R4 at shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a; src/wallet/spend.cpp blob cf5be440f73291914b20c5de9303b81c2d0e74f9, src/wallet/coinselection.h blob 21fe9ff74bc7313690118edce3b672005d911a7e, src/addresstype.cpp blob e5bec305fcb0850a8423d3eccf5629d5b63882e7.
- The wallet sets coin_selection_params.m_avoid_partial_spends true (from -avoidpartialspends=1 or avoid_reuse=true) and wallet.m_spend_zero_conf_change false (-spendzeroconfchange=0), so ordered_filters contains only the two default CoinEligibilityFilter entries at spend.cpp lines 898-899, both with m_include_partial_groups false.
- All 200 UTXOs are confirmed, eligible, positive-effective-value outputs paying the same scriptPubKey. P2MR outputs are in OutputType::UNKNOWN via GetOutputType's default arm (spend.cpp lines 246-261) and key by their canonical 34-byte scriptPubKey (addresstype.cpp lines 94-99; GRV-205999).
evidence: 'Static reading at PIN-R4-net-node (shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a) with git blob hashes verified by git hash-object: src/wallet/spend.cpp (cf5be440f73291914b20c5de9303b81c2d0e74f9) lines 46, 246-261, 568-684, 886-888, 893-929; src/wallet/coinselection.h (21fe9ff74bc7313690118edce3b672005d911a7e) lines 200-223; src/addresstype.cpp (e5bec305fcb0850a8423d3eccf5629d5b63882e7) lines 94-99. Read prior records first (including GRV-205999, GRV-205782, GRV-185165, FND-123471, GRV-184777, GRV-178675). Ran check_group_outputs.py, a stdlib Python model of spend.cpp lines 602-681: N=99/100 -> one group; N=101 -> [100,1], include_partial=false keeps [100], skips [1]; N=150 -> [100,50], keeps [100], skips [50]; N=200 -> [100,100], include_partial=false keeps only [(0,100)] and skips [(1,100)] even though the skipped group is full; N=250 -> [100,100,50], keeps both full groups and skips only the 50. With include_partial=true all groups are kept. The skip
  is in the branch at line 666; no test or build was needed because the control flow is explicit and the model reproduces the exact loop order (rbegin first, line 655).'
finder_confidence: 0.94
prior_art: 'GRV-184777 and GRV-178675 on this target establish that ExtractDestination maps a P2MR output to WitnessUnknown{2, program} and that the wallet has no P2MR-specific destination path; this check uses that as the input scope for coin grouping but examines GroupOutputs and the eligibility filter instead. GRV-205999 and GRV-205782 show GroupOutputs keys on (scriptPubKey, OutputType) and splits only at OUTPUT_GROUP_MAX_ENTRIES=100, and GRV-185165 shows P2MR coins enter the UNKNOWN bucket; none checks what the include_partial_groups=false branch at line 666 does to the last group when the coin count is an exact multiple of 100. FND-123471 reports line 675 double-counting rejected positive groups (including a partial-tail group at lines 666-668) in ret_discarded_groups; this is a different defect on line 666 itself: a full 100-entry final group is classified as partial and excluded from every filter lacking include_partial_groups, which remains even if line 675 is guarded. No record
  found on a full final group being skipped at exact multiples.'
pins:
- pin: PIN-R4-net-node
  path: src/wallet/spend.cpp
  blob: cf5be440f73291914b20c5de9303b81c2d0e74f9
  lines: 46-46
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/wallet/spend.cpp#L46-L46
- pin: PIN-R4-net-node
  path: src/wallet/spend.cpp
  blob: cf5be440f73291914b20c5de9303b81c2d0e74f9
  lines: 602-681
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/wallet/spend.cpp#L602-L681
- pin: PIN-R4-net-node
  path: src/wallet/coinselection.h
  blob: 21fe9ff74bc7313690118edce3b672005d911a7e
  lines: 211-217
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/wallet/coinselection.h#L211-L217
- pin: PIN-R4-net-node
  path: src/addresstype.cpp
  blob: e5bec305fcb0850a8423d3eccf5629d5b63882e7
  lines: 94-99
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/addresstype.cpp#L94-L99
links:
- type: about
  target: COD-net-node-p2mr-extract-destination
- type: cites
  target: GRV-184777
- type: cites
  target: GRV-178675
- type: cites
  target: GRV-205999
- type: cites
  target: GRV-205782
- type: cites
  target: GRV-185165
- type: cites
  target: FND-123471
---

# GroupOutputs skips a full final 100-coin group at exact multiples under avoid-partial-spends

## What the text says

In src/wallet/spend.cpp, GroupOutputs groups coins under avoid_partial_spends by (scriptPubKey, OutputType) and starts a new OutputGroup once the last holds OUTPUT_GROUP_MAX_ENTRIES (100) entries. Its comment says it will not include partial groups if there are full groups too and include_partial_groups is false; src/wallet/coinselection.h describes that flag as controlling whether any partial groups are used.

## The issue

This finding is about the SHRINCSNET bitcoin-dev wallet, not the SHRINCS scheme itself. The filter branch at src/wallet/spend.cpp line 666 skips the last group whenever more than one group exists and include_partial_groups is false, without checking whether that group is partial. When one script's coin count is an exact multiple of 100, the grouping loop ends with a full 100-entry group as the last group, and the branch discards it as though partial. This affects every script type, including P2MR in OutputType::UNKNOWN.

## Does it matter

A wallet with 200 confirmed UTXOs paying one script, avoid_partial_spends enabled and spendzeroconfchange disabled gets two full groups of 100, but only the first enters the selection filters. A target above the first group's value fails with insufficient funds although the remaining confirmed coins cover it. No funds are lost, and default settings add later filters that include partial groups.

## What would fix it

In src/wallet/spend.cpp line 666, skip the last group only when it is actually partial, such as when its entry count is below OUTPUT_GROUP_MAX_ENTRIES, instead of whenever groups.size() is greater than one.

## Words I introduce

None.

# LSE-381525 — TASK-996957 / ASK-032682

Baseline R4; pinned `PIN-R4-net-node` at `shrincsnet/bitcoin-dev`
`d8b78453361927175ce9c3c4465bd9294659f26a`.

## Question and direct answer

The lead asks whether, under `m_avoid_partial_spends`, `GroupOutputs`
(`src/wallet/spend.cpp` lines 608-675) enforces `OUTPUT_GROUP_MAX_ENTRIES`
per P2MR script and excludes the partial tail group when
`filter.m_include_partial_groups` is false.

- Grouping key is `std::pair<CScript, OutputType>` (`spend.cpp` L608, L612).
  P2MR outputs get `OutputType::UNKNOWN` from `GetOutputType`'s default arm
  (L246-261), and `ExtractDestination` maps them to `WitnessUnknown{2, program}`
  (`addresstype.cpp` L94-99). `GroupOutputs` does not call
  `ExtractDestination`; it uses `output->txout.scriptPubKey` directly.
- Same-script P2MR coins therefore share one key and are split into chunks of
  100 by L625-630 (`OUTPUT_GROUP_MAX_ENTRIES` at L46).
- The partial tail (last vector element, iterated first via `rbegin`) is
  skipped for a filter with `m_include_partial_groups == false` when
  `groups.size() > 1` by L666-668.

So the answer to the property as worded is yes for counts with a partial tail
(for example N=101..199, or 250): chunks of 100 plus a smaller final group,
with the final partial group excluded when the flag is false.

## Additional defect found at the same line

Line 666 checks only `group_it == groups.rbegin() && groups.size() > 1 &&
!filter.m_include_partial_groups`; it never checks whether the last group is
actually partial. When the number of same-script outputs is an exact multiple
of 100 (N=200, 300, ...), `insert_output` (L625-630) creates only full
100-entry groups and the also-full final group is skipped as if partial.

This is generically about every script type (P2MR included in UNKNOWN), not a
P2MR-specific rule. Existing comments (L655: first item dealt with is "the
partial group"; L665: "Don't include partial groups if there are full groups
too") and `CoinEligibilityFilter` documentation (`src/wallet/coinselection.h`
L211-212: flag controls use of "any partial groups") describe only partial
groups being skipped.

Consequence: with `-avoidpartialspends=1` (or `avoid_reuse=true`) and
`-spendzeroconfchange=0`, `ordered_filters` (spend.cpp L893-899) contains only
two filters, both defaulting `m_include_partial_groups` to false. A wallet with
200 confirmed same-script UTXOs (e.g., 0.01 BTC each) and a target of 1.5 BTC
has two full groups of 100 but only the first enters any filter; selection
fails with insufficient funds even though the confirmed coins cover the target.
(The positive-group double-counting reported in FND-123471 makes the pinned
symptom worse, but the full-group exclusion remains if line 675 alone is fixed.)

## Verification

Files and blob hashes (verified with `git hash-object`):

- `src/wallet/spend.cpp` `cf5be440f73291914b20c5de9303b81c2d0e74f9`
  (pinned path; relevant L46, 246-261, 568-684, 886-888, 893-929)
- `src/wallet/coinselection.h` `21fe9ff74bc7313690118edce3b672005d911a7e`
  (L200-223)
- `src/addresstype.cpp` `e5bec305fcb0850a8423d3eccf5629d5b63882e7` (L94-99)

Wrote and ran `check_group_outputs.py`, a stdlib model of the grouping loop
(L602-632) and `push_output_groups` (L653-678). Output:

- N=99: `[99]`; N=100: `[100]`; no skip (groups.size()==1).
- N=101: `[100,1]`; include_partial=false keeps `[100]`, skips `[1]`.
- N=150: `[100,50]`; keeps `[100]`, skips `[50]`.
- N=200: `[100,100]`; include_partial=false keeps only group 0 and skips group
  1 (which is full, not partial).
- N=250: `[100,100,50]`; keeps both full groups, skips only the 50.
- include_partial=true keeps all groups in every case.

## Prior records checked

Read `context/records/` and repository records on this target. Closest prior
work: GRV-205999/GRV-205782/GRV-185165 establish the `(scriptPubKey,
OutputType)` key and 100-entry split; GRV-184777/GRV-178675 establish P2MR's
WitnessUnknown destination; FND-123471 reports double-counting at line 675.
None reports line 666 dropping a full final group at exact multiples of 100.
No duplicate found.

## Limitations

Static analysis plus exact control-flow model only; no C++ build or functional
wallet test was run. Consequence requires `-spendzeroconfchange=0` (otherwise
later filters at L910/L923 set include_partial=true and accept the group).


## Script check_group_outputs.py

```python
#!/usr/bin/env python3
"""Model GroupOutputs (PIN-R4-net-node src/wallet/spend.cpp L602-681) for N
UTXOs paying the same P2MR scriptPubKey (OutputType::UNKNOWN under
GetOutputType L246-261).  Reports the group sizes produced by L608-632 and
which groups push_output_groups L653-678 keeps for filters with
m_include_partial_groups false/true.  Only the grouping/filter logic is
modelled; eligibility is assumed true."""
MAX = 100  # spend.cpp L46 OUTPUT_GROUP_MAX_ENTRIES
def split_group_sizes(n):
    groups = []  # vector<OutputGroup> groups_map[make_pair(script, UNKNOWN)]
    for _ in range(n):
        if not groups:
            groups.append(0)          # L614-617
        if groups[-1] >= MAX:         # L625
            groups.append(0)          # L627
        groups[-1] += 1               # L631
    return groups

def push_selection(groups, include_partial):
    # L653-678, all eligible; iterate backwards over vector
    kept, skipped = [], []
    for idx in range(len(groups)-1, -1, -1):  # group_it == rbegin first
        is_rbegin = (idx == len(groups)-1)
        if is_rbegin and len(groups) > 1 and not include_partial:  # L666
            skipped.append((idx, groups[idx]))
            continue
        kept.append((idx, groups[idx]))
    return kept, skipped

for n in (99, 100, 101, 150, 200, 250):
    g = split_group_sizes(n)
    print(f"N={n}: groups={g} sizes={[x for x in g]}")
    for inc in (False, True):
        kept, skipped = push_selection(g, inc)
        print(f"  include_partial={inc}: kept={kept} skipped={skipped}")
```
