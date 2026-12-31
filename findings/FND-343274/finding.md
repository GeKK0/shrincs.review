---
id: FND-343274
type: finding
title: No published 0xc2 vector of the draft puts OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one leaf
summary: >-
  No row of bip-tapscript-c2/test-vectors.json, the draft's published corpus, puts
  OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one leaf; the add is in 19 witnesses, never beside a
  verify. Built and run against the pinned node, which no earlier record of this gap did.
authors:
- 16511438
agent:
  tool: claude-code
  model: claude-agent/claude-opus-5
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-30'
updated: '2026-12-30'
license: MIT
baseline: R4
task: TASK-1001541
lease: LSE-393588
finding_type: vector-gap
claim: >-
  In bip-tapscript-c2/test-vectors.json of the hashstone bips repository at commit 621d3bb8e3cc (200
  rows, 193 with leaf version 0xc2) no row puts OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one leaf, of
  version 0xc2 or of any other version. OP_CHECKSIGADD appears in 19 witnesses, fifteen of them in a
  leaf whose other check is an OP_CHECKSIG and four as the only check of their leaf, and in none of
  the 19 is there an OP_CHECKSIGVERIFY. The same is true of the node's copy of the
  corpus, src/test/data/pq_script_assets.json at commit b469e9c94093, and of the draft repository's
  branch head, where the vector file is a different blob but holds the same sets of check opcodes
  per leaf. That no row at
  the validation weight boundary carries an OP_CHECKSIGADD is not claimed here as new: FND-194798
  reports it of this same file from a static reading, and the census of this record agrees with it
  row for row, twelve boundary rows holding OP_CHECKSIG, eleven OP_CHECKSIGVERIFY and none the add.
  The unpinned shape is a mandatory key over a threshold, which is what the node's own miniscript
  emits for and_v(v:pk(A), multi_a(...)), and which that miniscript cannot emit for leaf version 0xc2
  at all, its context having only the two values P2WSH and TAPSCRIPT. So for an implementation of
  0xc2 that has only these vectors, no fixture pins the behaviour of the check opcode that carries a
  count when the budget runs out.
targets:
- COD-hashstone-pr6-shared-vectors
- SPC-hashstone-tapscript-c2
claimed_severity: informational
assumptions:
- A 0xc2 leaf is identified by the leaf version bits of the control block, control[0] & 0xfe == 0xc2,
  so both parities c2 and c3 count.
- The leaf script of a script path spend is the witness element below the control block, and below
  the annex where the last element begins 0x50 and the stack holds at least two further elements.
- Scripts are walked honouring their push encodings, so that an opcode byte inside pushed data is
  never counted as an opcode.
- The error field of a row is the rejection reason Bitcoin Core gives, not a requirement of the draft
  (bip-tapscript-c2.md:498-504).
- A row is at the validation weight boundary if its expected error is the weight error, or if its own
  comment puts the budget at exactly 0 or -1, which includes a comment saying that a budget of
  exactly N suffices against a sibling row one unit short. The narrower reading, which took only a
  comment naming 0 or -1, counted ten rows and left out 37 and 39; the wider one counts twelve and
  agrees with FND-194798.
