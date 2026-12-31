---
id: FND-270242
type: finding
title: P-521 comb entries are 132 bytes in the text but 144 or 176 bytes as stored limbs
summary: No comb table caches 4-coordinate tangent states; entries hold (x, 2y). The stated 132-byte P-521 entry (33 KiB for 256) is two 66-byte coordinates, but stored field-limb entries are 144 bytes (18 words) or 176 bytes (22 words, IFMA), so the table is 36 or 44 KiB, not 33 KiB.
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
task: TASK-141236
lease: LSE-311992
finding_type: discrepancy
claim: In notes/000002-fast-p521-p384/writeup/05-fixed-base.md, lines 43 and 219 give a stored P-521 comb entry as 132 bytes (33 KiB for 256 entries, 29 KiB for 224), but the P-521 field-limb table entries declared in the linked C and Rust implementations are 18 words (144 bytes) on portable, mulx, avx2, neon and sve and 22 words (176 bytes) on ifma/ifma128; 256 entries therefore occupy 36 or 44 KiB, and 224 occupy 31.5 or 38.5 KiB. No comb table caches the four-coordinate 4M+3S tangent state, so no tangent entry overhead is present.
targets:
- SPC-anthropic-000002-field-uarch
- SPC-anthropic-000002-implementations
claimed_severity: informational
assumptions:
- The 132-byte figure at writeup/05-fixed-base.md lines 43 and 219 is presented as the stored P-521 table entry size, because line 259 says entries store (x, 2y) in field limbs and line 187 gives the stored-table total as 36 to 81 KiB.
- The finding concerns the stated footprint and the table entry widths declared by the P-521 field implementations; it does not assert a runtime memory-safety or constant-time failure.
evidence: 'PIN-R4-anthropic-000002, commit a9d52cd52f439085d5bcb306a8c318cd258878e9. writeup/05-fixed-base.md (blob 34333e7c0d35ed29bdd7503c1fce200ef8ac1aa5): L43 ''256 entries of 132 bytes'' and 29 KiB, L219 ''96 or 132 bytes per entry'' and ''144 to 528 KiB'', L187 ''36 to 81 KiB'', L249-259 layouts and ''(x, 2y) in field limbs''. code/small/c/p521.c (blob a4c9b2960cb4f013a987d92b1a519449748b3ed6) L1-5 gives nine limbs; L112 declares portable entry 18 words, L125 and L142 the mulx table entry 18 words. code/small/c/machine.h (blob a4b57187e436092c2248ff9d4e7db822d248d0ee) L163-164 says unit and entry are words. code/small/c/comb.c (blob d1f667ddd37122e12f636026ca35b0c386c6bcd9) L96 divides table offsets by field->entry; curve.c (blob 77f6e352795b4ba10a3fc11ebe064042ee95d467) L719 allocates entry words per point. P-521 backend entries: code/small/c/avx2.c (blob 26932a564a3c1186557d60a7ce9595326691929f) L50-53 makes entry 2*9=18 words; code/small/c/ifma.c (blob 952ac5be7c848e465042deb15b7ce942f7bbba0b)
  L52-58 makes entry 2*11=22 words for ifma and ifma128; code/small/c/neon.c (blob 5ad70a88e1c16ace5971a4bca01c25f29a252bc5) L59-61 gives sve/neon entry 18 words; code/small/rust/src/field.rs (blob 29fa8ad46985e75d88c368fdbf737e4b7d7c51ac) L73-79 gives 22 for narrow/ifma and 18 for avx2/mulx/sve/neon/portable; go/p521.go (blob d1025e81ce0b92d781a9baf378fc2008d3a46daa) L182 indexes a P-521 table entry at 18 words. writeup/08-verification.md (blob 5734047e4daccb69005590f9b812ef7bdb140f02) L116 already records 227 P-521 entries of 144 bytes. Commands: python3 check_sizes.py (in the work folder) parses these declarations and prints 144/176 bytes per P-521 entry; 256*132=33792 B=33 KiB, 256*144=36864 B=36 KiB, 256*176=45056 B=44 KiB; 224*132=29568 B=28.875 KiB, 224*144=32256 B=31.5 KiB, 224*176=39424 B=38.5 KiB. Multiplying the L249-253 point counts by the declared word entries gives 36.00 KiB (P-384 avx2/ifma 288*128 B) to 81.00 KiB (P-384 mulx/words 864*96 B), matching L187 and confirming that
  L43/L219 use a different 132-byte convention. Tangent check: writeup/02-doubling.md (blob ae2688e09b37ff89f0d839b59900c8caad6a2f75) L12, L24-25 and L61-67 describe tangent state only in doubling routines between additions; writeup/05-fixed-base.md L5 and L259 and code/small/c/words.h L16-36 and go/p521.go L180-198 store two-coordinate (x, 2y) entries with no Z. check_sizes.py also prints hypothetical tangent-entry overhead: four coordinates per entry double the bytes; three coordinates plus one shared Z per table add half the bytes per entry plus one field element per table.'
