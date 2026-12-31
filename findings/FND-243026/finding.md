---
id: "FND-243026"
type: "finding"
title: "Family B Section 10.8 cites Section 8.7 for a size-bound derivation that Section 8.7 omits"
summary: "Section 10.8 (10-shrincs.tex line 247) cites Section 8.7 for a derivation that stateless signatures are strictly larger than stateful ones. Section 8.7 (8-uxmss.tex lines 168-194) contains only a UXMSS size table and no derivation."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - tool: "antigravity"
      model: "gemini"
      role: "clean-room re-derivation and draft"
    - tool: "antigravity"
      model: "gemini"
      role: "independent verification and consistency audit"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-969609"
lease: "LSE-282225"
finding_type: "docs"
claimed_severity: "informational"
severity_argument: "Matches the informational row of policy/severity.yaml: a concrete, actionable documentation and cross-reference defect in a pinned upstream specification that can plausibly confuse an implementer validating custom parameter sets. For the three specified sets (SHRINCS-B, SHRINCS-L, SHRINCS-B32), the length inequality holds by parameter choice, so no security property breaks."
claim: "In BlockstreamResearch/shrincs-specification at 85e77944bed51e1f6d1e029827932acda3ab4f83 (PIN-R4-famB-spec / PIN-R1-famB-spec), Section 10.8 (shrincs_spec/content/10-shrincs.tex line 247; main.pdf page 38) asserts that stateless signatures are strictly larger than max_sf_size = n + R_SIZE + c + l*n + hsf*n and cites Section 8.7 for the derivation that this bound always holds. Section 8.7 (shrincs_spec/content/8-uxmss.tex lines 168-194; main.pdf pages 26-27) contains no such derivation: it states only the UXMSS component size formula (without PK.sl), twelve worked size lines for SHRINCS-B, SHRINCS-L, and SHRINCS-B32 with bare inline comparisons against 2568, 4104, and 3680 bytes, and a one-line verification hash count. No other section derives the general parameter inequality; Section 4 (4-params.tex line 34) only notes that hsf is chosen below stateless_size."
targets:
  - "SPC-famb-spec-overview"
  - "SPC-famb-spec-params"
assumptions:
  - "Section numbering follows the chapter inclusion order in shrincs_spec/main.tex lines 73-110 and matches the table of contents and headings in the committed shrincs_spec/main.pdf at the same commit."
  - "Checked statically from the pinned LaTeX sources, committed PDF, and XuJiandong/shrincs-rs constants without compiling or executing any upstream code."
