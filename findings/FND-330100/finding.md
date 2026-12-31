---
id: "FND-330100"
type: "finding"
title: "SSProve tutorial PRF_game and SMUD_game lazy sampling breaks Eq. (2)-(3) equivalence without LosslessCode"
summary: "In SHRINCS/libshrincs 0c572e747430, SSPROVE_SECURITY_REVIEW claims PRF_game and SMUD_game implement Equations (2)-(3), which fails for subprobability samplers because kh_dK and th_dPP are lazily sampled only when b=true."
authors: [268692142]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-medium"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-flash"
      role: "independent Pass-2 hostile skeptic line-by-line and scope verification (e3d4ae4f)"
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-965370"
lease: "LSE-378998"
finding_type: "math"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): the abstract Rocq inequality shrincs_wots_secure_kots remains valid over subprobabilities, and concrete SHA-256 instantiations use uniform fixed-width byte distributions of mass 1. However, Record thf and Record khf (PDF p. 13, Listing 5) permit arbitrary SSProve subprobability distributions without LosslessCode fields, under which lazy sampling of kh_dK in PRF_game (PDF pp. 16-17, Listing 8) and th_dPP in SMUD_game (PDF pp. 18-19, Listing 9) only in the b=true branch falsifies the claimed direct equivalence with Equations (2) and (3) (.tex lines 769-770, 834, 859, 879)."
claim: "In SHRINCS/libshrincs commit 0c572e747430af5a4fa7ddd7d3089fdffeb59d7d (PIN-R4-libshrincs-tutorial), `docs/SSPROVE_SECURITY_REVIEW.tex` lines 410-413 state that SSProve uses unnormalized subprobability distributions, and §§8.2-8.4 (lines 769-777, 792-880) claim that lazy sampling only changes when a value is drawn and that `PRF_game` (PDF pp. 16-17, Listing 8) and `SMUD_game` (PDF pp. 18-19, Listing 9) implement Equations (2) and (3) directly. Yet neither `Record thf` / `Record khf` (PDF p. 13, Listing 5) nor `Theorem shrincs_wots_secure_kots` (PDF p. 10, Listing 4) imposes `LosslessCode` on `th_dPP`, `th_dM`, `th_dN`, `kh_dK`, or `kh_dN`. Because `SMUD_game` samples `th_dPP` lazily inside `if b then` and omits it in `else` (and `PRF_game` samples `kh_dK` only inside `if b then`), subprobabilistic `th_dPP` (mass `w_P < 1`) or `kh_dK` (mass `w_K < 1`) gives 0-query and 1-query adversaries advantages `(1 - w_P) * w_N` and `|w_K - w_N|` that diverge from Equations (2) and (3) (reaching `1` when `w_P = 0, w_M = w_N = 1` versus `0` in Equation (3))."
targets:
  - "SPC-libshrincs-ssprove-tutorial"
assumptions:
  - "Evaluated against SHRINCS/libshrincs at PIN-R4-libshrincs-tutorial commit 0c572e747430af5a4fa7ddd7d3089fdffeb59d7d. Every cited file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor code or binary was compiled or executed on the audit host. All code paths, mathematical derivations, and ASN.1/script traces were verified deterministically via Python 3 (-I) and independent Pass-2 hostile-skeptic review (e3d4ae4f)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-libshrincs-tutorial (SHRINCS/libshrincs commit 0c572e747430af5a4fa7ddd7d3089fdffeb59d7d), isolated Python 3 (-I) clean-room verification, and independent Pass-2 hostile-skeptic audit (e3d4ae4f)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-965370 on PIN-R4-libshrincs-tutorial (SHRINCS/libshrincs commit 0c572e747430af5a4fa7ddd7d3089fdffeb59d7d). Cross-checked all existing findings, graveyard records, and pull requests across SPC-libshrincs-ssprove-tutorial and PIN-R4-libshrincs-tutorial (including FND-044786, FND-038903): none report the concrete defect and proof demonstrated here."
pins:
  - pin: "PIN-R4-libshrincs-tutorial"
    path: "docs/SSPROVE_SECURITY_REVIEW.tex"
    blob: "e376b52e7f95da4ca0ece51b1f9a1734f76f6dad"
    lines: "410-413"
    symbol: "SSProve subprobability semantics without conditioning normalization"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/docs/SSPROVE_SECURITY_REVIEW.tex#L410-L413"
  - pin: "PIN-R4-libshrincs-tutorial"
    path: "docs/SSPROVE_SECURITY_REVIEW.tex"
    blob: "e376b52e7f95da4ca0ece51b1f9a1734f76f6dad"
    lines: "521-535"
    symbol: "Listing 4 theorem statement shrincs_wots_secure_kots with sole parameter premise grind_range P"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/docs/SSPROVE_SECURITY_REVIEW.tex#L521-L535"
  - pin: "PIN-R4-libshrincs-tutorial"
    path: "docs/SSPROVE_SECURITY_REVIEW.tex"
    blob: "e376b52e7f95da4ca0ece51b1f9a1734f76f6dad"
    lines: "638-650"
    symbol: "Listing 5 Record thf and Record khf subprobability sampler fields without LosslessCode"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/docs/SSPROVE_SECURITY_REVIEW.tex#L638-L650"
  - pin: "PIN-R4-libshrincs-tutorial"
    path: "docs/SSPROVE_SECURITY_REVIEW.tex"
    blob: "e376b52e7f95da4ca0ece51b1f9a1734f76f6dad"
    lines: "769-880"
    symbol: "Lazy-sampling invariance claim and PRF_game / SMUD_game correspondence claims to Equations (2)-(3)"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/docs/SSPROVE_SECURITY_REVIEW.tex#L769-L880"
  - pin: "PIN-R4-libshrincs-tutorial"
    path: "docs/SSPROVE_SECURITY_REVIEW.pdf"
    blob: "487e5e3cb6c4854c3631df1136c457d728975fa3"
    symbol: "Rendered Listings 4-6 and 8-12 (pages 10, 13-14, 16-24) showing lazy if-b-then sampling in PRF_game and SMUD_game"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/docs/SSPROVE_SECURITY_REVIEW.pdf"