finder_confidence: 0.92
prior_art: GRV-171571 read the same writeup/05-fixed-base.md blob and accepted L43/L219's 96/132-byte entries as byte-packed with no padding, but it explicitly did not read the code or generator files (record lines 43-46). It therefore left open the stored entry widths; this check uses the C, Rust and Go field declarations and the chapter's own 36 to 81 KiB totals to show that P-521 stored entries are 144 or 176 bytes, not 132, and that no comb table stores the four-coordinate tangent state.
follow_ups:
- title: Do stored 144- and 176-byte P-521 entries shift the cache-eviction thresholds?
  question: In notes/000002-fast-p521-p384/writeup/05-fixed-base.md, lines 187-197 report optimum table sizes and eviction thresholds, while lines 43 and 219 use 132 bytes per P-521 entry; if P-521 entries are instead laid out as the 18-word (144-byte) or 22-word (176-byte) fields of notes/000002-fast-p521-p384/code/small/c/p521.c line 112 and notes/000002-fast-p521-p384/code/small/rust/src/field.rs lines 73-79, do the reported optimum table sizes and eviction thresholds change?
  why: Those thresholds guide table choices for cold-cache signing; if the benchmark layouts were sized from 132-byte entries, the real footprint is up to 44 bytes per entry larger and the optimum could move to a smaller layout.
  targets:
  - SPC-anthropic-000002-field-uarch
  - SPC-anthropic-000002-implementations
  severity_guess: informational
  suggested_kind: lead-research
- title: Which P-521 batch layouts exceed the quoted 144-to-528 KiB footprint?
  question: In notes/000002-fast-p521-p384/writeup/05-fixed-base.md line 219, eight batch layouts with 96 or 132 bytes per entry are said to occupy 144 to 528 KiB; when P-521 entries use the 18-word (144-byte) or 22-word (176-byte) field tables of notes/000002-fast-p521-p384/code/small/c/p521.c line 112 and notes/000002-fast-p521-p384/code/small/c/ifma.c lines 52-58, which of those eight layouts exceed the quoted upper bound and by how much?
  why: The range is used to judge memory budgets for shared-scan batches; the corrected per-layout footprints determine whether each layout still fits its intended cache budget.
  targets:
  - SPC-anthropic-000002-field-uarch
  - SPC-anthropic-000002-implementations
  severity_guess: informational
  suggested_kind: lead-research