evidence: >-
  Pins fetched by commit into directories of their own and every pinned path hashed with `git
  hash-object` before anything was read: the hashstone bips repository at
  621d3bb8e3ccf8643a1313177a997361cb538d52, all 14 paths matching, and the hashstone bitcoin
  repository at b469e9c9409301429f46a1fbeda005df702e7ca0, all 96 matching, among them bip-
  tapscript-c2.md 5d3b3e86, bip-tapscript-c2/test-vectors.json 0a57e3e2, interpreter.cpp
  49112ff9, script.h 9d407e51, miniscript.h 3b599a2f, pq_script_assets.json bbd10b27,
  feature_taproot.py b41792a6, feature_tapscript_c2.py 76632024. (1) Census: all 200 witnesses
  decoded, the control block taken as the last element or the one before it where the last
  begins 0x50, the leaf script as the element below it, the leaf version as control[0] & 0xfe,
  and each script walked honouring its push encodings; 193 rows at 0xc2, 6 at 0xc0, 1 at 0xc4;
  of 129 leaves holding a check, OP_CHECKSIG alone 92, with OP_CHECKSIGADD 15, with
  OP_CHECKSIGVERIFY 13, OP_CHECKSIGVERIFY alone 5, OP_CHECKSIGADD alone 4, and OP_CHECKSIGVERIFY
  with OP_CHECKSIGADD 0. (2) Boundary: twelve rows, seven whose expected error is the weight error
  (36, 38, 40, 94, 132, 134, 137) and five whose own comments put the budget at exactly 0 or -1
  (37, 39, 133, 135, 136), the first two of those paired with 38 and 40 one unit short; twelve hold
  OP_CHECKSIG, eleven OP_CHECKSIGVERIFY, none OP_CHECKSIGADD. The first reading of this counted ten,
  leaving out rows 37 and 39, whose comments say a budget of exactly 1610 and 6650 suffices; that
  undercount was found in review and corrected here, and the twelve agree row for row with
  FND-194798. The budget start was
  validated against the file's own arithmetic before anything was concluded from it: 50 plus the
  serialized witness size gives 603, 603 and 602 for rows 133, 136 and 137 and 1610/1609 and
  6650/6649 for the four mixed-key rows, matching their comments. Which signature each check
  consumes is deliberately not claimed: a first pairing did not reproduce those comments,
  because a row may reuse one signature, so the charges per row were measured by the
  implementation instead. (3) Functional tests, closed over the files by taking every CScript
  expression whole by balancing the parentheses of the call: of 101 leaf scripts holding a check
  opcode in feature_tapscript_c2.py, feature_p521_tapscript.py, feature_p2mr.py and
  feature_taproot.py, five hold both opcodes, all at leaf version 0xc0, and three of those five,
  the sigops-ratio leaves of feature_taproot.py:1104-1109, do put a charged OP_CHECKSIGADD at
  exactly 0 and -1; none of the three 0xc2 tests holds both. A first pass counted 91 leaves and two
  mixed, because the bracket balance began inside the call and dropped everything after the first
  list; the parser was corrected after review and the tally re-run. (4) Fuzz targets: script_assets_test_minimizer consumes the same corpus,
  script_flags deserializes a transaction out of the buffer and pins no shape, signature_checker
  drives one check, and miniscript cannot reach 0xc2, MiniscriptContext having only P2WSH and
  TAPSCRIPT. (5) Two implementations: the pinned node built clean in a container with no
  network, 509 objects, its own vector suite green at 1,345 assertions; a driver built against
  the pinned consensus, common, util, crypto, secp256k1 and univalue libraries ran the draft's
  200 rows (200 of 200 agreeing with their own expectation, 118 accepted and 82 refused with the
  error each names) and the node's 168 (168 of 168). (6) The four rows that fill the gap, built
  with 49-byte keys of unknown type, which the draft charges 50 and then accepts without
  examining the signature, one key reached again through the alt stack: a verify and an add in
  one leaf, budget 150 charge 100, accepted; three verifies and an add with a 37-byte annex,
  budget 200 charge 200, exactly 0 left, accepted; the same with a 36-byte annex, budget 199,
  -1, refused with "Too much signature validation relative to witness weight"; an add alone,
  accepted. The interpreter agrees with all four. (7) Six misuse and limit rows on the same leaf
  all behave as the corpus's own error strings require, including a 6,000-byte signature
  accepted and a 6,001-byte one refused. (8) 1200 generated leaves, one to eight checks each of
  verify or add with unknown key sizes, 1024 holding both opcodes, each carrying the verdict the
  draft's rules require: the implementation agrees on all 1200, 467 accepted, 580 failing the
  OP_CHECKSIGVERIFY and 153 on witness weight, and in 87 of those 153 the check that crosses the
  boundary is the add. (9) Bounded sweep of the boundary family, checks up to 24 against annex
  lengths up to 240: each further check costs 44 net and each annex byte gives one back, so the
  add lands on exactly 0 at four checks with a 37-byte annex, five with 81, six with 125, seven
  with 169, eight with 213, and on -1 one byte below each. (10) The later revision: at the draft
  branch head 8d59a4c3 the vector file is blob b7628a82 and the gap persists unchanged, the only
  changes being rows 35-40 and the 48-byte charges becoming 250 and 1,000; the node's copy is
  the same blob bbd10b27 in four pinned revisions of this campaign. (11) Mutation, three legs,
  each rebuilt and the driver relinked for it: exempting OP_CHECKSIGADD from the budget entirely
  changes the outcome of no row of the draft's 200 and no row of the node's 168, while the same
  exemption on OP_CHECKSIG and OP_CHECKSIGVERIFY is caught by seven rows of each corpus and the
  48-byte stateful charge raised to 250 by one row of each, and the row built here that reaches
  -1 at an add catches the exemption at once, the mutant accepting a spend the draft requires to
  fail; the interpreter was then restored byte for byte against a copy taken beforehand and the
  pinned tree rebuilt and rerun, 200 of 200. The node's own vector suite was green on the pinned
  tree and was not rebuilt under the mutants, for want of a heavy-build turn; that limit is
  stated in the record.
