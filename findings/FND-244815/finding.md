---
id: "FND-244815"
type: "finding"
title: "Tutorial address model sets hypertree_layers to 6, admitting unreachable layer 5"
summary: "In libshrincs tutorial proof/model/address.v, hypertree_layers is 6 (exclusive fin bound, admitting layers 0..5) based on a superseded SHRINCS.md line, whereas SHRINCS uses SPHX_LAYER_COUNT = 5 (layers 0..4), adding 629,438,464 * 2^64 unreachable addresses."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - model: "gemini"
      tool: "antigravity"
      role: "clean-room re-derivation and draft"
    - model: "gemini"
      tool: "antigravity"
      role: "independent verification and consistency audit"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-969747"
lease: "LSE-284028"
targets:
  - "SPC-libshrincs-ssprove-tutorial"
  - "COD-libshrincs-full-spec"
links:
  - type: "about"
    target: "SPC-libshrincs-ssprove-tutorial"
  - type: "about"
    target: "COD-libshrincs-full-spec"
  - type: "cites"
    target: "FND-056716"
    note: "In-review finding on tutorial VST address contracts that used hypertree_layers = 6 as given without challenging the bound itself."
  - type: "cites"
    target: "GRV-026862"
    note: "Shows the tutorial branch C code, vectors, and Rocq model match earlier spec commit 4795244c rather than 86cfca6d."
  - type: "cites"
    target: "GRV-031288"
    note: "Confirms libshrincs full branch hypertree model uses layers 0..4 bottom-up, matching spec.v and shrincs.py."
  - type: "cites"
    target: "GRV-033124"
    note: "Confirms libshrincs full branch hypertree fold runs exactly SPHX_LAYER_COUNT = 5 layers."
  - type: "cites"
    target: "GRV-113970"
    note: "Confirms current SHRINCS specification ADRS layer values are 0..4 with maximum SPHX_LAYER_COUNT - 1 = 4."
  - type: "cites"
    target: "GRV-035332"
    note: "Analyzes finite address enumeration adrs_sf_ch in the tutorial SSProve SM-UD reductions."
  - type: "cites"
    target: "GRV-048697"
    note: "Analyzes total encode/decode bijection on the tutorial finite tweak space adrs_sf_ch."
pins:
  - pin: "PIN-R4-libshrincs-tutorial"
    path: "docs/SSPROVE_SECURITY_REVIEW.tex"
    lines: "647-665"
    blob: "e376b52e7f95da4ca0ece51b1f9a1734f76f6dad"
    symbol: "thf encoded-address tweak space and decode_tweak_core"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/docs/SSPROVE_SECURITY_REVIEW.tex#L647-L665"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/spec.v"
    lines: "132-132"
    blob: "720ac3c13c19e078a6d648536f3113fff2d744ad"
    symbol: "SPHX_LAYER_COUNT"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/spec.v#L132"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/spec.v"
    lines: "482-505"
    blob: "720ac3c13c19e078a6d648536f3113fff2d744ad"
    symbol: "hypertree_sign and hypertree_verify"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/spec.v#L482-L505"
  - pin: "PIN-R4-bip"
    path: "bip-XXXX.md"
    lines: "669-669"
    blob: "1269d9fabe800d835f1cec0a09066c6c3a4cb763"
    symbol: "ADRS layer field topmost bound SPHX_LAYER_COUNT - 1"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L669"
  - pin: "PIN-R4-bip"
    path: "bip-XXXX/impl/shrincs.py"
    lines: "1157-1197"
    blob: "414ed01cf03ab909cc4c3e1e248b890a33d9b04b"
    symbol: "hypertree_sign and hypertree_verify layer loops"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/impl/shrincs.py#L1157-L1197"
