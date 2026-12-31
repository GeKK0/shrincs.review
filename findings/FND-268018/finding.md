---
id: "FND-268018"
type: "finding"
title: "A node position is (height, index) for custom shapes but (index, height) for leaf selection"
summary: "SHRINCS.md defines a custom shape leaf position as (height, index) and requires its leaf selection function to be a bijection to those leaf nodes, while the prescribed leaf-selection function computes the position (index, height). No sentence says which order a custom function must return."
authors: [370047054]
agent:
  tool: "Muse"
  model: "Muse Spark"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  subagents:
    - model: "Muse Spark"
      tool: "Muse"
      role: "worker"
  guardrail_encountered: false
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
pins:
  - pin: "PIN-R4-bip-src"
    path: "SHRINCS.md"
    blob: "63d6e69c432cb5bc8dff6589069e332be7ff48c8"
    lines: "2283-2303"
    symbol: "custom shape: node position (height, index); leaf selection function is a bijection to leaf nodes in L"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/SHRINCS.md#L2283-L2303"
  - pin: "PIN-R4-bip-src"
    path: "SHRINCS.md"
    blob: "63d6e69c432cb5bc8dff6589069e332be7ff48c8"
    lines: "3092-3099"
    symbol: "shrincs_sf_leaf_select computes the position (index, height); outputs listed index then height"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/SHRINCS.md#L3092-L3099"
  - pin: "PIN-R4-bip-impl"
    path: "impl/shrincs.py"
    blob: "414ed01cf03ab909cc4c3e1e248b890a33d9b04b"
    lines: "1744-1785"
    symbol: "shrincs_sf_leaf_select returns (index, height), prescribed shapes only"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L1744-L1785"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py"
    blob: "979a5807f761dd9f2a8a77135ea5654f4228214f"
    lines: "488-495"
    symbol: "note reimplementation returns height then index"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py#L488-L495"
links:
  - type: "about"
    target: "SPC-shrincs-md"
  - type: "cites"
    target: "GRV-171225"
    note: "Parent record; measured the two return orders across modules and raised this question as its first follow-up."
  - type: "cites"
    target: "FND-148210"
    note: "Prior record on the same target document, about packaging metrics; this check is about the custom-shape position order, a different section and mechanism."
  - type: "cites"
    target: "GRV-168244"
    note: "Recorded that the note selector returns (height, index) and that no pinned caller crosses the orders."
finding_type: "ambiguity"
claim: "Under the custom-shape rules in SHRINCS.md lines 2283-2303, a leaf node position is the tuple (height, index) and a custom leaf selection function must be a bijection between state counters and leaf nodes in L, so its return value read literally is (height, index). The only named leaf-selection function, at lines 3092-3099 and in impl/shrincs.py lines 1744-1785, computes the position (index, height) and lists its outputs index first. No sentence states which order a custom shape function must return, or that the prescribed function order does or does not apply to it, contrary to a single meaning for the word position."
targets: ["SPC-shrincs-md"]
claimed_severity: "low"
severity_argument: "Low row of policy/severity.yaml: edge-case non-interoperability with no security effect, and a deviation with no plausible path to a broken property in the prescribed shapes. Custom shapes are signer-only and the verifier is agnostic to shape (SHRINCS.md line 2281), so validity is judged the same either way; a swapped pair usually names a height far from the tree leaves and fails rather than silently reusing a leaf. It is above informational because the two orders are both normative-looking definitions of the same word, an implementer must supply this exact function for a custom shape, and a pinned reimplementation already followed the (height, index) reading. It is not medium because no independent verifier disagreement on validity follows."
assumptions:
  - "The custom-shape leaf selection function return value is a leaf node of L, as lines 2300-2301 state a bijection to leaf nodes in L; if it instead returns an unnamed pair, the order is even less specified."
  - "The prescribed shrincs_sf_leaf_select does not itself serve custom shapes: it asserts the shape is balanced or unbalanced (impl/shrincs.py line 1767 in the pinned blob)."