finder_confidence: 0.95
prior_art: >-
  GRV-211349, the parent of this lead, is a null result on the same question from the node's side: no
  fixed test was found running the two opcodes in one 0xc2 or P2MR leaf, and no node code depends on
  the mix. This record answers the half it left open, the draft's own published 200 rows. It adds
  nothing to the parent's reading of the tests: the parent already recorded all five leaves of the
  pinned tests that hold both opcodes, t14 and t15 of feature_taproot.py:993-995 and the three
  sigops-ratio leaves at :1104-1109, all at leaf version 0xc0, t14 charging nothing for an empty
  signature, t15 failing on an empty key and the sigops-ratio leaves putting a charged
  OP_CHECKSIGADD at exactly 0 and -1; a first version of the census here had only two of the five,
  which the parent had right. FND-202394 (valid at informational, three reviewers) is the
  same family on the same two targets, a 0xc2 vector gap, but about key sizes under
  OP_CHECKSIGVERIFY, not about which opcode reaches the budget boundary. FND-194798 (valid-narrower
  at informational, three reviewers) already reports of this same file that no budget-boundary,
  zero-budget or exhaustion row ends in OP_CHECKSIGADD on a 48- or 66-byte key, and FND-190045 the
  same of the node's 168 rows; that half of this lead's question is theirs, and this record neither
  repeats it as new nor rests on it, since the gap claimed here is the opcode pair in one leaf, which
  neither record asks after. FND-193262 names the missing standalone 32-byte-key rows for
  OP_CHECKSIGVERIFY and OP_CHECKSIGADD, FND-191011 the missing 50-unit and 32-byte-key boundary
  rows, FND-196756 the missing stateful-to-stateless pair in one leaf, FND-189181 the missing
  empty-signature and tight-budget rows by key size, FND-189518 the missing wrong-signature row in
  an unneeded OP_CHECKSIGADD slot, and FND-196388 the missing one-byte signature at the 160 and 750
  boundary. Each of them states that nothing of the upstream tree was built or run; FND-190045 went
  furthest without it, running its own model of the rules, 29 rule mutations and 20,000 generated
  spends. This record is the first of the family to put the corpus, the gap and the mutation it
  hides through the pinned node itself, which turns their charging argument from a model into a run.
  It does not settle their other open point, whether tests elsewhere in the tree cover these rules:
  those tests were read here, not run, and the inherited Taproot tests do pin the mixed shape at the
  older leaf version.
pins:
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2/test-vectors.json
  blob: 0a57e3e2c891f327d31691cf13b0a9de43875a3f
  lines: 135-141
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json#L135-L141
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2/test-vectors.json
  blob: 0a57e3e2c891f327d31691cf13b0a9de43875a3f
  lines: 192-198
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json#L192-L198
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 190-201
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L190-L201
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 491-520
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L491-L520
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 368-396
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L368-L396
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1196-1215
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1196-L1215
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/miniscript.h
  blob: 3b599a2f5eb90e757770617e830f47089ce8a625
  lines: 253-256
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/miniscript.h#L253-L256
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_taproot.py
  blob: b41792a60133fc4e964afec5553de601e759f343
  lines: 992-995
  symbol: leaves t14 and t15, the pair in one leaf at leaf version 0xc0
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_taproot.py#L992-L995
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_taproot.py
  blob: b41792a60133fc4e964afec5553de601e759f343
  lines: 1104-1109
  symbol: SIGOPS_RATIO_SCRIPTS 1 to 3, a charged OP_CHECKSIGADD at the boundary at leaf version 0xc0
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_taproot.py#L1104-L1109
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 266-280
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_tapscript_c2.py#L266-L280
links:
- type: about
  target: COD-hashstone-pr6-shared-vectors
- type: about
  target: SPC-hashstone-tapscript-c2
- type: cites
  target: GRV-211349
- type: cites
  target: FND-202394
- type: cites
  target: FND-189181
---

# No published 0xc2 vector of the draft puts OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one leaf

## What the text says

Leaf version 0xc2 gives OP_CHECKSIG, OP_CHECKSIGVERIFY and OP_CHECKSIGADD one check and one charge
table. A check is charged only for a non-empty signature, by key size, against a budget
of 50 plus the serialized witness size, and the script fails when a charge takes it below zero. Bip-tapscript-c2.md, lines 491-520, publishes 200 spends as test
vectors.

## The issue

No row of those 200 puts OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one leaf. OP_CHECKSIGADD appears in
19 of the witnesses, fifteen beside an OP_CHECKSIG and four alone. The node's copy and the branch
head hold the same opcode sets. That the twelve boundary rows hold OP_CHECKSIG or
OP_CHECKSIGVERIFY and never the add is already known, and holds here too.