finding_type: "discrepancy"
claim: "On SHRINCS/libshrincs branch tutorial at commit 0c572e747430af5a4fa7ddd7d3089fdffeb59d7d, proof/model/address.v (blob 055aeb02, lines 94-100 and 149-155) defines hypertree_layers := 6 as an exclusive fin bound (0 <= ly < 6, admitting layer = 5) across all seven stateless ADRS constructors and cites a superseded SHRINCS.md:159 line to claim a deviation from FIPS-205. The current SHRINCS specification (bip-XXXX.md lines 417, 669, 2115, 2159, 3062; impl/shrincs.py lines 102, 1157, 1195, 1725) sets SPHX_LAYER_COUNT = 5 with topmost layer SPHX_LAYER_COUNT - 1 = 4 (layers 0..4), so the tutorial model admits 629,438,464 * 2^64 unreachable layer-5 addresses into adrs and the SSProve finite tweak domain adrs_sf_ch, while the later full-SHRINCS branch (ssprove/shrincs-rom, proof/spec.v lines 132, 482-505, 728) matches layers 0..4."
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property'). It is a concrete type-level formal-model deviation (hypertree_layers := 6 instead of 5 across seven ADRS constructors, fin6_lt_256/ly_nh, and the SSProve finite tweak domain adrs_sf_ch) coupled with a false inline claim of a SHRINCS deviation from FIPS-205, yet there is no plausible path to a broken WOTS+C security property or runtime bug because the tutorial branch has no stateless hypertree driver, WOTS+C uses only stateful constructors, adrs_bytes_inj still holds for 6 < 256, main removed proof/model/address.v, and ssprove/shrincs-rom uses SPHX_LAYER_COUNT = 5 (layers 0..4)."
assumptions:
  - "SHRINCS/libshrincs branch tutorial (0c572e74) is evaluated against the current SHRINCS BIP specification (Version 0.2.0, SHRINCS/bips 7bfbd444) and contrasted with SHRINCS/libshrincs ssprove/shrincs-rom (8d3798fe) and main (e33b4a62)."
  - "Static read-only inspection of commit-pinned source files plus independent Python 3 arithmetic for address-space cardinality; no pinned code was compiled or executed."
evidence: "Inspected SHRINCS/libshrincs@0c572e747430af5a4fa7ddd7d3089fdffeb59d7d: proof/model/address.v (blob 055aeb02b7f3f0e496c8a32cb26612a85d96d906, lines 77-155, 256-268; https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/model/address.v#L94-L155), proof/model/fin.v (blob dd66365660c06d5240144f948ddee123b64e38b1, lines 49-52, 85), proof/model/theory/address.v (blob dc28f4fa66f5245bca8c2ace827462971e281b41, lines 140-144, 192-209), proof/ssprove/addressing.v (blob ef438a24c665bb73de3a0891698d629d698fb988, lines 125-186), proof/ssprove/wots/params.v (blob d87708e7d6ab19e3304c78979a403258750d85ab, lines 149-168), proof/ssprove/wots/games.v (blob a99ab09deca10daa2cbae52399d50cb061fca2d5, lines 145-160, 209-221), and docs/SSPROVE_SECURITY_REVIEW.tex (blob e376b52e, lines 647-665). Cross-checked SHRINCS/bips@7bfbd444 bip-XXXX.md (lines 417, 669, 2115, 2159, 3062) and bip-XXXX/impl/shrincs.py (lines 102, 1157, 1195, 1725); SHRINCS/shrincs-bip@aba7b302 SHRINCS.md (lines 417, 669, 2115, 2159, 3062), @86cfca6d SHRINCS.md (line 592), and @4795244c SHRINCS.md (lines 54, 159). Cross-checked SHRINCS/libshrincs@8d3798fe proof/spec.v (lines 132, 201-214, 482-505, 728), proof/internal/ssprove/slh/params.v (line 18), and proof/internal/ssprove/slh/model/hypertree.v (lines 49-56), plus SHRINCS/libshrincs@e33b4a62 proof/spec.v (lines 132-137). Independently verified exact adrs cardinalities in Python 3: 3,776,762,624 * 2^64 with hypertree_layers = 6 vs 3,147,324,160 * 2^64 with hypertree_layers = 5 (difference 629,438,464 * 2^64 unreachable layer-5 addresses). Static inspection only; test_network: none."
finder_confidence: 0.96
prior_art: "Checked MCP search and duplicate_check across all merged findings, graveyard records, and open leads (hypertree_layers, proof/model/address.v, SPHX_LAYER_COUNT, topmost layer, adrs_sf_ch). Duplicate check returned duplicate: false (max similarity 0.238 to GRV-031288). FND-056716 (in-review) challenges tutorial VST caller preconditions and uses hypertree_layers = 6 as given to compute the height >= 6 cutoff and 3,776,762,624 * 2^64 image, without identifying that hypertree_layers = 6 itself exceeds the SHRINCS spec bound of 5. GRV-026862 records that the tutorial tree matches older spec commit 4795244c rather than 86cfca6d. GRV-031288, GRV-033124, and GRV-113970 confirm layers 0..4 in the full-SHRINCS branch and BIP spec. GRV-035332 and GRV-048697 examine adrs_sf_ch enumeration and decode injectivity on tutorial without flagging the off-by-one layer bound."
---

## What the text says