pins:
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/05-fixed-base.md
  blob: 34333e7c0d35ed29bdd7503c1fce200ef8ac1aa5
  lines: 43-43
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/05-fixed-base.md#L43-L43
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/05-fixed-base.md
  blob: 34333e7c0d35ed29bdd7503c1fce200ef8ac1aa5
  lines: 219-219
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/05-fixed-base.md#L219-L219
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/05-fixed-base.md
  blob: 34333e7c0d35ed29bdd7503c1fce200ef8ac1aa5
  lines: 187-187
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/05-fixed-base.md#L187-L187
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/05-fixed-base.md
  blob: 34333e7c0d35ed29bdd7503c1fce200ef8ac1aa5
  lines: 249-259
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/05-fixed-base.md#L249-L259
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/p521.c
  blob: a4c9b2960cb4f013a987d92b1a519449748b3ed6
  lines: 1-5
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/p521.c#L1-L5
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/p521.c
  blob: a4c9b2960cb4f013a987d92b1a519449748b3ed6
  lines: 112-142
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/p521.c#L112-L142
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/machine.h
  blob: a4b57187e436092c2248ff9d4e7db822d248d0ee
  lines: 160-171
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/machine.h#L160-L171
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/ifma.c
  blob: 952ac5be7c848e465042deb15b7ce942f7bbba0b
  lines: 52-58
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/ifma.c#L52-L58
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/avx2.c
  blob: 26932a564a3c1186557d60a7ce9595326691929f
  lines: 50-53
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/avx2.c#L50-L53
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/neon.c
  blob: 5ad70a88e1c16ace5971a4bca01c25f29a252bc5
  lines: 59-61
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/neon.c#L59-L61
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/rust/src/field.rs
  blob: 29fa8ad46985e75d88c368fdbf737e4b7d7c51ac
  lines: 73-79
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/rust/src/field.rs#L73-L79
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/go/p521.go
  blob: d1025e81ce0b92d781a9baf378fc2008d3a46daa
  lines: 180-198
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/go/p521.go#L180-L198
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/08-verification.md
  blob: 5734047e4daccb69005590f9b812ef7bdb140f02
  lines: 116-116
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/08-verification.md#L116-L116
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/02-doubling.md
  blob: ae2688e09b37ff89f0d839b59900c8caad6a2f75
  lines: 12-12
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/02-doubling.md#L12-L12
links:
- type: about
  target: SPC-anthropic-000002-field-uarch
- type: cites
  target: GRV-171571
---

# P-521 comb entries are 132 bytes in the text but 144 or 176 bytes as stored limbs

## What the text says

The fixed-base chapter says four P-521 tables of seven teeth occupy 33 KiB as 256 entries of 132 bytes, that a six-tooth variant fits into 29 KiB, and that eight batch layouts use 96 or 132 bytes per entry and occupy 144 to 528 KiB. It also says each entry stores (x, 2y) in field limbs, and gives stored tables as 36 to 81 KiB in total.

## The issue

This is a documentation discrepancy. The linked C and Rust P-521 fields store an element in nine 64-bit words, so an (x, 2y) table entry is 18 words, 144 bytes; the IFMA and narrow fields use 11 words per element, so 22 words, 176 bytes. The 132 bytes are two 66-byte big-endian coordinates, not a stored limb entry. Thus 256 entries occupy 36 KiB, or 44 KiB with IFMA, not 33 KiB; 224 entries occupy 31.5 KiB or 38.5 KiB, not 29 KiB, and the batch figures are understated in proportion.

## Does it matter

A reader sizing tables against a cache budget, or comparing the P-521 layout with the P-384 routine, undercounts P-521 table memory by 12 or 44 bytes per entry. No key, signature, or constant-time property changes.

## What would fix it

State the stored entry size for each backend, or say that 132 bytes is the big-endian coordinate width rather than a field-limb table footprint, and correct the 33, 29, and 144-to-528 KiB figures.

## Words I introduce

None.

# TASK-141236 / LSE-311992 — working notes

Baseline R4. Pin: `PIN-R4-anthropic-000002`, anthropics/crypto-notes at
`a9d52cd52f439085d5bcb306a8c318cd258878e9`. Outcome: **finding**
(documentation discrepancy on the P-521 entry byte count).

## 1. Direct answer to the lead's question

**Are tangent coordinates (X, N, Z, L) ever materialized in fixed-base comb
precomputation tables, or only in transient doubling chains?**

They are not materialized in the comb tables. Every stored comb entry is a
two-element `(x, 2y)` point with no `Z`:

- `writeup/05-fixed-base.md` (blob `34333e7c0d35ed29bdd7503c1fce200ef8ac1aa5`)
  L5: every one of the entries is affine.
- Same file L259: "Each entry stores $(x,2y)$ in field limbs, in affine form
  for $G$ and the per-key tables and at a random scale for an ECDH peer."