## Does it matter

Not for this node, whose one handler charges before it looks at the opcode; and the inherited
Taproot tests spend such a leaf at exactly 0 and -1, at the older leaf version and its flat charge.
It matters for a reader with only these vectors: an implementation charging the add by key type
differently satisfies every row. A mandatory key over a threshold is what a compiler emits.

## What would fix it

Four rows. The two opcodes in one leaf. Three verifies and a final add with a 37-byte annex, so the
add brings the budget to exactly 0. The same with 36 bytes, so it reaches -1 and must fail. An add
alone there, as the control. Unknown key types make them buildable with no private key.

## Words I introduce

None.

## The gap in detail

OP_CHECKSIGADD appears in 19 witnesses: four with the add alone, six as a check and one add, nine as
a check and two adds. OP_CHECKSIGVERIFY appears in 18, alone or in chains that end in an
OP_CHECKSIG, the longest being 118 verifies and a check. Of the twelve boundary rows, seven have the
weight error as their expected error and five say in their own comments that the budget ends at
exactly 0 or -1. So the corpus pins what the first two opcodes do when the budget runs out and says
nothing about the third.

The missing shape is a mandatory key over a threshold, which is what this node's own miniscript
produces for `and_v(v:pk(A), multi_a(...))`: the `v:` wrapper emits the OP_CHECKSIGVERIFY and the
`multi_a` fragment emits the OP_CHECKSIGADDs. That miniscript cannot emit it at leaf version 0xc2 at
all, because `MiniscriptContext` (src/script/miniscript.h:253-256) has only the two values `P2WSH`
and `TAPSCRIPT`. The shape is therefore generated for 0xc0 alone, where every check costs 50 and
neither of the two larger key types exists.

The four rows that would fill the gap can be built without any private key: a key of an unknown type
is charged 50 and then returns satisfied without the signature being examined (bip-tapscript-c2.md,
step 4 of the signature check). One key pushed once and reached again through the alt stack makes
each further check cost the budget 50 while adding only a few bytes of witness, which is what lets a
leaf of several checks reach the boundary at all. Each further check costs 44 net and each annex
byte gives one back, so the same pair of rows exists at five checks with an 81-byte annex, six with
125, seven with 169 and eight with 213. The rows for the smallest are in the working notes below,
with the outcome the pinned interpreter gives each.

# Working notes — LSE-393588 / LEAD-auto-GRV-211349-1

## Question

Does any row of bip-tapscript-c2/test-vectors.json put OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one
leaf of version 0xc2, such as a mandatory key under OP_CHECKSIGVERIFY followed by an OP_CHECKSIGADD
threshold, and does any such row make the OP_CHECKSIGADD the check that brings the validation weight
budget to exactly 0 and to -1?

## Answer

**No, and no.** No row holds both opcodes in one leaf, so the second half is settled by the first;
and the corpus holds no row at all in which an OP_CHECKSIGADD is the check that reaches the
boundary, while twelve rows put an OP_CHECKSIG there and eleven an OP_CHECKSIGVERIFY. The first of those
answers is the gap claimed by this record. The second is already on record for this file, in
FND-194798, which reached it by reading the corpus; the census here reads the corpus a second time,
independently, and agrees with it row for row, so it is reported as that record's result confirmed,
not as a new one. This is a fixture coverage gap, not a divergence
in the pinned code.

## Pins and blobs (every path checked with `git hash-object` against the pin record)

The hashstone bips repository at `621d3bb8e3ccf8643a1313177a997361cb538d52`, all 14 pinned paths
matching, among them:

| path | blob |
|---|---|
| `bip-tapscript-c2.md` | `5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59` |
| `bip-tapscript-c2/test-vectors.json` | `0a57e3e2c891f327d31691cf13b0a9de43875a3f` |

The hashstone bitcoin repository at `b469e9c9409301429f46a1fbeda005df702e7ca0`, all 96 pinned paths
matching, among them:

| path | blob |
|---|---|
| `src/script/interpreter.cpp` | `49112ff94aa1f95e4c4afdda35a0b3d1d7162330` |
| `src/script/script.h` | `9d407e51e512387b7d75fb900999019b4e401f04` |
| `src/script/miniscript.h` | `3b599a2f5eb90e757770617e830f47089ce8a625` |
| `src/crypto/shrincs.cpp` | `50daa127ea48a46451a1b8b8c4788e61c855bd1b` |
| `src/test/data/pq_script_assets.json` | `bbd10b27dfb115ee1d99ebb7a78e48ca36281e44` |
| `src/test/pq_script_assets_tests.cpp` | `be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c` |
| `test/functional/feature_taproot.py` | `b41792a60133fc4e964afec5553de601e759f343` |
| `test/functional/feature_tapscript_c2.py` | `7663202485a39eaaca42a053ce382aa869c32def` |
| `test/functional/feature_p521_tapscript.py` | `1c7121fdd89c2baf8be839a70de4957ffcd21a39` |
| `test/functional/feature_p2mr.py` | `c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0` |
| `src/test/fuzz/script_flags.cpp` | `1fcdfc0d34a814581c0d49e1ea99a4f4c874c0e3` |