In `bip-XXXX.md` (lines 417 and 669) and `bip-XXXX/impl/shrincs.py` (lines 102, 1157, 1195, and 1725), `SPHX_LAYER_COUNT` is 5, the topmost hypertree layer is `SPHX_LAYER_COUNT - 1` (4), and signing, verification, and key generation use only layers 0 through 4. In `libshrincs` on the `tutorial` branch, `proof/model/fin.v` (lines 49-52 and 85) defines `fin bound` as integers strictly below `bound`, and `proof/model/address.v` (lines 94-100 and 149-155) sets `hypertree_layers` to 6 for all seven stateless `adrs` constructors.

## The issue

This discrepancy is in the `libshrincs` tutorial branch Rocq model, not in SHRINCS itself. Because `fin hypertree_layers` admits values 0 through 5, all seven stateless constructors accept layer 5, which SHRINCS never produces. The comment on lines 94-100 cites a superseded `SHRINCS.md` line 159 and mislabels this as a deviation from FIPS-205.

## Does it matter

The tutorial branch has no stateless hypertree driver and proves only stateful WOTS+C, so no WOTS+C proof or C output breaks. Still, the model breaks its reachable-states goal, adds a sixth of all stateless addresses to `adrs_sf_ch`, and misleads readers about the SHRINCS layer bound.

## What would fix it

Set `hypertree_layers` to 5 in `proof/model/address.v`, rename `fin6_lt_256`, and update the comment to match `SPHX_LAYER_COUNT - 1` (or retire the superseded model as `main` and `ssprove/shrincs-rom` did).

## Words I introduce

None.

---

## Detailed Analysis

### 1. Exact discrepancy in the tutorial Rocq model (`PIN-R4-libshrincs-tutorial`)

At `SHRINCS/libshrincs` branch `tutorial` (`0c572e747430af5a4fa7ddd7d3089fdffeb59d7d`):