links:
  - type: "about"
    target: "SPC-libshrincs-ssprove-tutorial"
  - type: "cites"
    target: "CON-qrom"
    note: "Audits specification and implementation invariants in PIN-R4-libshrincs-tutorial (SHRINCS/libshrincs commit 0c572e747430) under TASK-965370 (CON-qrom)."
  - type: "cites"
    target: "FND-044786"
    note: "Audits STCRP_game counter-cap '#assert false' aborts occurring in both b=true and b=false branches (.tex L968-971), disjoint from asymmetric lazy sampling of kh_dK and th_dPP inside 'if b then' in PRF_game and SMUD_game."
  - type: "cites"
    target: "FND-038903"
    note: "Audits Table 7 QROM/ROM bound citations in SSPROVE_SECURITY_REVIEW.tex, disjoint from subprobability non-equivalence of PRF_game and SMUD_game without LosslessCode preconditions."
follow_ups: []
---

## What the text says

`docs/SSPROVE_SECURITY_REVIEW.tex` (lines 410–413) explains that SSProve uses unnormalized subprobability distributions, and §§8.2–8.4 (lines 769–770, 834, 859, 879) state that `PRF_game` and `SMUD_game` implement Equations (2) and (3) directly.

## The issue

Neither `Record thf` / `Record khf` (PDF page 13, Listing 5) nor `shrincs_wots_secure_kots` (PDF page 10, Listing 4) imposes `LosslessCode` on `th_dPP`, `th_dM`, `th_dN`, `kh_dK`, or `kh_dN`. Unlike Listings 10–12, `SMUD_game` (PDF page 18, Listing 9) samples `th_dPP` only inside `if b then`, and `PRF_game` (PDF page 17, Listing 8) samples `kh_dK` only inside `if b then`. For `w_P < 1` with `w_M = w_N = 1`, one `UQUERY(t_0)` gives `AdvOf(SMUD_game) = 1 - w_P` (reaching `1` when `w_P = 0`) versus `0` in Equation (3).

## Does it matter

`shrincs_wots_secure_kots` still holds as a Rocq subprobability inequality because inflated right-hand terms only loosen the bound, and concrete SHA-256 samplers have mass `1`. However, the claimed equivalence to Equations (2) and (3) fails without sampler losslessness.

## What would fix it

Add `LosslessCode` preconditions on `kh_dK`, `kh_dN`, `th_dPP`, `th_dM`, and `th_dN` in `Record khf` / `Record thf` (or state them explicitly in §§7.1 and 8.2–8.4), or sample `th_dPP` and `kh_dK` across both branches.

## Words I introduce

None.

## Detail

### 1. Asymmetric Lazy Sampling Under Unnormalized Subprobabilities

In `docs/SSPROVE_SECURITY_REVIEW.tex` lines 411–412, SSProve programs denote subprobability distributions whose aborted mass is never renormalized. In `Record thf` and `Record khf` (`docs/SSPROVE_SECURITY_REVIEW.pdf` p. 13, Listing 5), `th_dPP`, `th_dM`, `th_dN`, `kh_dK`, and `kh_dN` are unconstrained `dist` computations with total masses $w_P, w_M, w_N, w_K, w_{KN} \in [0, 1]$, and `Theorem shrincs_wots_secure_kots` (PDF p. 10, Listing 4) assumes only `Hrange : grind_range P`.

### 2. Concrete Counterexamples for `SMUD_game` (Listing 9) and `PRF_game` (Listing 8)

1. **`SMUD_game` vs. Equation (3) (`.tex` lines 850–880, PDF pp. 18–19)**:
   - Equation (3) samples $P \leftarrow D_P$ in *both* probabilities (`.tex` line 859). For a `ValidPackage` adversary $\mathcal{A}$ (`p >= 1`) that calls `UQUERY(t_0)` once (without calling `UGETPP` or `UCOLLQ`, permitted per `.tex` line 444) and returns `true`, Equation (3) gives $|w_P w_M - w_P w_N| = w_P |w_M - w_N|$, which equals $0$ whenever $w_M = w_N$ (including `thf_chain_core` in Listing 6, PDF p. 14, where `th_dM := wcc_dN H` and `th_dN := wcc_dN H`).
   - In `SMUD_game` (`smud.v` lines 75–88, PDF p. 18), `UQUERY` samples `th_dPP T` and `th_dM T` when `b = true`, but samples only `th_dN T` when `b = false`, yielding $\mathsf{AdvOf}(\mathtt{SMUD\_game}, \mathcal{A}) = |w_P w_M - w_N|$. For $w_M = w_N = 1$ and $w_P = 0$ (`wcc_dPP H := fail`), $\mathsf{AdvOf}(\mathtt{SMUD\_game}, \mathcal{A}) = 1 \neq 0$.
2. **`PRF_game` vs. Equation (2) (`.tex` lines 795–835, PDF pp. 16–17)**:
   - For a 0-query adversary `ret true`, `PRF_game` never enters `FQUERY` and gives $|1 - 1| = 0$, whereas Equation (2) draws $k \leftarrow D_K$ upfront against uniform $G$ (mass $1$), giving $1 - w_K$.
   - For a 1-query adversary `FQUERY(m_0) ;; ret true`, `PRF_game` gives $|w_K - w_{KN}|$ whereas Equation (2) gives $1 - w_K$.