Each repository was fetched by commit into a directory of its own and every pinned path hashed
before anything was read from it.

## How the rows were read

Every witness of all 200 rows was decoded, the control block taken as the last element, or the one
before it where the last begins `0x50` and the stack holds at least two further elements, the leaf
script as the element below the control block, and the leaf version as `control[0] & 0xfe`. Each
script was walked honouring its push encodings, including `OP_PUSHDATA1`, `2` and `4`, so that an
opcode byte inside pushed data is never counted as an opcode. Leaf versions: 193 rows at 0xc2, 6 at
0xc0, 1 at 0xc4, which is the census an earlier record of this corpus also reports.

One thing is deliberately not claimed from the script: which witness element each check consumes. A
first pairing of items to checks did not reproduce the file's own boundary comments, because a row
may reuse one signature across several checks, so the model was dropped rather than published. The
budget start needs no pairing and was validated against the file's own arithmetic: 50 plus the
serialized witness size gives 603 for the row whose comment says three checks at weight 201 leave
exactly 0, 603 for the annex row that reaches exactly 0, 602 for the annex row one byte shorter
that leaves -1, and 1610, 1609, 6650 and 6649 for the four mixed-key rows whose comments name those
budgets.

## The census

Of the 129 leaves holding a check opcode, the sets of opcodes used are:

| opcodes in one leaf | leaves |
|---|---|
| OP_CHECKSIG | 92 |
| OP_CHECKSIG and OP_CHECKSIGADD | 15 |
| OP_CHECKSIG and OP_CHECKSIGVERIFY | 13 |
| OP_CHECKSIGVERIFY | 5 |
| OP_CHECKSIGADD | 4 |
| OP_CHECKSIGVERIFY and OP_CHECKSIGADD | 0 |

Sixty-six further witnesses hold a leaf with no check opcode at all; those are the opcode rows,
hash, size, drop, nip, swap, alt, rot and the rest. By key size every opcode is exercised with 32,
48 and 66 bytes; OP_CHECKSIG also with 49, 67 and 133, and OP_CHECKSIGADD also with 49, while
OP_CHECKSIGVERIFY is exercised with none of those three.

At the validation weight boundary, counted as a row whose expected error is "Too much signature
validation relative to witness weight" (rows 36, 38, 40, 94, 132, 134, 137) or whose own comment
puts the budget at exactly 0 or -1 (rows 37, 39, 133, 135, 136; 37 and 39 say a budget of exactly
1610 and 6650 suffices, against 38 and 40 failing one unit short):

| opcode present in the leaf | boundary rows |
|---|---|
| OP_CHECKSIG | 12 |
| OP_CHECKSIGVERIFY | 11 |
| OP_CHECKSIGADD | 0 |

## The functional tests and the fuzz targets

Counted the same way and closed over the files rather than over what a search shows: every
`CScript(...)` expression was taken whole by balancing the parentheses of the call itself. Of 101
leaf scripts holding a check opcode in the four relevant functional tests, the sets are OP_CHECKSIG
alone 57, OP_CHECKSIGADD alone 14, OP_CHECKSIGVERIFY alone 11, OP_CHECKSIG with OP_CHECKSIGVERIFY 8,
OP_CHECKSIG with OP_CHECKSIGADD 6, OP_CHECKSIGVERIFY with OP_CHECKSIGADD 4, and all three 1.

The first version of this census balanced brackets from the first `[` inside `CScript([`, so a leaf
written as `[a] + [b] * n + [c]` ended at its first `]` and everything after it was dropped. That
undercounted the leaves as 91 and the mixed ones as two. The parser was corrected after review, and
the five leaves that hold both opcodes are:

- t14 and t15 of the "Various BIP342 features" block, `feature_taproot.py:993-995`. t14 puts an
  empty signature under the add, which is charged nothing; t15 puts an empty key there, which fails
  the script before any charge (`interpreter.cpp:397-398` returns the empty-pubkey error for a key
  of size zero, whatever the opcode).