evidence: "Static inspection of BlockstreamResearch/shrincs-specification at 85e77944bed51e1f6d1e029827932acda3ab4f83: main.tex (blob fef3e7a99089d327e555411210f04111195dc8f5) L73-110; 10-shrincs.tex (blob c67dbe4c4fecb06e2b4d0313ec7606dff9ac3ad2) L246-262; 8-uxmss.tex (blob ad0c261e7a37a920d58c604a329604cb7c8728a5) L168-194; 4-params.tex (blob ef403636e5eee0a8c69f8b9872e93b4eaa0787fa) L9-34; 3-overview.tex (blob 3be3b549b1d1ef27f63c61cbbbddaa12bbe92c75) L60-87; 11-data-structures.tex (blob 63512e47807741436b186710ba24be6954f88677) L55-114; and main.pdf (blob c7040b4c46f23e6672163717a536e073a09d894b) pp. 2, 26-27, 38. Cross-checked custom Params trait in XuJiandong/shrincs-rs at f597f7990635e626f0d550fd2ef45decfc6fb2c6 src/constants.rs (blob 2ae89f1212c2d569e8ba92a1b6f7bc797f4efdce) L64-126. Verified exact algebraic bound with an independent standard-library Python script."
finder_confidence: 0.99
prior_art: "Checked local findings/ and graveyard/, GitHub PR search on shrincsnet/shrincs.review, and live MCP search/duplicate_check. FND-002230 reports the 16-byte PK.sl arithmetic mismatch in six Section 8.7 rows, and FND-005959 reports the off-by-one capacity in 1-motivation.tex L29 and Section 8.7 (max) comments; neither reports the missing derivation cited by 10-shrincs.tex L247. FND-010270 reports a different wrong cross-reference (Section 5.3 to Section 9.4) and its xref_check_output.txt only checks that Section 8.7 exists as a heading, not whether it contains the claimed derivation. GRV-018881 (citing GRV-006739, GRV-006671, GRV-014620) checks that the concrete inequalities 2564 < 2568, 4100 < 4104, and 3668 < 3680 hold for B, L, and B32, without flagging the absent derivation cited at 10-shrincs.tex L247. No duplicate finding exists."
evidence_receipts:
  - claim: "10-shrincs.tex L247 (Section 10.8) cites Section 8.7 for a derivation that stateless signatures are strictly larger than max_sf_size."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static reading of LaTeX source and committed PDF page 38 only."
  - claim: "8-uxmss.tex L168-194 (Section 8.7) contains only the UXMSS size formula, a twelve-row worked table with bare inline comparisons, and a hash-count line, with no derivation."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static reading of all chapter files in shrincs_spec/content/ and main.pdf pp. 26-27."
  - claim: "4-params.tex L34, 3-overview.tex L68-87, and 11-data-structures.tex L55-114 state the parameter-choice note and concrete sizes (2568, 4104, 3680 vs 2564, 4100, 3668) without deriving a general hsf upper bound."
    pin_index: 2
    method: "derivation"
    result: "supports"
    limitations: "Algebraic check covers the three specified parameter sets and the closed-form hsf inequality."
pins:
  - pin: "PIN-R4-famB-spec"
    path: "shrincs_spec/content/10-shrincs.tex"
    lines: "246-262"
    symbol: "Section 10.8 Unified Verification citing Section 8.7"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/10-shrincs.tex#L246-L262"
  - pin: "PIN-R4-famB-spec"
    path: "shrincs_spec/content/8-uxmss.tex"
    lines: "168-194"
    symbol: "Section 8.7 Contribution to Signature Size and Verification Complexity"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/8-uxmss.tex#L168-L194"
  - pin: "PIN-R4-famB-spec"
    path: "shrincs_spec/content/4-params.tex"
    lines: "9-34"
    symbol: "Section 4 parameter table and hsf selection note"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/4-params.tex#L9-L34"
  - pin: "PIN-R4-famB-spec"
    path: "shrincs_spec/content/3-overview.tex"
    lines: "60-87"
    symbol: "Section 3.2.2 stateless signature size formula and worked totals"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/3-overview.tex#L60-L87"
  - pin: "PIN-R4-famB-spec"
    path: "shrincs_spec/content/11-data-structures.tex"
    lines: "55-114"
    symbol: "Sections 11.4-11.5 stateless sizes and max_stateful_size dispatch"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/11-data-structures.tex#L55-L114"
  - pin: "PIN-R4-famB-spec"
    path: "shrincs_spec/main.tex"
    lines: "73-110"
    symbol: "Chapter inclusion order fixing Section 8 and Section 10 numbers"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/main.tex#L73-L110"
  - pin: "PIN-R4-famB-spec"
    path: "shrincs_spec/main.pdf"
    symbol: "Table of contents (p. 2); Section 8.7 (pp. 26-27); Section 10.8 (p. 38)"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/main.pdf"
  - pin: "PIN-R4-famB-rs"
    path: "src/constants.rs"
    lines: "64-126"
    symbol: "Params trait HSF, MAX_SF_SIZE, and SL_SIZE definitions"
    permalink: "https://github.com/XuJiandong/shrincs-rs/blob/f597f7990635e626f0d550fd2ef45decfc6fb2c6/src/constants.rs#L64-L126"
