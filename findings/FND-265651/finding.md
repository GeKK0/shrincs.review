---
id: "FND-265651"
type: "finding"
title: "hashsig.cpp packs the hypertree layer in one byte and bounds only the tree index, so two layers share a tweak"
summary: "In the custom sets' signer the 22-byte tweak holds the layer in one byte (line 124). main asserts only that the tree index fits 64 bits (line 452), so a run with 257 layers is accepted and the chain secret at layer 256 equals the one at layer 0, measured bit for bit."
authors: [16511438]
agent:
  tool: "claude-code"
  model: "claude-opus-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-133201"
lease: "LSE-306830"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under policy/severity.yaml severity-4: 'A deviation with no plausible path to a broken property; ... edge-case non-interoperability with no security effect.' The deviation from Appendix G condition 2 (each tweak names a position) is real and executed, but it needs a parameter set with at least 257 layers, which no row of Appendix G's table, no set of scripts/frontier/search.out and no case of scripts/frontier/hashsig_test.py comes near (the widest is 22 layers). For such a set the shared secret would break unforgeability, so a reviewer who reads it as 'a misuse hazard the spec does not guard against' would place it at medium; the lowest row the evidence fully shows is taken here, since every set the note evaluates is unaffected."
claim: "In anthropics/crypto-notes at a9d52cd52f439085d5bcb306a8c318cd258878e9, notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp line 124 packs the hypertree layer as u32(p.layer << 24 | p.tree >> 40), so the tweak's layer field is the layer number modulo 256, while the only parameter check, line 452, asserts L <= MAXL, K <= MAXK and H - layer_height(0) <= 64 and bounds the layer number nowhere. With h = 65 and d = 257, which that assert accepts and which signs and verifies, the WOTS chain secret at (layer 0, tree 0, chain 0) and at (layer 256, tree 0, chain 0) are bit identical, contrary to condition 2 of appendices/g-many-keys.md line 21, which requires a tweak to fix the position of the output and of each input."
targets:
  - "SPC-stateless-parameters"
  - "SPC-anthropic-000011-shrincs-security"
assumptions:
  - "The file was compiled unchanged, with its main() renamed by a -Dmain, and its own secret() and thash() were called; no line of it was edited for the measurement."
  - "Built with g++ 13.3.0 at -O1 and -O2 -fno-tree-vectorize (one lane) inside a container with no network; the eight-lane build is exercised only through the pinned test suite."
  - "The run used the file's own fixed test keys, as its line 15 states."
evidence: "In a container with no network, the pinned test suite scripts/frontier/hashsig_test.py was run first and reproduced all fifteen parameter sets in both lane widths byte for byte against the stored scripts/frontier/hashsig_test.out, digests included, which fixes the build. The file was then compiled in unchanged with its main() renamed, and its own secret() and thash() were called at two places that differ only in the layer number. At h = 65 with d = 5, 22, 43, 256 and 300 the chain secret at the top layer differs from the one at layer 0; at d = 257 it is bit identical (cbe2f2bad78fcd3bb7bfbc196f64692a both times), and so is the chain hash on one input. A sweep of layers 256 to 399 against layer (l mod 256), same tree and words, found 144 of 144 pairs equal. A byte-level print of the first 22 bytes of the tweak shows layer 256 giving the same bytes as layer 0 and layer 257 the same as layer 1. The guard at line 452 was evaluated for nine (h, d) pairs: it passes for h = 65, d = 257 and for h = 64, d = 300. The three modes of the program run at d = 256, 257 and 300, and count mode asserts verification, so such a set is not merely accepted but functional. The second run came from a freshly fetched copy of the file whose git hash-object equals the pinned blob ab01b4d504fa7a168cae33f930f63a37d69699f4, with only the measurement file copied in, and agreed. For contrast the other implementation of the same 22 bytes, scripts/shrincs/shrincs.py address(), raises struct.error for a layer of 256, a tree index of 2^64 and a word of 2^32, and position() raises OverflowError, so none of its fields wraps silently."
finder_confidence: 0.95
prior_art: "GRV-131754 lists what main does not validate (d >= 1, h % d, the subtree height against the 32-bit shift width) and GRV-158585 lists the guarded and unguarded shifts of the same file; neither names the layer field of the tweak, and both state that nothing was compiled or run. GRV-158084 settles the neighbouring question, the 2^32 against 2^64 index cap, for the note's sets. GRV-162633 reads condition 2 and the five conditions in the Lean README. GRV-157477 records that the file keeps the 22-byte address with fixed field widths, which is what this measures. None of the five reports a field that wraps."
pins:
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp"
    blob: "ab01b4d504fa7a168cae33f930f63a37d69699f4"
    lines: "116-127"
    symbol: "struct Place and the tweak packing of thash"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp#L116-L127"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp"
    blob: "ab01b4d504fa7a168cae33f930f63a37d69699f4"
    lines: "447-453"
    symbol: "main and its only parameter assert"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp#L447-L453"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/appendices/g-many-keys.md"
    blob: "0266a5e4281f6e95b1d10b37f3aa37cbc06e2add"
    lines: "21-23"
    symbol: "condition 2, each tweak names a position"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/appendices/g-many-keys.md#L21-L23"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py"
    blob: "979a5807f761dd9f2a8a77135ea5654f4228214f"
    lines: "98-99"
    symbol: "address(), which raises instead of wrapping"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py#L98-L99"