- **`proof/model/fin.v`** (blob `dd66365660c06d5240144f948ddee123b64e38b1`, lines 49-52 and 85; [permalink](https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/model/fin.v#L49-L86)) defines `Record fin (bound : Z)` with range proof `-1 < fin_val < bound`, proved equivalent to `0 <= fin_val < bound` in `fin_range`. The bound is strictly exclusive, and the module header (lines 9-14) states that every ADRS field uses a spec-tight `fin` bound so out-of-range values cannot be represented.
- **`proof/model/address.v`** (blob `055aeb02b7f3f0e496c8a32cb26612a85d96d906`, lines 94-100; [permalink](https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/model/address.v#L94-L100)) defines `hypertree_layers : Z := 6`, documenting it as `SPHX_LAYER_COUNT + 1` (with `SPHX_LAYER_COUNT = 5`). The comment cites `../shrincs-bip/SHRINCS.md:159` for the claim that the topmost layer sits at `SPHX_LAYER_COUNT` and describes the resulting `0..5` range as an intentional departure from SPHINCS+/FIPS-205.
- **Downstream type-level propagation inside the tutorial proof tree:**
  1. `proof/model/address.v` lines 115-117 define `fin6_lt_256` and `ly_nh : fin hypertree_layers -> fin 256` over the widened 6-value type.
  2. `proof/model/address.v` lines 149-155 parameterize all seven stateless constructors of `Inductive adrs` (`Tw_hash`, `Tw_prf`, `Tw_pk`, `Fors_roots`, `Xmss_tree`, `Fors_tree`, and `Fors_prf`) by `ly : fin hypertree_layers`, admitting `fin_val ly = 5` in every stateless address kind despite the header comment on lines 122-124 and 147-148 claiming spec-tight bounds.
  3. `proof/model/theory/address.v` (blob `dc28f4fa66f5245bca8c2ace827462971e281b41`, lines 140-144 and 192-209) unfolds `hypertree_layers` in `tag_z_range` to prove `adrs_bytes_inj` (which remains valid because `6 < 256`).
  4. `proof/ssprove/addressing.v` (blob `ef438a24c665bb73de3a0891698d629d698fb988`, lines 125-186; [permalink](https://github.com/SHRINCS/libshrincs/blob/0c572e747430af5a4fa7ddd7d3089fdffeb59d7d/proof/ssprove/addressing.v#L125-L186)) transports `Finite` from the 12-arm coproduct `adrs_sum` (seven arms carrying `fin address.hypertree_layers`) onto `adrs_sf` and defines the tweakable-hash tweak domain `adrs_sf_ch := 'fin #|{: adrs_sf}|`. This encoded-address tweak space is wrapped as `wc_adrs_ch_core` / `wc_adrs_ch` in `proof/ssprove/wots/params.v` (blob `d87708e7d6ab19e3304c78979a403258750d85ab`, lines 149-168) and instantiated for `thf_chain`, `thf_pkcompress`, and `thf_grind` in `proof/ssprove/wots/games.v` (blob `a99ab09deca10daa2cbae52399d50cb061fca2d5`, lines 145-160 and 209-221; explained in `docs/SSPROVE_SECURITY_REVIEW.tex`, lines 647-665).

### 2. Comparison against the SHRINCS specification and historical origin

- **Current BIP specification (`PIN-R4-bip`, `SHRINCS/bips` at `7bfbd444`):**
  - `bip-XXXX.md` line 417 sets `SPHX_LAYER_COUNT = 5`.
  - `bip-XXXX.md` line 669 specifies that the 1-byte `layer` field ranges up to the topmost layer `SPHX_LAYER_COUNT - 1` (4), matching FIPS-205 (`0..d-1`).
  - `bip-XXXX.md` lines 2115 and 2159 and `bip-XXXX/impl/shrincs.py` lines 1157 and 1195 iterate `j` over `range(SPHX_LAYER_COUNT)` (`0..4`) in `hypertree_sign` and `hypertree_verify`.
  - `bip-XXXX.md` line 3062 and `bip-XXXX/impl/shrincs.py` line 1725 derive `sl_root` at layer `SPHX_LAYER_COUNT - 1` (4), tree `0`.
  - `PIN-R4-bip-src` (`SHRINCS/shrincs-bip` at `aba7b302`, `SHRINCS.md` lines 417, 669, 2115, 2159, 3062) is identical (consistent with `GRV-113970`).
- **Why the tutorial comment cites `SHRINCS.md:159`:**
  - Even at `86cfca6d` (the declared `bip_window` of `PIN-R4-libshrincs-tutorial`), `SHRINCS.md` line 592 already stated that the topmost layer is `SPHX_LAYER_COUNT - 1`.
  - As noted in `GRV-026862`, the `tutorial` branch code and model were actually written against earlier `SHRINCS/shrincs-bip` commit `4795244c` (`2026-06-29`), where `SHRINCS.md` line 54 defined `SPHX_LAYER_COUNT = 5` layers while line 159 contained an outdated prose error saying the topmost layer was at `SPHX_LAYER_COUNT` (and `impl/shrincs.py` at `4795244c` had not yet implemented `hypertree_sign` or `hypertree_verify`). Even against `4795244c` line 54, `0..5` gives six layers rather than five; the model author encoded that stale prose sentence into `hypertree_layers := 6` as an alleged deviation from FIPS-205.

### 3. Status on `PIN-R4-libshrincs-full` (`COD-libshrincs-full-spec`) and `PIN-R4-libshrincs` (`main`)

- **`PIN-R4-libshrincs-full` (`ssprove/shrincs-rom` at `8d3798fe`):** Does **not** carry `proof/model/address.v` or `hypertree_layers = 6`.
  - `proof/spec.v` (blob `720ac3c1`, lines 132, 482-505, and 728) defines `SPHX_LAYER_COUNT := 5`, iterates `j <- iota 0 SPHX_LAYER_COUNT` (`0..4`) in `hypertree_sign` and `hypertree_verify`, and builds `sl_root` at `uint U8 (SPHX_LAYER_COUNT - 1)` = `4`. Its `Address` inductive (lines 201-214) stores `height : UInt8`, directly mirroring `impl/shrincs.py`.
  - `proof/internal/ssprove/slh/params.v` (blob `8cb65b2a`, line 18) defines `slh_layer_count := 5`, and `proof/internal/ssprove/slh/model/hypertree.v` (blob `f0299121`, lines 49-56) steps layers bottom-up from `0` for `slh_layer_count` iterations, covering only layers `0..4` (as previously checked in `GRV-031288` and `GRV-033124`).
- **`PIN-R4-libshrincs` (`main` at `e33b4a62`):** Replaced `proof/model/address.v` with `proof/spec.v` (blob `448f38ad`, lines 132-137), which retains only the four stateful WOTS+C constructors (`WotsCHash`, `WotsCPrf`, `WotsCPk`, `WotsCGrind`) and defines no stateless hypertree addresses.

### 4. Exact address-space inflation and security impact assessment

Independent Python 3 calculation over the field bounds in `proof/model/address.v` (lines 101-106 and 140-155, instantiated at `chain_count = 32`, `pos_bound = 15`):

- **Stateful constructors** (`Wc_hash`, `Wc_prf`, `Wc_pk`, `Wc_grind`, `Fxmss`): `256 * (32*15 + 32 + 1 + 1 + 1) * 2^64 = 131,840 * 2^64`.
- **Stateless constructors per layer** (`sub_leaves = 512`, `len_tw = 35`, `w_tw_pred = 15`, `h_xmss = 10`, `h_fors = 14`, `fors_idx = 81920`): `(512*35*15 + 512*35 + 512 + 512 + 10*512 + 512*14*81920 + 512*81920) * 2^64 = 629,438,464 * 2^64`.
- **With `hypertree_layers = 6`:** `3,776,762,624 * 2^64` total `adrs` values (matching the count reported in `FND-056716`).
- **With spec-accurate `hypertree_layers = 5`:** `3,147,324,160 * 2^64` total `adrs` values.
- **Unreachable layer-5 surplus:** `629,438,464 * 2^64` addresses — **16.67%** of the entire `adrs` / `adrs_sf_ch` tweak space (and **+20.0%** above the spec's stateless address set), plus `7 * 2^64` extra zero-payload (`clean_anchor`) addresses (`1,322 * 2^64` vs `1,315 * 2^64`), which shifts the VST `Tw_hash` zeroed-buffer boundary analyzed in `FND-056716` from `height < 5` to `height < 6`.

**Why this does not invalidate the tutorial WOTS+C security proof:**
- On the `tutorial` branch, all WOTS+C algorithms and SSProve reductions (`KOTS_vc_game`) emit only stateful `Wc_*` tweaks, which are constructor-disjoint from the seven stateless arms.
- Widening the tweak space `adrs_sf_ch` to a strict superset does not break `adrs_bytes_inj` (since `6 < 256`), does not break `encode_adrs`/`decode_adrs` injectivity (`GRV-035332`, `GRV-048697`), and does not weaken the WOTS+C reduction (which never queries stateless tweaks). If a future hypertree proof were built on this model directly, however, quantification over `ly : fin hypertree_layers` would include the non-existent layer 5.

## Reproduction script

Clean-room Python 3 arithmetic (`python3 -I`) verifying the exact `adrs` / `adrs_sf_ch` cardinalities from the field bounds in `proof/model/address.v` (no pinned code executed):

```python
# Clean-room ADRS cardinality calculation from proof/model/address.v bounds
# (SHRINCS/libshrincs@0c572e74, chain_count=32, pos_bound=15)
t64 = 1 << 64
stateful_per_t64 = 256 * (32 * 15 + 32 + 1 + 1 + 1)
stateless_per_layer_t64 = (
    512 * 35 * 15 + 512 * 35 + 512 + 512 + 10 * 512 + 512 * 14 * 81920 + 512 * 81920
)
total_ly6 = stateful_per_t64 + 6 * stateless_per_layer_t64
total_ly5 = stateful_per_t64 + 5 * stateless_per_layer_t64
surplus = total_ly6 - total_ly5
zero_payload_ly6 = 256 * 5 + 6 * 7
zero_payload_ly5 = 256 * 5 + 5 * 7

print(f"stateful_per_2^64          = {stateful_per_t64:,}")
print(f"stateless_per_layer_2^64   = {stateless_per_layer_t64:,}")
print(f"total_ly6_per_2^64         = {total_ly6:,}")
print(f"total_ly5_per_2^64         = {total_ly5:,}")
print(f"surplus_layer5_per_2^64    = {surplus:,}")
print(f"surplus_pct_of_ly6_total   = {100.0 * surplus / total_ly6:.6f}%")
print(f"surplus_pct_over_ly5_sl    = {100.0 * surplus / (5 * stateless_per_layer_t64):.1f}%")
print(f"zero_payload_ly6_per_2^64  = {zero_payload_ly6:,}")
print(f"zero_payload_ly5_per_2^64  = {zero_payload_ly5:,}")
print(f"zero_payload_surplus_2^64  = {zero_payload_ly6 - zero_payload_ly5:,}")
```

Exact output:

```text
stateful_per_2^64          = 131,840
stateless_per_layer_2^64   = 629,438,464
total_ly6_per_2^64         = 3,776,762,624
total_ly5_per_2^64         = 3,147,324,160
surplus_layer5_per_2^64    = 629,438,464
surplus_pct_of_ly6_total   = 16.666085%
surplus_pct_over_ly5_sl    = 20.0%
zero_payload_ly6_per_2^64  = 1,322
zero_payload_ly5_per_2^64  = 1,315
zero_payload_surplus_2^64  = 7
```

## Subagent verification

A gemini subagent researched and drafted this finding against the commit-pinned sources and computed the exact address-space cardinalities in Python 3, a second gemini subagent independently audited every line citation, blob hash, combinatorics count, and prior-work record against the pins (catching and fixing the `SHRINCS.md` line 417 reference, `proof/ssprove/wots/games.v` attribution, and reproduction script), and the operator reviewed and verified the key line citations against the pins.