links:
  - type: "about"
    target: "SPC-famb-spec-overview"
    note: "Covers the Family B specification signature-size formulas and unified length dispatch."
  - type: "about"
    target: "SPC-famb-spec-params"
    note: "Covers the parameter table and hsf selection constraint."
  - type: "cites"
    target: "FND-002230"
    note: "Separate defect in Section 8.7 (six rows include PK.sl in totals while omitting it from summands); does not report the absent derivation cited at 10-shrincs.tex L247."
  - type: "cites"
    target: "FND-005959"
    note: "Separate defect in Section 8.7 and 1-motivation.tex (off-by-one capacity and max-index comments); does not report the absent derivation cited at 10-shrincs.tex L247."
  - type: "cites"
    target: "FND-010270"
    note: "Prior Family B wrong-cross-reference finding (Section 5.3 to Section 9.4); its xref script only resolved Section 8.7's heading and did not check its content."
  - type: "cites"
    target: "GRV-018881"
    note: "Confirms the concrete size inequalities hold for B, L, and B32; this finding documents that Section 10.8 cites Section 8.7 for a derivation that is absent."
follow_ups: []
---

## What the text says

In the Blockstream Research SHRINCS LaTeX specification, Section 10.8 (10-shrincs.tex, line 247; main.pdf, page 38) describes how SHRINCS.Verify tells stateful and stateless signatures apart by length. It states that stateful signatures are at most max_sf_size = n + R_SIZE + c + l*n + hsf*n bytes, asserts that stateless signatures are strictly larger, and refers readers to Section 8.7 for the derivation that this bound always holds.

## The issue

This finding concerns the separate Blockstream Research SHRINCS LaTeX specification rather than the BIP SHRINCS draft. Section 8.7 (8-uxmss.tex, lines 168-194; main.pdf, pages 26-27) contains no derivation of that bound. It gives only the UXMSS component size formula without PK.sl, a twelve-row size table for SHRINCS-B, SHRINCS-L, and SHRINCS-B32 with inline comments comparing each maximum to 2568, 4104, and 3680 bytes, and a one-line verification hash count. No other section derives a general bound.

## Does it matter

The concrete inequality holds for the three specified sets (2564 < 2568, 4100 < 4104, and 3668 < 3680 bytes), so nothing is unsafe for them. Because increasing hsf by one breaks length dispatch in every set, pointing readers to a nonexistent derivation can mislead implementers configuring custom parameters. Severity is informational.

## What would fix it

Add the explicit parameter inequality bounding hsf from the stateless size formula in Section 4 or Section 10.8, or update 10-shrincs.tex line 247 to cite Section 4 and Section 11.5 as concrete parameter checks rather than a derivation in Section 8.7.

## Words I introduce

None.

## Detailed Technical Analysis

### 1. Exact section numbering and citation resolution

