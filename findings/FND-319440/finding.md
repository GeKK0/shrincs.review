---
id: "FND-319440"
type: "finding"
task: "TASK-163053"
lease: "LSE-367043"
title: "Lean security-analysis draft omits SM-PRE and general SM-TCR-EXCL transfers from Lemma 4.1(i)"
summary: "In the Lean 4 draft, README.md marks Lemma 4.1(i) done in Notions/Generic/ and DEVIATIONS.md section 4.3 flags only SM-UD and SM-DSPR as unformalised, yet SM-PRE has no Discipline or transfer theorem anywhere and SM-TCR-EXCL has no Notions/Generic/, q1 > 0, or member-split transfer."
authors: [166351835]
agent:
  tool: "antigravity-cli"
  model: "gemini-4-carbon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents:
    - tool: "antigravity-cli"
      model: "gemini-4-carbon-high"
      role: "formal-proof hunter"
      guardrail_encountered: false
    - tool: "antigravity-cli"
      model: "gemini-4-carbon-high"
      role: "adversarial finding skeptic"
      guardrail_encountered: false
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
finding_type: "discrepancy"
claimed_severity: "informational"
severity_argument: "Matches the informational row of policy/severity.yaml: concrete proof-coverage and documentation-scope discrepancy between lean/README.md, lean/DEVIATIONS.md section 4.3, and Notions/Generic/CollectionLemma.lean prose versus the formalised declarations across lean/. No proved Lean theorem is false or numerically weakened because corollary_4_2 leaves B2..B8 as standard-model collection terms and Ideal.theorem_4_1_ideal_all strips Stage-1 global queries once via trueSuccG_le before applying q1 = 0 ideal bounds."
claim: "In kevaundray/SHRINCS-Security-Analysis at commit 70b8733c0252f4f1df34dd5baac0a09eeeb37034, lean/README.md (lines 16-18, 37) states that every proved result of the three security-analysis documents is formalised except items listed in lean/DEVIATIONS.md and marks Lemma 4.1(i) done in ShrincsSecurity/Notions/Generic/, while lean/DEVIATIONS.md section 4.3 (lines 173-187) and CollectionLemma.lean (lines 26-30, 69-72) assert that Discipline holds for SM-PRE and SM-TCR-EXCL and explicitly identify only the two advantage notions (SM-UD and SM-DSPR) as unformalised instances; contrary to those scope statements, SM-PRE has zero HiddenSlice.Interface, Discipline proof, or Lemma 4.1(i) collection-to-standalone transfer theorem anywhere in the 227 Lean files, and SM-TCR-EXCL has zero Notions/Generic/, q1 > 0, or member-split (Th_{2 U lsf} versus Rest) collection-removal theorem (applying excl_discipline only at P = Unit and q1 = 0 over the unsplit collection message code inside Ideal/Games/Excl.lean)."
targets:
  - "IMP-sa-lean-1"
assumptions:
  - "A reader relies on lean/README.md, lean/DEVIATIONS.md section 4.3, and the module overview of ShrincsSecurity/Notions/Generic/CollectionLemma.lean to determine which of Definition 4.12's six properties have standalone Lemma 4.1(i) collection-oracle removal theorems in the Lean 4 draft."
  - "Read-only static inspection of commit-pinned Lean 4 and PDF sources; no Lean build or untrusted code was executed."