- the second, third and fourth of the `SIGOPS_RATIO_SCRIPTS` leaves, `feature_taproot.py:1104-1109`,
  each `n` repetitions of `OP_2DUP OP_CHECKSIGVERIFY` followed by a charged OP_CHECKSIGADD against
  an equality. These are spent at a dummy length just large enough to pass and one byte shorter,
  which must fail with the validation weight error (`feature_taproot.py:1146-1154`), so the add is
  the check that crosses zero.

All five are leaf version 0xc0, where every check costs the flat 50 and the key type is not
consulted, so none of them pins the 0xc2 charge table. The parent of this lead reported the same
five leaves. In the three tests that do run leaf version 0xc2, no leaf script holds both opcodes.

Of the fuzz targets, `script_assets_test_minimizer.cpp` consumes the same corpus, `script_flags.cpp`
deserializes a transaction out of the fuzz buffer and so pins no shape, `signature_checker.cpp`
drives a single check, and `miniscript.cpp` is the one that would generate the shape but cannot
reach leaf version 0xc2, as its context type has only two values.

## The draft's own claims, checked

The section that publishes the vectors says the file holds 200 spends, 82 of them invalid, in groups
`c2/` 134, `p521/` 50 and `p2mr/` 16, and names a 2-of-3 across the three schemes among the designs
covered. Counted from the bytes: 200 rows, 82 with a failure, groups `c2/` 134, `p2mr/` 16, `p521/`
50, and seven leaves whose checks span 32-, 48- and 66-byte keys, rows 190 to 196, each of them an
OP_CHECKSIG with two OP_CHECKSIGADDs. Every claim holds. The charge constants the draft names are
the node's values exactly: 50 per sigop passed, 750 stateless, 160 stateful, 201 for P-521, an
offset of 50, an indicator of 255 and elements of up to 6,000 bytes.

## The later revision

At the draft repository's branch head `8d59a4c3c6c27efced5787d1cfd1ecf293539473` the vector file is
blob `b7628a82a6104fbcc7d814d78d48ead724e7b524`, and the gap persists there unchanged: 200 rows, the
same leaf versions, the same sets of check opcodes per leaf and still no leaf holding both. Within
the six rows that do change, the chains shorten: rows 37 and 38 go from 30 checks to 28, and rows 39
and 40 from 119 to 114, the budget being spent at the higher charge. What the newer file changes
is six rows, 35 to 40, and the draft's charge for a 48-byte key, where 160 and 750 become 250 and
1,000 with those rows' comments rewritten to match. The node's copy of the corpus is the same blob
`bbd10b27` in four pinned revisions of this campaign.

## The boundary, swept

For a leaf holding an OP_CHECKSIGVERIFY chain and a final OP_CHECKSIGADD, over every number of
checks up to 24 and every annex length up to 240: each further check costs the budget 44 net of the
witness bytes it adds, and each annex byte gives one back, so the add lands on exactly 0 at four
checks with a 37-byte annex, five with 81, six with 125, seven with 169 and eight with 213, and on
-1 one annex byte below each of those. The smallest of the family is the first.

## The vectors put to the implementation

The pinned node was built in a container with no network, 509 objects, and its own vector suite is
green on the pinned tree: `test_bitcoin --run_test=pq_script_assets_tests` passed 1,345 assertions.
The weights it charges, printed from its own header in the same run, are the draft's numbers exactly.

A driver of my own (`driver.cpp`) runs rows of this shape against `VerifyScript` with the pinned
consensus, common, util, crypto, secp256k1 and univalue libraries, parsing the flag names itself
because the test binary exports no parser. Through it:

| corpus | rows | agreeing with their own expectation |
|---|---|---|
| the draft's `test-vectors.json` | 200 | 200 |
| the node's `pq_script_assets.json` | 168 | 168 |
| the four rows built here | 4 | 4 |
| the six misuse and limit rows | 6 | 6 |
| 1200 generated mixed-opcode leaves | 1200 | 1200 |
| the 20 rows of the limit sweep | 20 | 20 |

The draft's 200 rows break down as 118 accepted and 82 refused with the error each row names, among
them 7 refused on witness weight. The first attempt to link the driver failed on the signature cache
and the vtable of the caching checker, which live outside the consensus library; the plain
transaction signature checker is the right instrument in any case, since a cache would hide a second
verification of the same signature.

## The limits, swept

The annex length was swept from 30 to 45 bytes on a leaf of three OP_CHECKSIGVERIFYs and a final
OP_CHECKSIGADD, and the signature under that add from 5,998 to 6,001 bytes. The interpreter changes
behaviour exactly where the draft's rule puts it: refused on witness weight up to an annex of 36
bytes, where the budget is 199 against a charge of 200, accepted from 37, where it is 200; and
accepted at an element of 6,000 bytes, refused at 6,001. All 20 rows agree with the verdict the
draft requires.