- `writeup/02-doubling.md` (blob `ae2688e09b37ff89f0d839b59900c8caad6a2f75`)
  L12: the routines that compute a whole `[k]P` in assembly on some cores
  double in tangent coordinates **wherever additions come between the
  doublings**. L24-25 and L61-67 give the four-coordinate tangent state
  `(X,N,Z,L)` and the 4M+3S updates. Thus the tangent state is transient
  between additions/doublings, not a table-entry representation.
- The C shared machine's `SCAN`/`pick`/`put` paths store two elements per
  entry (`code/small/c/words.h` L16-36; `code/small/c/machine.h` L160-171;
  `code/small/c/comb.c` L96, L266-270; `code/small/c/curve.c` L719-725).
  `code/small/c/p521.c` L112 has `unit=9, entry=18` words, i.e. two 9-word
  elements. The Go table uses `t[18*int(digit>>1):]` and splits it into
  `element521` x and y (`go/p521.go` L180-198). Rust likewise has no third
  table coordinate (`code/small/rust/src/field.rs` L64-80).

So the actual stored-table overhead of tangent coordinates is **zero**: no
shipped comb caches the fourth coordinate, and the "2x L1D table bloat" does
not occur in these tables.

### If one nevertheless cached tangent state in a comb table

A tangent state is four field elements `(X,N,Z,L)` versus two for `(x,2y)`.
There are two byte counts because the chapter's common-denominator tables
allow one `Z` to be shared by a table:

| field layout | affine entry `(x,2y)` | 4 coords, own `Z` per entry | 3 coords `(X,N,L)` + one shared `Z` per table |
|---|---:|---:|---:|
| P-384 12 words (96 B) | 96 B | 192 B (+96, +100%) | 144 B (+48, +50%) + 48 B/table |
| P-384 16 words (128 B) | 128 B | 256 B (+128, +100%) | 192 B (+64, +50%) + 64 B/table |
| P-521 18 words (144 B) | 144 B | 288 B (+144, +100%) | 216 B (+72, +50%) + 72 B/table |
| P-521 22 words (176 B) | 176 B | 352 B (+176, +100%) | 264 B (+88, +50%) + 88 B/table |

The shared-`Z` case follows from the common-denominator property used in the
chapter (L51: affine entries are added over a common denominator that is never
inverted; L259 says peer tables are held at a random scale). At affine scale
`Z=1` the same three stored elements suffice, with `Z` implicit. If a
hypothetical table instead uses the external 66-byte big-endian coordinate
width (the basis of the 132-byte figure), four coordinates are 264 B (+132)
and three plus a shared `Z` are 198 B (+66) plus 66 B/table. None of these
tangent layouts is implemented in the pinned comb tables.

## 2. Defect found: P-521 comb entry byte count

The fixed-base chapter gives two different byte conventions for P-521 tables
without saying so.

Pinned text:

- `writeup/05-fixed-base.md` L43: "On P-521, four tables of seven teeth occupy
  33 KiB (256 entries of 132 bytes). If one of them is given six teeth, the
  tables fit into 29 KiB and the comb adds 78 points."
- Same file L219: "their tables, with 96 or 132 bytes per entry, occupy 144 to
  528 KiB."
- Same file L187: stored tables of `G` read under secret scalars occupy
  "36 to 81 KiB" in the programs.
- Same file L259: entries store `(x,2y)` **in field limbs**.
- `writeup/08-verification.md` (blob `5734047e4daccb69005590f9b812ef7bdb140f02`)
  L116: 32 KiB hold 227 P-521 entries of **144 bytes**.

Why 132 is not a stored field-limb entry:

- `code/small/c/p521.c` (blob `a4c9b2960cb4f013a987d92b1a519449748b3ed6`)
  L1-5: an element is nine limbs; L112 portable `fastp_field521` has
  `unit=9, entry=18`; L125 and L142 mulx table entry is 18 words (144 B).
- `code/small/c/machine.h` (blob `a4b57187e436092c2248ff9d4e7db822d248d0ee`)
  L163-164: `unit` and `entry` are counts of words; `uint64_t` tables mean
  18 words = 144 B.