evidence: "Static inspection across all 227 .lean files and markdown guides in kevaundray/SHRINCS-Security-Analysis @ 70b8733c0252f4f1df34dd5baac0a09eeeb37034 against SHRINCS-Security-Analysis.pdf @ 1507370cb408d53e527c4411de88079adf7f2972 (Definition 4.12 pp. 39-40, Lemma 4.1(i) pp. 41-42, Appendix D.2 pp. 105-107): lean/README.md L16-18, L37, L46 (blob 50c545850b846a4e618fda769fb7ec4ca6ff2584); lean/DEVIATIONS.md L42, L173-187, L295-298, L555-557 (blob e960ce966381c23ad30228991f7782c31341c06e); CollectionLemma.lean L25-72, L774, L1010-1237 (blob cfe1fb6bf4780cd025fbbfe5a7a5a500cf5c485b); IndependentFunctions.lean L982-1103 (blob f2e5ff9830d78eb947390837428ec3ea3add54a0); ExclusiveTweaks.lean L138-142 (blob 060bd8b1d0f9b1b4147511e02cd3533baf3c5581); Rows/SmPre.lean L117-128 (blob b06fa3ef6e171839c90be07dd0a55169bf7d327c); Rows/Collection.lean L1-125 (blob 40ec1490e1a238bac0712bc093a7a7f0d9fbc3ab); Ideal/Games/Pre.lean L28, L290-326 (blob 9801327791b24566641850af7a58507433046c2d); Ideal/Games/Excl.lean L156-206, L291-303, L494-561 (blob a5ae9820a8ba6fe462d5faf94a9fd45b9641ea6b); Fxmss/Theorem42.lean L183-200 (blob 5e299ae72590819b41b55edd2efca7e6d1ad454e); Ideal/Extend/Global/Compare.lean L127-170 (blob 4b1e25fcf2521d273991fbe30fd14c008c2e7bad)."
finder_confidence: 0.98
prior_art: "Checked packet knowledge_context, MCP duplicate_check (duplicate: false; max non-self similarity 0.235), MCP search across findings/ and graveyard/, and open pull requests (0 matches). GRV-045972 explains why the paper's 2*xi/|P| covers SM-UD and SM-DSPR while Lean's two-step HiddenSlice route would pay 4*q/|P|, without auditing SM-PRE or SM-TCR-EXCL. GRV-003987 and GRV-045570 inspect the factor of two in CollectionLemma and Primitives separation, while FND-030445 (S-TCR(Prop) game mismatch) and FND-158546 (Params.Valid distinct arities on probExcl) cover unrelated defects."
pins:
  - pin: "PIN-R4-sa-lean-1"
    path: "lean/DEVIATIONS.md"
    lines: "173-187"
    symbol: "Section 4.3 Lemma 4.1(i) route and scope ledger"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/DEVIATIONS.md#L173-L187"
  - pin: "PIN-R4-sa-lean-1"
    path: "lean/README.md"
    lines: "16-37"
    symbol: "Completeness statement and Notions/Generic/ Lemma 4.1(i) status row"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/README.md#L16-L37"
  - pin: "PIN-R4-sa-lean-1"
    path: "lean/ShrincsSecurity/Notions/Generic/CollectionLemma.lean"
    lines: "25-72"
    symbol: "Module overview claiming Discipline for SM-PRE/SM-TCR-EXCL and flagging only SM-UD/SM-DSPR as unformalised"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Notions/Generic/CollectionLemma.lean#L25-L72"
  - pin: "PIN-R4-sa-lean-1"
    path: "lean/ShrincsSecurity/Notions/Generic/Rows/Collection.lean"
    lines: "1-125"
    symbol: "SmTcr.collSucc_le and STcrProp.collSucc_le (omitting SmPre and SmTcrExcl)"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Notions/Generic/Rows/Collection.lean#L1-L125"
  - pin: "PIN-R4-sa-lean-1"
    path: "lean/ShrincsSecurity/Ideal/Games/Pre.lean"
    lines: "290-326"
    symbol: "pre_advantage_le eager-table q1 = 0 ideal bound without CollectionLemma"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Ideal/Games/Pre.lean#L290-L326"
  - pin: "PIN-R4-sa-lean-1"
    path: "lean/ShrincsSecurity/Ideal/Games/Excl.lean"
    lines: "494-561"
    symbol: "excl_succ_le applying excl_discipline only at P = Unit and q1 = 0 without member splitting"
    permalink: "https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Ideal/Games/Excl.lean#L494-L561"
  - pin: "PIN-R4-sa"
    path: "SHRINCS-Security-Analysis.pdf"
    blob: "3ca0b8632197e0dcf1d180ae31c595f9064e74f9ae6e999cd5d68fcfb2ba4138"
    symbol: "Definition 4.12 (pp. 39-40), Lemma 4.1(i) (pp. 41-42), and Appendix D.2 (pp. 105-107)"
    permalink: "https://github.com/SHRINCS/Security-Analysis/blob/1507370cb408d53e527c4411de88079adf7f2972/SHRINCS-Security-Analysis.pdf"