In `BlockstreamResearch/shrincs-specification` at commit `85e77944bed51e1f6d1e029827932acda3ab4f83` (`PIN-R4-famB-spec` / `PIN-R1-famB-spec`), [main.tex lines 73-110](https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/main.tex#L73-L110) include chapters 1 through 11 in order, placing `8-uxmss.tex` as Section 8 and `10-shrincs.tex` as Section 10. All internal references are written as hardcoded section numbers rather than LaTeX `\label`/`\ref` macros.

- **Citation site:** [10-shrincs.tex lines 246-262](https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/10-shrincs.tex#L246-L262) (`\subsection{Unified Verification}`, Section 10.8; [main.pdf](https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/main.pdf) page 38). Line 247 states that `SHRINCS.Verify` dispatches by length against `max_sf_size = n + R_SIZE + c + l*n + hsf*n` and sends readers to Section 8.7 for the derivation that stateless signatures are always strictly larger.
- **Cited target:** [8-uxmss.tex lines 168-194](https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/8-uxmss.tex#L168-L194) (`\subsection{Contribution to Signature Size and Verification Complexity}`, Section 8.7; [main.pdf](https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/main.pdf) pages 26-27). Its entire contents are:
  1. Lines 169-172: the UXMSS-only component size formula `total = R_SIZE + c + l*n + min(q, hsf)*n`, which omits the `n`-byte `PK.sl` prefix prepended by `SHRINCS.SignStateful` (Section 10.3, `10-shrincs.tex` line 84).
  2. Lines 174-192: twelve worked numeric lines (four `q` values each for `SHRINCS-B`, `SHRINCS-L`, and `SHRINCS-B32`). Only inline comments on lines 180, 185, and 191 assert `< 2568 (stateless)`, `< 4104 (stateless)`, and `< 3680 (stateless)` without stating or deriving any stateless size expression.
  3. Line 194: one sentence giving the UXMSS verification hash count.

### 2. Full-document check: no section derives the bound

Scanning every chapter file under `shrincs_spec/content/` confirms that no other section supplies the missing derivation:

- **Section 3.2.2** ([3-overview.tex lines 60-87](https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/3-overview.tex#L60-L87)) and **Section 11.4** ([11-data-structures.tex lines 55-100](https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/11-data-structures.tex#L55-L100)) compute the fixed stateless size `n + R_SIZE + (k + m_max)*n + d*(R_SIZE + c + l*n + h'*n)` for `SHRINCS-B` (2,568 bytes), `SHRINCS-L` (4,104 bytes), and `SHRINCS-B32` (3,680 bytes), without comparing them against `max_sf_size`.
- **Section 4** ([4-params.tex line 34](https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/4-params.tex#L9-L34)) adds a one-sentence note explaining that `hsf` is chosen so `n + R_SIZE + c + l*n + hsf*n < stateless_size`, without substituting `stateless_size` or deriving the resulting upper bound on `hsf`.
- **Section 11.5** ([11-data-structures.tex lines 102-114](https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/11-data-structures.tex#L102-L114)) lists the three `max_stateful_size` values (2,564, 4,100, and 3,668 bytes) and restates the length dispatch rule without showing the stateless comparison or derivation.
- **Appendix A** (`a-grinding-complexity.tex`) analyzes grinding complexity only.

### 3. The omitted derivation and why the bound is parameter-dependent

Expanding both sides of the condition `max_sf_size < stateless_size` from Sections 3.2.2, 4, and 10.8 cancels `n + R_SIZE` and yields the closed-form requirement on `hsf`:

```text
n + R_SIZE + c + l*n + hsf*n  <  n + R_SIZE + (k + m_max)*n + d*(R_SIZE + c + l*n + h'*n)
hsf * n                       <  (k + m_max + (d - 1)*l + d*h')*n + d*R_SIZE + (d - 1)*c
hsf                           <  k + m_max + (d - 1)*l + d*h' + (d*R_SIZE + (d - 1)*c) / n
```

Evaluating this bound for the three specified parameter sets (`n = 16`, `R_SIZE = 32`, `c = 4`):

| Parameter set | `l` | `k` | `m_max` | `d` | `h'` | Upper bound on `hsf` | Max integer `hsf` | Pinned `hsf` | `max_sf_size` | `stateless_size` | Margin |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `SHRINCS-B` | 16 | 6 | 91 | 2 | 12 | `2260 / 16 = 141.25` | 141 | 141 | 2,564 B | 2,568 B | 4 B |
| `SHRINCS-L` | 64 | 6 | 91 | 2 | 12 | `3028 / 16 = 189.25` | 189 | 189 | 4,100 B | 4,104 B | 4 B |
| `SHRINCS-B32` | 16 | 11 | 111 | 4 | 8 | `3372 / 16 = 210.75` | 210 | 210 | 3,668 B | 3,680 B | 12 B |

In all three sets, the bound holds only because `hsf` was chosen at the exact integer ceiling; `hsf + 1` makes `max_sf_size` exceed `stateless_size` (2,580 > 2,568; 4,116 > 4,104; 3,684 > 3,680). In `XuJiandong/shrincs-rs` ([src/constants.rs lines 64-126](https://github.com/XuJiandong/shrincs-rs/blob/f597f7990635e626f0d550fd2ef45decfc6fb2c6/src/constants.rs#L64-L126)), `Params` is a public trait defining `HSF`, `MAX_SF_SIZE`, and `SL_SIZE` with no compile-time assertion that `MAX_SF_SIZE < SL_SIZE`, so custom parameter authors who follow Section 10.8's pointer to Section 8.7 find no general validity criterion.

### 4. Distinctness from prior records

- `FND-002230` documents that six rows in Section 8.7 (`8-uxmss.tex` lines 179-180, 184-185, 190-191) print complete stateful totals (including 16-byte `PK.sl`) for summands that omit `PK.sl`.
- `FND-005959` documents the off-by-one capacity in `1-motivation.tex` line 29 and the off-by-one `(max)` / `same as q=...` inline comments in Section 8.7.
- `FND-010270` reports an unrelated broken cross-reference (Section 5.3 pointing to Section 9.4); its `xref_check_output.txt` line 22 only checked that Section 8.7 exists as a heading and did not check whether Section 8.7 contains the derivation claimed by `10-shrincs.tex` line 247.
- `GRV-018881` (citing `GRV-006739`, `GRV-006671`, and `GRV-014620`) verified that `max_sf_size < stateless_size` holds numerically for `B`, `L`, and `B32`; it did not report the false derivation citation in `10-shrincs.tex` line 247.

### 5. Source files and attribution

Attribution (Template C): `BlockstreamResearch/shrincs-specification` at `85e77944bed51e1f6d1e029827932acda3ab4f83`, CC0-1.0 (no conditions; credited as a courtesy); `XuJiandong/shrincs-rs` at `f597f7990635e626f0d550fd2ef45decfc6fb2c6`, CC0-1.0 (no conditions; credited as a courtesy).

| Repository & path | Lines | Git blob SHA-1 |
|---|---|---|
| `BlockstreamResearch/shrincs-specification`: `shrincs_spec/main.tex` | 73-110 | `fef3e7a99089d327e555411210f04111195dc8f5` |
| `BlockstreamResearch/shrincs-specification`: `shrincs_spec/content/10-shrincs.tex` | 246-262 | `c67dbe4c4fecb06e2b4d0313ec7606dff9ac3ad2` |
| `BlockstreamResearch/shrincs-specification`: `shrincs_spec/content/8-uxmss.tex` | 168-194 | `ad0c261e7a37a920d58c604a329604cb7c8728a5` |
| `BlockstreamResearch/shrincs-specification`: `shrincs_spec/content/4-params.tex` | 9-34 | `ef403636e5eee0a8c69f8b9872e93b4eaa0787fa` |
| `BlockstreamResearch/shrincs-specification`: `shrincs_spec/content/3-overview.tex` | 60-87 | `3be3b549b1d1ef27f63c61cbbbddaa12bbe92c75` |
| `BlockstreamResearch/shrincs-specification`: `shrincs_spec/content/11-data-structures.tex` | 55-114 | `63512e47807741436b186710ba24be6954f88677` |
| `BlockstreamResearch/shrincs-specification`: `shrincs_spec/main.pdf` | pp. 2, 26-27, 38 | `c7040b4c46f23e6672163717a536e073a09d894b` |
| `XuJiandong/shrincs-rs`: `src/constants.rs` | 64-126 | `2ae89f1212c2d569e8ba92a1b6f7bc797f4efdce` |

## Subagent Verification

- **Clean-room re-derivation and draft (`antigravity` / `gemini`):** Read the pinned LaTeX sources and committed `main.pdf` at `85e77944bed51e1f6d1e029827932acda3ab4f83` (`PIN-R4-famB-spec`) and `XuJiandong/shrincs-rs` `src/constants.rs` at `f597f7990635e626f0d550fd2ef45decfc6fb2c6` (`PIN-R4-famB-rs`), verified all section numbers, line ranges, git blob SHA-1s, and the closed-form `hsf` inequality, and drafted `FND-243026`.
- **Independent verification and consistency audit (`antigravity` / `gemini`):** Independently checked all 11 chapter `.tex` files and Appendix A for any derivation of `max_sf_size < stateless_size`, confirmed the exact PDF page numbers (pp. 26-27 and p. 38), audited prior Family B records (`FND-002230`, `FND-005959`, `FND-010270`, `GRV-018881`) for non-duplication, and verified all arithmetic and plain-writing bounds. All outputs were independently confirmed with zero discrepancies.