- `code/small/c/comb.c` (blob `d1f667ddd37122e12f636026ca35b0c386c6bcd9`)
  L96 divides table offsets by `field->entry`; `code/small/c/curve.c` (blob
  `77f6e352795b4ba10a3fc11ebe064042ee95d467`) L719 allocates
  `f->entry << (teeth-1)` words per table.
- P-521 backends:
  - `code/small/c/avx2.c` (blob `26932a564a3c1186557d60a7ce9595326691929f`)
    L50-53: `FIELD(521, 9)` gives `entry = 2*9 = 18` words = 144 B.
  - `code/small/c/ifma.c` (blob `952ac5be7c848e465042deb15b7ce942f7bbba0b`)
    L52-58: `FIELD(521, 11)` gives `entry = 2*11 = 22` words = 176 B for
    ifma and ifma128 (narrow).
  - `code/small/c/neon.c` (blob `5ad70a88e1c16ace5971a4bca01c25f29a252bc5`)
    L59-61: sve and neon entry 18 words = 144 B.
  - `code/small/rust/src/field.rs` (blob
    `29fa8ad46985e75d88c368fdbf737e4b7d7c51ac`) L73-79: P-521 narrow/ifma
    entry 22 words, the other P-521 entries 18 words.
  - `go/p521.go` (blob `d1025e81ce0b92d781a9baf378fc2008d3a46daa`) L182:
    table entry indexed at 18 words = 144 B.
- `writeup/08-verification.md` L116 independently gives 144 B for a P-521
  field table entry.
- The fixed-base chapter's own L187 range only closes with these word widths:
  `P-384 avx2/ifma: 288 * 128 B = 36 KiB`; `P-384 mulx/words:
  864 * 96 B = 81 KiB`; P-521 layouts are 58.5-72 KiB. That is exactly
  36 to 81 KiB.

Arithmetic (recomputed by `check_sizes.py`):

| table | 132 B/entry | 144 B/entry | 176 B/entry |
|---|---:|---:|---:|
| 4 tables x 7 teeth (256 entries) | 33,792 B = 33 KiB | 36,864 B = 36 KiB | 45,056 B = 44 KiB |
| 3 tables x 7 + 1 x 6 teeth (224 entries) | 29,568 B = 28.875 KiB | 32,256 B = 31.5 KiB | 39,424 B = 38.5 KiB |

`fastp.h` L3 explains 132: "Integers are big-endian in 48 or 66 bytes (the
size of the curve)." So `132 = 2*66` is the serialized coordinate width, not
the stored limb entry width. P-384 happens to agree because 48 B is also 6
words; P-521 does not because 66 B is not 9 words (72 B). The chapter's P-521
figures therefore understate stored entries by 12 B (18-word layouts) or 44 B
(IFMA/narrow), and the 33/29 KiB figures by 3/2.5 KiB (or 11/9.5 KiB with
IFMA).

This is a documentation/footprint discrepancy only. No key, signature,
constant-time or field-arithmetic property changes.

## 3. Prior record and relationship

`GRV-171571` (one of the required prior records) read the same
`writeup/05-fixed-base.md` blob and accepted L43/L219's 96/132-byte entries as
byte-packed with no padding. Its `what_was_tried` explicitly says it did not
read the code or generator files (record L43-46) and makes no claim about
actual limb widths. Therefore it leaves the stored entry width open and does
not report this discrepancy. This check reads the pinned field declarations
and the chapter's own L187/L249-253 totals; it also confirms the lead's
tangent premise that no comb table stores the four-coordinate state.

Record reads: `GRV-171571`, `FND-230972`, `FND-231129`, `FND-232069`,
`FND-235130`, `FND-262462`.

## 4. Reproducibility and boundary

`check_sizes.py` (in this folder) parses the pinned declarations and prints:

- P-521 portable/mulx/avx2/neon/sve/Rust/Go entries: 18 words = 144 B;
  C/Rust IFMA/narrow entries: 22 words = 176 B.