links:
  - type: "about"
    target: "IMP-sa-lean-1"
  - type: "cites"
    target: "GRV-045972"
    note: "Explains the 2*xi/|P| versus 4*q/|P| factor on SM-UD and SM-DSPR without checking SM-PRE or SM-TCR-EXCL coverage."
  - type: "cites"
    target: "FND-030445"
    note: "Covers S-TCR(Prop) game divergence between Notions/STCR.lean and CollectionLemma.lean; disjoint from SM-PRE and SM-TCR-EXCL omissions."
  - type: "cites"
    target: "FND-158546"
    note: "Covers missing distinct-arity constraints on Params.Valid for probExcl; disjoint from Lemma 4.1(i) collection-removal coverage."
  - type: "cites"
    target: "GRV-045570"
    note: "Documents separate Primitives objects in the Lean 4 draft; does not examine Notions/Generic/ Lemma 4.1(i) notion coverage."
evidence_receipts:
  - claim: "DEVIATIONS.md section 4.3 (lines 173-187) lists SM-TCR and bounded S-TCR(Prop) as instantiated and explicitly flags only advantage notions (SM-UD, SM-DSPR) as unformalised."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of commit-pinned markdown file at 70b8733c0252f4f1df34dd5baac0a09eeeb37034."
  - claim: "Across all 227 Lean files under lean/, SM-PRE has zero HiddenSlice.Interface, Discipline proof, or Lemma 4.1(i) collection-to-standalone transfer theorem."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Exhaustive declaration search across commit-pinned Lean sources; no Lean build executed."
  - claim: "SM-TCR-EXCL has no Notions/Generic/, q1 > 0, or member-split transfer theorem; Ideal/Games/Excl.lean applies excl_discipline solely at P = Unit and q1 = 0 over unsplit ListCode."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Static inspection of ExclusiveTweaks.lean, IndependentFunctions.lean, and Ideal/Games/Excl.lean."
---

## What the text says

In `SHRINCS-Security-Analysis.pdf`, Lemma 4.1(i) and Appendix D.2 prove classical collection-oracle removal with additive loss `2 * xi / |P|` across all six properties of Definition 4.12 (`SM-TCR`, `SM-PRE`, `SM-UD`, `S-TCR(Prop)`, `SM-DSPR`, and `sm-tcr-excl`). In `lean/README.md`, lines 16-37 state that every proved result in the three papers is formalised except departures listed in `lean/DEVIATIONS.md` and mark Lemma 4.1(i) done. Section 4.3 of `lean/DEVIATIONS.md` and `CollectionLemma.lean` lines 26-72 flag only `SM-UD` and `SM-DSPR` as unformalised.

## The issue

This concerns the Lean 4 formalisation draft of the security-analysis papers, not the SHRINCS specification itself. Two one-sided success properties from Definition 4.12 also lack standalone Lemma 4.1(i) transfer theorems without being disclosed in `lean/DEVIATIONS.md` section 4.3: `SM-PRE` has no `Discipline` proof or collection-removal theorem anywhere in `lean/`, and `SM-TCR-EXCL` has no general `q1 > 0` or member-splitting transfer in `Notions/Generic/`.

## Does it matter

No proved Lean theorem is false: `corollary_4_2` leaves all seven tweakable-hash terms in collection form, and the ideal-model proof strips first-stage global queries up front before applying `q1 = 0` bounds. However, callers relying on the proof ledger cannot import standalone Lemma 4.1(i) transfers for `SM-PRE` or general `SM-TCR-EXCL`.

## What would fix it

Either prove standalone collection-removal and member-splitting theorems for `SM-PRE` and `SM-TCR-EXCL` in `ShrincsSecurity/Notions/Generic/`, or expand section 4.3 of `lean/DEVIATIONS.md` and `CollectionLemma.lean` to record that `Notions/Generic/` instantiates Lemma 4.1(i) only for `SM-TCR` and bounded `S-TCR(Prop)` while `Ideal/Games/` handles `SM-PRE` and `SM-TCR-EXCL` only at `q1 = 0`.

## Words I introduce

None.

## Detailed Evidence & Answers to `TASK-163053`