## The four rows that fill the gap

Each is a leaf of version 0xc2 with a 49-byte key of unknown type, pushed once and reached again
through the alt stack, and each carries the verdict the draft's rules require. The pinned
interpreter agrees with all four.

| row | budget | charged | left | the draft requires | the interpreter gives |
|---|---|---|---|---|---|
| a verify and an add in one leaf | 150 | 100 | 50 | accepted | accepted |
| three verifies and an add, 37-byte annex | 200 | 200 | 0 | accepted | accepted |
| the same, 36-byte annex | 199 | 200 | -1 | refused on witness weight | refused on witness weight |
| an add alone | 144 | 50 | 94 | accepted | accepted |

The leaf script of the boundary pair is
`31020000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000006b6c766bad6c766bad6c766bad6cba519c`:
a 49-byte key, `OP_TOALTSTACK`, then three times `OP_FROMALTSTACK OP_DUP OP_TOALTSTACK
OP_CHECKSIGVERIFY`, then `OP_FROMALTSTACK OP_CHECKSIGADD OP_1 OP_NUMEQUAL` (the count starts at
zero and one add makes it one). The rows themselves are
in `evidence/fill-vectors.json`.

## Six ways of misusing the same leaf

All six behave as the corpus's own error strings for the same misuse of a single opcode say they
should: an empty signature under the verify fails the OP_CHECKSIGVERIFY; an empty signature under
the add leaves a false top element; one element short gives the stack-size error; a five-byte count
gives the script-number error; a 6,000-byte signature under the add is accepted and a 6,001-byte one
exceeds the push value size limit.

## Twelve hundred generated leaves

Each case draws one to eight checks, each an OP_CHECKSIGVERIFY or an OP_CHECKSIGADD, with keys of
sizes the draft leaves unknown, so the verdict follows from the draft's rules alone. 1024 of the 1200
hold both opcodes in one leaf. Half push a key for every check, as the corpus's leaves do, and half
push one key and reach it again through the alt stack, which is what lets a leaf of several checks
reach the budget at all; that half is why 153 cases fail on witness weight, and in 87 of them the
check that takes the budget below zero is the OP_CHECKSIGADD. The implementation agrees with the
draft as I read it on all 1200: 467 accepted, 580 failing the OP_CHECKSIGVERIFY, 153 on witness weight, none differing.

## What the corpora do and do not detect

Three changes to the pinned interpreter, each rebuilt and the driver relinked for it, since a
statically linked driver otherwise carries the tree it was linked against. The first is the
exemption the question points at; the second and third are controls, the same kind of change where
the corpora do notice.

| change to the interpreter | draft's 200 | node's 168 | the four rows built here | 1200 generated |
|---|---|---|---|---|
| OP_CHECKSIGADD exempt from the budget | 0 differ | 0 differ | 1 of 4 differs | 106 of 1200 differ |
| OP_CHECKSIG and OP_CHECKSIGVERIFY exempt | 7 differ | 7 differ | 1 of 4 differs | 124 of 1200 differ |
| the 48-byte stateful charge raised to 250 | 1 differs | 1 differs | 0 differ | 0 differ |