- 256 entries: 33/36/44 KiB; 224 entries: 28.875/31.5/38.5 KiB.
- L249-253 layout totals: P-384 48, 81, 36, 36, 68, 81 KiB; P-521 60.75,
  72, 72, 60.5, 58.5 KiB; range 36.00 to 81.00 KiB, matching L187.
- Hypothetical tangent-entry overhead in the table above.

Run:

```
python3 check_sizes.py \
  PIN-R4-anthropic-000002 notes/000002-fast-p521-p384
```

Blob hashes used (git hash-object of the pinned files):

```
writeup/05-fixed-base.md   34333e7c0d35ed29bdd7503c1fce200ef8ac1aa5
writeup/02-doubling.md     ae2688e09b37ff89f0d839b59900c8caad6a2f75
writeup/08-verification.md 5734047e4daccb69005590f9b812ef7bdb140f02
code/small/c/p521.c        a4c9b2960cb4f013a987d92b1a519449748b3ed6
code/small/c/p384.c        203b3639331f1ec28a9e2c2935f8045c48b91d1d
code/small/c/machine.h     a4b57187e436092c2248ff9d4e7db822d248d0ee
code/small/c/comb.c        d1f667ddd37122e12f636026ca35b0c386c6bcd9
code/small/c/curve.c       77f6e352795b4ba10a3fc11ebe064042ee95d467
code/small/c/avx2.c        26932a564a3c1186557d60a7ce9595326691929f
code/small/c/ifma.c        952ac5be7c848e465042deb15b7ce942f7bbba0b
code/small/c/neon.c        5ad70a88e1c16ace5971a4bca01c25f29a252bc5
code/small/rust/src/field.rs 29fa8ad46985e75d88c368fdbf737e4b7d7c51ac
go/p521.go                 d1025e81ce0b92d781a9baf378fc2008d3a46daa
go/comb.go                 18e0381e0fa959faf3b7ea610b736f5e24b7b10f
```

No code was compiled or executed from the pin; `check_sizes.py` only reads
pinned text and does integer arithmetic. No timing, cache simulation, or
runtime measurement was attempted. The boundary is static source declaration
plus chapter arithmetic.

## 5. Follow-up questions filed

1. Whether the reported cache-eviction thresholds at `05-fixed-base.md`
   L187-197 change once P-521 table layouts are counted with 144/176-byte
   entries. The current note only proves the footprint undercount, not any
   measured threshold shift.
2. Which of the eight batch layouts at L219 exceed the quoted 144-528 KiB
   upper bound when P-521 entries are 144 or 176 bytes. The chapter gives only
   the combined range, not each layout's entry count, so this remains open.


## Script check_sizes.py