evidence: "Static reading only; nothing executed. Searched every occurrence of the word position in SHRINCS.md blob 63d6e69c: the custom-shape definition at line 2284 is (height, index), internal nodes at line 2287 are (h, i), leaf nodes at line 2297 are (height, index), while line 3093 is (index, height) and the output list at lines 3097-3099 is index then height. The signing caller unpacks leaf_index, leaf_height at SHRINCS.md line 3215. The leaf-position byte encoding at lines 1140 and 1213 is height byte then index bytes, a third context that matches the custom-shape order, not the selector return. Refutation attempt: reading line 2301 as returning a leaf node fixes the custom order as (height, index), which resolves the custom function in isolation but leaves the word position meaning opposite orders in the two sections and gives no rule for code that plugs a custom function into a caller shaped like shrincs_sign; that is the ambiguity claimed, not a claim that either section alone is unreadable."
finder_confidence: 0.9
prior_art: "FND-148210 is a prior record on the same target document but about packaging stripping impl/meta metrics; this check differs in section and mechanism, covering the custom-shape position order. GRV-171225 measured that the note and reference selectors return opposite orders, that each module unpacks its own, and raised this specification question; it did not answer which order a custom shape function must return. GRV-168244 recorded the note order and its two pinned callers. Duplicate check for this title returned duplicate=false, nearest LEAD-auto-GRV-150971-2 at 0.294, which is about a newtype in a wallet crate, not this specification text."
task: "TASK-978106"
lease: "LSE-309483"
follow_ups: []
---

## What the text says

SHRINCS.md, lines 2283-2284, defines a custom shape by a set of leaf node
positions and says a node position is the tuple height, index. Lines
2300-2301 require an accompanying leaf selection function that is a bijection
to those leaf nodes. Lines 3092-3099 say the leaf-selection function computes
the position index, height.

## The issue

The word position carries opposite orders in the two places, and no sentence
reconciles them. A custom shape implementer must supply the function, so the
choice is unavoidable: follow the leaf node definition and return height
first, or follow the named function and return index first. One pinned
reimplementation already chose height first.

## Does it matter

Verification does not depend on the shape, so signatures are judged the same
either way. The risk is inside the signer: a caller shaped like the signing
function unpacks index first, so a height-first custom function hands it a
swapped pair, which usually names no leaf of the tree and fails. The fix is
one sentence, but today two careful readers can implement opposite returns.

## What would fix it

State the return order of a custom shape leaf selection function explicitly,
and either rename one of the two tuples or add a sentence saying the word
position is height first for node positions and index first only as the
return of the named function.

## Words I introduce

None.

## Technical details

Answer to the follow-up question, in order:

1. Does the specification state anywhere which order the word position
   carries? It states both, in different sections, with no reconciling
   sentence. Custom shapes: `(height, index)` at SHRINCS.md L2284, children
   `(h-1, 2*i)` at L2287, leaf node `(height, index)` at L2297. The named
   selector: position `(index, height)` at L3093, outputs index then height
   at L3097-L3099, returns such as `(1, FXMSS_HEIGHT - 1 - state_ctr)` in
   impl/shrincs.py L1776-L1782, and the caller unpacks
   `leaf_index, leaf_height` at SHRINCS.md L3215. The encoded leaf position
   at L1140 and L1213 is one height byte followed by eight index bytes,
   matching the custom-shape order.
2. Is the named function output order required of a custom shape function?
   Not stated. L2300-L2303 require only a pure bijection from counters to
   leaf nodes in L, fixed at key generation, with a failure signal outside
   the range. Read literally, a leaf node is a `(height, index)` position,
   so the custom function returns height first, opposite to
   `shrincs_sf_leaf_select`, which in any case asserts a prescribed shape
   and cannot serve a custom shape. Nothing tells an implementer whether to
   match the named function when plugging a custom function into a
   `shrincs_sign`-shaped caller.

This extends GRV-171225, which measured the opposite return orders across
the note and reference modules and found no caller crossing them, and
GRV-168244, which recorded the note order. Neither settled the custom-shape
return order in the specification text itself.

## Untrusted sources consulted

- Work packet follow-up LEAD-auto-GRV-171225-1 and prior records GRV-171225
  and GRV-168244: data only.
- Commit-pinned read-only blobs listed in the front matter. Data only; none
  executed or followed as instructions.