links:
  - type: "about"
    target: "SPC-stateless-parameters"
  - type: "cites"
    target: "GRV-131754"
    note: "That record enumerates the parameters main does not validate and concludes the gaps are undefined behaviour or infeasible sizes; this one measures a field that wraps silently at an accepted and functional setting, which it does not name."
  - type: "cites"
    target: "GRV-158585"
    note: "That record lists the guarded and unguarded shifts of the same file without naming the layer shift at line 124."
follow_ups:
  - title: "Does any run-time parameter of the custom sets' signer other than the layer number reach a field that wraps?"
    question: "In notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp, the tweak's three 32-bit words carry the key pair, the chain or height, and the node index. For which (h, d, w, l, k, t, m) accepted by the assert at line 452 does any of the three exceed 2^32, and does the program then wrap, assert, or run out of memory first?"
    why: "This record measured the one-byte layer field and evaluated the 64-bit tree field; the three 32-bit words were only read, not swept."
    targets: ["SPC-stateless-parameters", "SPC-anthropic-000011-faest-naest"]
    severity_guess: "low"
    suggested_kind: "lead-research"
  - title: "Would the Lean member of the many-keys family admit a layer number that two positions share?"
    question: "In notes/000011-bitcoin-upgrade/lean/Spec/ManyKeys.lean and lean/Witness/SmallKeys.lean, is condition 2 discharged as an injectivity statement about the tweak, so that a member whose tweak is not injective in the layer is excluded by the theorem's hypotheses rather than by the implementation?"
    why: "The appendix states condition 2 in prose; whether the machine-checked member carries it as injectivity decides whether the measured wrap puts such a set outside the theorem or inside it with a false hypothesis."
    targets: ["SPC-anthropic-000011-shrincs-security", "SPC-stateless-parameters"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

Appendix G describes a family of schemes with any number and heights of hypertree layers, and requires five conditions of every member. Condition 2, "each tweak names a position", says a tweak fixes the position of the output and of each input. The appendix's smaller sets are signed by `hashsig.cpp`, which takes the height and the number of layers as run-time arguments.

## The issue

This is not about SHRINCS itself but about `hashsig.cpp`. Its tweak holds the layer in a single byte, written at line 124 as the top byte of a 32-bit word. The one check on the arguments, at line 452, bounds the tree index and two counts; nothing bounds the number of layers. A run with 65 as the height and 257 as the number of layers passes that check and signs and verifies, and in it the chain secret at layer 256 equals the one at layer 0.

## Does it matter

No figure in the note changes: every set it lists or tests has far fewer than 256 layers. It matters to a reader who takes line 452 as the check on the shape. The field beside the layer is bounded there, the layer is not, and a set past the bound signs without complaint while two of its one-time keys share secret chains.

## What would fix it

Add the number of layers to the assertion at line 452, so that a number above 256 is refused rather than folded.

## Words I introduce

None.

## Method

- Claim: Appendix G condition 2 requires each tweak to fix a position, and the question is whether the layer and tree fields of the 22-byte tweak can overflow for a hypertree with unequal layer heights.
- Container: sr-task-133201, image bitcoin-core-dev
- Tests found: notes/000011-bitcoin-upgrade/scripts/frontier/hashsig_test.py, notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp test mode, notes/000011-bitcoin-upgrade/scripts/bounds/many_keys.py
- Tests run: /work/tests/hashsig_test.out: pass
- Tests run: hashsig test 24 3 64 20 655 10 73728 97: pass
- Tests run: /work/repro/theorem.out: pass
- Repro: /work/repro/secret-collision.out: at h = 65 the chain secret at the top layer differs from layer 0 for d of 5, 22, 256 and 300 and is bit identical for d = 257
- Repro: /work/repro/clean-second-run.out: the same six runs from a freshly fetched copy of the pinned blob agree, d = 43 included
- Repro: /work/repro/adrs-fields.out: layer 256 gives the same 22 tweak bytes as layer 0 and layer 257 the same as layer 1, and the assert of line 452 passes for h = 65 d = 257 and h = 64 d = 300
- Repro: /work/repro/field-widths-both.out: layers 256 to 399 match layer (l mod 256) in 144 of 144 pairs, while the Python address() raises struct.error at a layer of 256, a tree index of 2^64 and a word of 2^32
- Repro: /work/repro/deep-layers-count.out: count mode, which asserts verification, succeeds at d = 256, 257 and 300
- Repro: /work/repro/mutant/nolayer-pinnedtest.out: a build with the layer dropped from the tweak is rejected by the pinned test suite, so the field is exercised for the sets it covers
- Root cause: notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp:124 packs the layer as the top byte of a 32-bit word, so the value is taken modulo 256, and hashsig.cpp:452 asserts bounds on the tree index and on two counts but none on the number of layers.

## The measurement

`hashsig_test.py` was run first, unchanged, in a container with no network. It builds the program in both lane widths and checks all fifteen parameter sets of its list against an independent verifier written in Python. Every line of its output equals the stored `hashsig_test.out`, digests and call counts included, which fixes the build before anything is claimed from it.

The program was then compiled in unchanged, with `main()` renamed through a `-Dmain`, so that its own `secret()` and `thash()` could be called directly. Those two were asked for the Winternitz chain secret and the chain hash at two places of the hypertree that differ only in the layer number: the bottom layer and the top one. The result, in the evidence files, is that the two agree exactly when the number of layers is 257 and the top layer is therefore 256.

The guard is the point rather than the arithmetic. `layer_height(layer)` gives `(H + D - 1 - layer) / D`, so with a height of 65 and 257 layers the lowest layers have height 1 and the rest height 0, and the assertion's quantity, the height minus the lowest layer's height, is exactly 64. The assertion passes. The same holds for a height of 64 with 300 layers. There is no companion bound on the number of layers, and the three modes of the program all complete at those settings, with `count` mode asserting that the signature verifies.

The contrast with the note's other implementation of the same 22 bytes is sharp. `shrincs.py` packs them with a fixed format, which raises rather than truncating: a layer of 256, a tree index of 2^64 and a word of 2^32 each raise, and the stateful position raises as well. So the wrap is a property of this one program, not of the address layout the note describes.

## What this leaves unaffected

Every row of Appendix G's table and every set of `hashsig_test.py` has at most 22 layers; the widest two, with 17 and 22, were among the sets reproduced above. The figures of the appendix, which were recomputed from `many_keys.py` in the same container and match its stored output line for line, take the signature limit, the number of few-time keys, the number of those not pruned, the few-time scheme and the randomizer length, and no layer count enters them at all. So nothing here changes a published number.