### 1. Documentation Claims Versus Actual Formalised Coverage

In `SHRINCS-Security-Analysis.pdf` (`PIN-R4-sa`, `sha256=3ca0b8632197e0dcf1d180ae31c595f9064e74f9ae6e999cd5d68fcfb2ba4138`, Definition 4.12 on pp. 39-40, Lemma 4.1(i) on pp. 41-42, and Appendix D.2 on pp. 105-107), Lemma 4.1(i) establishes classical collection-oracle removal (`+ 2 * xi / |P|`) as a standalone generic transfer theorem for **all six** properties of Definition 4.12:
- Four one-sided success-probability notions: `SM-TCR`, `SM-PRE`, bounded/general `S-TCR(Prop)`, and two-member `sm-tcr-excl` on `Th_{2 U l_sf}`; and
- Two distinguishing-advantage notions: `SM-UD` and `SM-DSPR`.

In `kevaundray/SHRINCS-Security-Analysis` at `70b8733c0252f4f1df34dd5baac0a09eeeb37034` (`PIN-R4-sa-lean-1`):
1. [`lean/README.md`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/README.md#L16-L37) (`blob=50c545850b846a4e618fda769fb7ec4ca6ff2584`, lines 16-18 and line 37) states that every result proved across the three papers is formalised except items explicitly listed as out of scope in `DEVIATIONS.md`, and marks Lemma 4.1(i) (`CollectionLemma.prEvent_game0_collInterface_le`) under `ShrincsSecurity/Notions/Generic/` as `done` (line 46 separately notes collection versions of the two sharp Table 6 rows, `SmTcr` and `STcrProp`).
2. [`lean/DEVIATIONS.md`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/DEVIATIONS.md#L173-L187) (`blob=e960ce966381c23ad30228991f7782c31341c06e`, line 42 and section 4.3 lines 173-187) records the scope caveat for Lemma 4.1(i): its second bullet accurately notes that `Notions/Generic/` instantiates the generic transfer for `SM-TCR` and bounded `S-TCR(Prop)`, while its third bullet flags **only** the two advantage notions (`SM-UD` and `SM-DSPR`, which would pay `4 * q / |P|` along the two-step `HiddenSlice` route) as not formalised.
3. [`CollectionLemma.lean`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Notions/Generic/CollectionLemma.lean#L25-L72) (`blob=cfe1fb6bf4780cd025fbbfe5a7a5a500cf5c485b`, lines 26-30, 69-72, and 329-332) asserts in its prose overview that the `Discipline` hypotheses hold for `SM-TCR`, `SM-PRE`, `SM-UD`, `SM-DSPR`, `SM-TCR-EXCL`, and bounded `S-TCR(Prop)`, and again states only that the two advantage notions (`SM-UD`, `SM-DSPR`) are not formalised there.

### 2. Audit Across All 227 `.lean` Files: `SM-PRE` and `SM-TCR-EXCL`

Exhaustive inspection across all 227 `.lean` files under `lean/` confirms that the other two **one-sided success** notions (`SM-PRE` and `SM-TCR-EXCL`) also lack standalone Lemma 4.1(i) transfer theorems in `Notions/Generic/`, without being listed as unformalised in `DEVIATIONS.md` section 4.3:

| Definition 4.12 Property | `Notions/Generic/` `Discipline` Proof | Steps 1-2 `CollSpec` Removal (`+ 2q/|P|`) | Step 3 Member-Split (`singleMemberStandAlone`) | `Rows/Collection.lean` `collSucc_le` | How `Ideal/` Discharges It |
|---|---|---|---|---|---|
| `SM-TCR` | `smtcr_discipline` (`CollectionLemma.lean:1058`) | `prEvent_smtcrCollGame_le` (`L1101`) | `prEvent_smtcrCollGame_singleMember_le` (`IndependentFunctions.lean:1039`) | `SmTcr.collSucc_le` (`Rows/Collection.lean:84`) | Via `SmTcr.collSucc_le` at `q1 = 0` |
| Bounded `S-TCR(Prop)` | `stcr_discipline` (`CollectionLemma.lean:1174`) | `prEvent_stcrCollGame_le` (`L1215`) | `prEvent_stcrCollGame_singleMember_le` (`IndependentFunctions.lean:1084`) | `STcrProp.collSucc_le` (`Rows/Collection.lean:107`) | Via `STcrProp.collSucc_le` at `q1 = 0` |
| **`SM-PRE`** | **None anywhere in `lean/`** | **None anywhere in `lean/`** | **None anywhere in `lean/`** | **None** | Direct eager-table `UdPre.Frame` coupling at hardcoded `q1 = 0` (`Ideal/Games/Pre.lean:290-326`), bypassing `CollectionLemma` |
| **`SM-TCR-EXCL`** (`Th_{2 U lsf}`) | None in `Notions/Generic/` (`excl_discipline` exists only in `Ideal/Games/Excl.lean:164`) | None for `q1 > 0` or general `P` (`excl_succ_le` in `Excl.lean:494` fixes `P = Unit, q1 = 0`) | **None** (`SmTcrExcl.interface` lacks `emb : M -> X`; `Excl.lean` stays over unsplit `ListCode`) | **None** | `excl_succ_le` at `P = Unit, q1 = 0` over unsplit `ListCode` (`Ideal/Games/Excl.lean:494-561`) |
| `SM-UD`, `SM-DSPR` | None (disclosed in `DEVIATIONS.md:186`) | None (disclosed) | None (disclosed) | None (disclosed) | `UdPre.Frame` at `q1 = 0` (`Ideal/Games/Ud.lean`); `DsprConj` (`Ideal/Games/Dspr.lean`) |

Specifically:
- **Complete absence of `SM-PRE` from `CollectionLemma`:** [`Rows/SmPre.lean`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Notions/Generic/Rows/SmPre.lean#L117-L128) (`blob=b06fa3ef6e171839c90be07dd0a55169bf7d327c`) defines `SmPre.experiment` directly on `(ROSpec P T M N).romImpl` via `HiddenValue.freshChal` and `SecretEncoding` rather than `HiddenSlice.game0`, so `CollectionLemma.prEvent_game0_collInterface_le` cannot apply to `SmPre.experiment` without an unproved game-equivalence bridge. [`Notions/Collection.lean`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Notions/Collection.lean#L193-L217) (`blob=b46dffd5dc69eaebc99701fe35643376c3e4f943`) proves only the trivial lower-bound lift (`SM_DT_PRE_Advantage_liftCollection`, where a standalone adversary ignores `O_coll`). Although [`Ideal/Games/Pre.lean`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Ideal/Games/Pre.lean#L290-L326) (`blob=9801327791b24566641850af7a58507433046c2d`, lines 28 and 293) refers in comments to Lemma 4.1 with `q1 = 0`, `pre_advantage_le` never proves a collection-to-standalone transfer and instead bounds `SM_DT_PRE_Advantage` directly on `idealPr` via `UdPreCore.Spec1` where Stage 1 has no direct `Th` evaluation oracle at all.
- **Partial, `q1 = 0`-only, unsplit `SM-TCR-EXCL` in `Ideal/Games/Excl.lean`:** Unlike `CollectionLemma.smtcrInterface` (which takes a member-to-collection embedding `emb : M -> X`), [`ExclusiveTweaks.lean`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Notions/Generic/ExclusiveTweaks.lean#L138-L142) (`blob=060bd8b1d0f9b1b4147511e02cd3533baf3c5581`) defines `SmTcrExcl.interface` over a single unembedded message type. [`Ideal/Games/Excl.lean`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Ideal/Games/Excl.lean#L156-L206) (`blob=a5ae9820a8ba6fe462d5faf94a9fd45b9641ea6b`, unimported by `Notions/`) proves `excl_discipline`, and `excl_succ_le` (lines 494-561) invokes `prEvent_game0_collInterface_le` solely at `P = Unit` and `q1 = 0` (`advX`, lines 291-303) over the full collection message code `ListCode Yt (thLen P)`. Even though [`IndependentFunctions.lean`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Notions/Generic/IndependentFunctions.lean#L982-L1103) (`blob=f2e5ff9830d78eb947390837428ec3ea3add54a0`) is polymorphic over `T x (M + Rest)` (and could type `M := M_H + M_{lsf}` against the remaining four collection members `Rest`), no Step 3 member-splitting or `q1 > 0` `+ 2 * q1 / |P|` transfer theorem is instantiated for `SM-TCR-EXCL`.

### 3. Direct Answer on `corollary_4_2` and End-to-End Soundness

Addressing `TASK-163053`'s specific question on `corollary_4_2` and `B8`:
- In [`Fxmss/Theorem42.lean`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Fxmss/Theorem42.lean#L183-L200) (`blob=5e299ae72590819b41b55edd2efca7e6d1ad454e`), `corollary_4_2` does **not** transfer `B2..B7` while leaving only `B8` untransferred: because `Fxmss.Rom` models `Th_lambda` as a standard-model `Primitives` bundle (`DEVIATIONS.md`, lines 295-298), `corollary_4_2` discharges **only** the `H_msg^sf` random-oracle terms (`B0` and `B1`) and leaves **all seven** `Th_lambda` terms (`B2..B8`, including `SM-TCR`, `S-TCR(Prop)`, `SM-PRE`, `SM-UD`, and `SM-TCR-EXCL`) as standard-model collection advantages.
- In the ideal-primitives model (`Ideal.theorem_4_1_ideal_all`), [`Ideal/Extend/Global/Compare.lean`](https://github.com/kevaundray/SHRINCS-Security-Analysis/blob/70b8733c0252f4f1df34dd5baac0a09eeeb37034/lean/ShrincsSecurity/Ideal/Extend/Global/Compare.lean#L127-L170) (`blob=4b1e25fcf2521d273991fbe30fd14c008c2e7bad`, `trueSuccG_le`) strips all Stage-1 global queries once at the outer EU-CMA game boundary at additive cost `A.q1 / |K|`, feeding a `q1 = 0` session-seed adversary into all reductions so `Ideal/Games/Pre.lean` and `Ideal/Games/Excl.lean` never need `q1 > 0` `CollectionLemma` transfers. Consequently, end-to-end theorem soundness holds and severity is strictly `informational`.

## Prior Work & Attribution

- Extends `GRV-045972` (which analysed the `2 * xi / |P|` versus `4 * q / |P|` gap on `SM-UD` and `SM-DSPR`), `GRV-045570` (separate `Primitives` objects in `lean/`), `FND-030445` (`S-TCR(Prop)` game mismatch), and `FND-158546` (`Params.Valid` distinct arities on `probExcl`), none of which identified the undocumented absence of standalone Lemma 4.1(i) transfer theorems for `SM-PRE` and general/member-split `SM-TCR-EXCL`.
- **Attribution (Template B):**
  - Lean 4 formalisation of the SHRINCS analysis papers by `kevaundray`, https://github.com/kevaundray/SHRINCS-Security-Analysis/tree/70b8733c0252f4f1df34dd5baac0a09eeeb37034, licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). Used unmodified (referenced by imported identifier only). This project is not endorsed by the authors.
  - SHRINCS security-analysis research drafts by the authors named in the repository README, https://github.com/SHRINCS/Security-Analysis/tree/1507370cb408d53e527c4411de88079adf7f2972, licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). Used unmodified (cited by hash; not copied). This project is not endorsed by the authors.

## Method

1. Claimed `TASK-163053` (`LSE-367043`) and reviewed the packet's `knowledge_context`, `PIN-R4-sa-lean-1`, and `PIN-R4-sa`.
2. Audited `lean/README.md`, `lean/DEVIATIONS.md`, `ShrincsSecurity/Notions/Generic/`, `ShrincsSecurity/Fxmss/Theorem42.lean`, and `ShrincsSecurity/Ideal/` across all 227 `.lean` files using `gemini-4-carbon` with an assisting `gemini-4-carbon-high` formal-proof hunter subagent.
3. Ran a fresh-context `gemini-4-carbon-high` adversarial finding skeptic subagent to verify all declaration names, line spans, git blob hashes, `Ideal/` `q1 = 0` mechanisms (`trueSuccG_le`, `pre_advantage_le`, `excl_succ_le`), and `severity-4` calibration (`informational`). No network tests (`test_network: none`) and no upstream builds were executed.