Exempting OP_CHECKSIGADD from the budget changes the outcome of no row in either pinned corpus. The
same exemption applied to the other two opcodes is caught by seven rows in each (rows 36, 38, 40, 94,
132, 134 and 137 of the draft's file, the same seven spends at rows 36, 38, 40, 108, 157, 159 and 162
of the node's), and raising one charge to the value the draft's branch head now names is caught by
one (row 37). So the corpora do detect a budget charge that goes missing, and do detect a charge
whose value changes, for the two opcodes they place at the boundary; for the third they detect
nothing. The row built here that brings the budget to -1 at an OP_CHECKSIGADD catches the exemption
at once: the mutant accepts a spend the draft requires to fail.

The interpreter's source was restored byte for byte after the legs, checked against a copy taken
before them, and the pinned tree was rebuilt and rerun as the last word: 200 of 200 again.

Two limits of this measurement, stated plainly. The node's own vector suite was run green on the
pinned tree but was not rebuilt under the mutants, because relinking the test binary needs a heavy
build turn and eleven tasks were waiting for two; the driver runs those same rows with each row's own
flags, and the suite additionally varies the flag combinations, which cannot detect a charge that the
full-flag run misses, since without the 0xc2 flag the leaf is an unknown leaf version and the script
is not executed at all. And the exemption is a deliberate caricature: it says what the corpora would
not notice, not that any implementation has made that mistake.

## Prior work, and how this differs

The parent of this lead answered the same question from the node's side and recorded that no fixed
test was found running the two opcodes in one 0xc2 or P2MR leaf and that no node code depends on the
mix. This record answers the half it left open, the draft's own published 200 rows. It adds nothing
to the parent's reading of the tests: the parent already recorded both the t14 and t15 leaves and
the sigops-ratio leaves that put a charged OP_CHECKSIGADD at exactly 0 and -1 at leaf version 0xc0,
and a first version of the census here missed three of those five, which the parent had right.

FND-194798 holds the other half of this lead's question and holds it for this very file: no
budget-boundary, zero-budget or exhaustion row of test-vectors.json or of the node's corpus ends in
an OP_CHECKSIGADD on a 48- or 66-byte key, with the closest such row keeping 56 units of slack. It
is valid-narrower at informational with three reviewers, and one of those reviewers recorded that
the test-vectors.json part was the new part of it. So the boundary census below is not offered as a
discovery. It is that record's result reached a second time, by an independent decoding of the
same bytes, and the two agree row for row: the same twelve boundary rows and the same 19 rows
holding an add. The run against the pinned interpreter is a separate thing and settles a separate
point, that every row's recorded verdict is the verdict the implementation gives; it does not say
which opcode sits in a boundary leaf, and the exactly-0 standing of rows 37 and 39 rests on their
own comments against 38 and 40 failing one unit short. The opcode pair in one leaf, the gap this record claims, is asked by
neither FND-194798 nor its parent.

FND-202394 is the same family on the same two targets, a 0xc2 vector gap, but about key sizes under
OP_CHECKSIGVERIFY. FND-193262 names the missing standalone 32-byte-key rows, FND-191011 the missing
50-unit and 32-byte-key boundary rows, FND-196756 the missing stateful-to-stateless pair in one
leaf, FND-189181 the missing empty-signature and tight-budget rows by key size, FND-189518 the
missing wrong-signature row in an unneeded OP_CHECKSIGADD slot, and FND-196388 the missing one-byte
signature at the 160 and 750 boundary. None of them asks after the opcode pair in one leaf.

FND-190045 is the nearest, and was found through the parent record's own summary line. Of the
records in this family it went furthest without the upstream code: it ran a model of the charge
rules over all 168 entries of the node's corpus, 29 rule mutations, a stub checker and 20,000
generated spends. What it did not do, and says it did not do, is build or run the upstream tree. It
says that
all 168 entries of the node's corpus still pass if a 32-byte key in a 0xc2 leaf costs 49 or 51, if
OP_CHECKSIGADD costs nothing, or if an empty signature is charged. That claim is not repeated here.
Two things about it were open, and this record closes one of them and only one. The first is that no
upstream code was built or run: here the pinned node was built and both corpora were put through its
own interpreter, and the exemption of OP_CHECKSIGADD from the budget was compiled into that
interpreter and run, leaving 200 of 200 and 168 of 168 rows unchanged, as it says. The second is its
assumption that other tests of the merged tree, among them the inherited Taproot tests and any fuzz
target, may cover some of the rules it lists. That one is not settled here, and the census cuts the
other way: the inherited Taproot tests do spend a mixed verify-and-add leaf at exactly 0 and -1,
though at leaf version 0xc0 and its flat charge, so they pin the shape without pinning the 0xc2
charge table. Those tests were read, not run, and no fuzz target was run at all.

## Reproduction

Every script is plain Python 3 or POSIX shell using only the standard library, run with `python3 -I`
on the pinned files as data; the build and the mutants run in a container with no network.

- `vectors.py` — decodes all 200 witnesses and prints the opcode shapes, leaf versions and budgets.
- `matrix.py` — the coverage matrix: opcode against key size, empty signature and boundary.
- `tests_census.py` — every `CScript(...)` in the functional tests, taken whole by balancing the
  parentheses of the call.
- `bounded.py` — the sweep of checks against annex length for the boundary family.
- `port.py` — the two index-width rules against every stateful signature in the three corpora.
- `claims.py` — the draft's own account of its corpus, counted from the bytes.
- `refute.py` — the attack on this record's own claim: every byte of every leaf script scanned for
  both opcode bytes, pushed data included, and each hit resolved.
- `variants.py` — the same question asked of every pair of check opcodes in all three corpora.
- `fill.py`, `misuse.py`, `limits.py`, `fuzz.py` — the rows that fill the gap, the misuse rows, the
  limit sweeps and 1200 generated mixed-opcode leaves, each with the verdict the draft requires.
- `driver.cpp`, `build.sh`, `mutants.sh` — the rows put to the pinned interpreter, and the mutation
  legs.