```python
#!/usr/bin/env python3
"""Recompute the P-384/P-521 comb entry and table sizes cited in answer.json.

Usage: python3 check_sizes.py [path-to-notes/000002-fast-p521-p384]
The default is the R4 pin used for LSE-311992.  All inputs are read-only.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else
    "pins/anthropics--crypto-notes-a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384")
WORD = 8
KIB = 1024

def text(rel):
    return (ROOT / rel).read_text()

# P-521 portable, mulx, neon, sve: element 9 words, table entry 18 words.
p521 = text("code/small/c/p521.c")
assert "#define LIMBS 9" in p521
assert re.search(r"fastp_field521 = \{[^}]*?, 9, 18,", p521)
assert re.search(r"fastp_mulx521 = \{[^}]*?, 12, 18,", p521)
for name in ("sve521", "neon521"):
    assert re.search(r"fastp_%s = \{[^}]*?, 9, 18," % name, text("code/small/c/neon.c"))
# P-521 AVX2: 2 * 9 planes = 18 words.  IFMA and narrow: 2 * 11 limbs = 22 words.
assert "FIELD(521, 9)" in text("code/small/c/avx2.c")
assert "FIELD(521, 11)" in text("code/small/c/ifma.c")
# P-384 portable/mulx: 12 words; AVX2/IFMA/narrow/NEON/SVE entries 16 words.
p384 = text("code/small/c/p384.c")
assert re.search(r"fastp_field384 = \{[^}]*?, 6, 12,", p384)
rust = text("code/small/rust/src/field.rs")
for kind, entry in [("Ifma521", 22), ("Avx2521", 18), ("Mulx521", 18),
                    ("Sve521", 18), ("Neon521", 18), ("P521", 18),
                    ("Ifma384", 16), ("Avx2384", 16), ("Mulx384", 12),
                    ("Sve384", 16), ("Words384", 12), ("P384", 12)]:
    m = re.search(r"Kind::%s,\s*\d+,\s*(\d+)," % kind, rust)
    assert m and int(m.group(1)) == entry, (kind, m and m.group(1))
assert "t[18*int(digit>>1):]" in text("go/p521.go")

# §5 prose values.
w5 = text("writeup/05-fixed-base.md")
assert "256 entries of 132 bytes" in w5
assert "If one of them is given six teeth, the tables fit into 29 KiB" in w5
assert "96 or 132 bytes per entry" in w5 and "144 to 528 KiB" in w5
assert "36 to 81 KiB" in w5 and "Each entry stores $(x,2y)$ in field limbs" in w5
assert "227 entries" in text("writeup/08-verification.md") and "144 bytes" in text("writeup/08-verification.md")

# P-521 table entry sizes, from the pinned field declarations.
entries = {
    "C portable (9x64 limbs)": 18 * WORD,
    "C mulx (9 limbs, 18-word table entry)": 18 * WORD,
    "C avx2 (18 planes)": 18 * WORD,
    "C ifma/ifma128 (22 limbs)": 22 * WORD,
    "C neon/sve (9 limbs)": 18 * WORD,
    "Rust portable/mulx/avx2/neon/sve": 18 * WORD,
    "Rust ifma/narrow": 22 * WORD,
    "Go portable": 18 * WORD,
}
print("P-521 entry bytes by pinned backend:")
for k, v in entries.items():
    print("  %-42s %3d words? -> %d bytes" % (k, v // WORD, v))

print("\nFour tables of seven teeth (256 entries):")
for b in (132, 144, 176):
    total = 256 * b
    print("  %3d B/entry -> %6d B = %.3f KiB (%.0f KiB)" % (b, total, total / KIB, total / KIB))
print("Three seven-tooth and one six-tooth (224 entries):")
for b in (132, 144, 176):
    total = 224 * b
    print("  %3d B/entry -> %6d B = %.3f KiB" % (b, total, total / KIB))

# §5 stored-table layouts: (curve, backend, points, entry bytes).
layouts = [
    ("P-384", "portable", 512, 96), ("P-384", "mulx", 864, 96),
    ("P-384", "avx2", 288, 128), ("P-384", "ifma/ifma128", 288, 128),
    ("P-384", "neon/sve", 544, 128), ("P-384", "words", 864, 96),
    ("P-521", "portable", 432, 144), ("P-521", "mulx", 512, 144),
    ("P-521", "avx2", 512, 144), ("P-521", "ifma/ifma128", 352, 176),
    ("P-521", "neon/sve", 416, 144),
]
print("\nStored-table totals using these entries (§5 lines 249-253):")
totals = []
for curve, backend, points, entry in layouts:
    n = points * entry
    totals.append(n)
    print("  %-5s %-13s %3d points x %3d B = %6d B = %6.2f KiB" % (curve, backend, points, entry, n, n / KIB))
print("  range %.2f to %.2f KiB (chapter says 36 to 81 KiB)" % (min(totals) / KIB, max(totals) / KIB))

# Hypothetical tangent coordinates.  Four coordinates with a per-entry Z double
# the entry; three coordinates with one shared Z per table add half an entry
# plus one element per table.
print("\nHypothetical tangent-state entry overhead relative to two-element affine entries:")
for label, b in [("P-384 12 words", 96), ("P-384 16 words", 128),
                 ("P-521 18 words", 144), ("P-521 22 words", 176)]:
    print("  %-16s 4 coords/entry: %3d B (+%3d, +100%%); 3 coords + shared Z/table: %3d B (+%3d, +50%%) + %d B/table"
          % (label, 2*b, b, 3*b//2, b//2, b//2))
```
