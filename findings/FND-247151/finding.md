---
id: "FND-247151"
type: "finding"
title: "bdk-hashcover thresh misranks 253+ item branches in Descriptor::plan"
summary: "In bdk-hashcover miniscript, Satisfaction::thresh and thresh_mall score sub-stacks with witness_size, adding a per-substack CompactSize count (+2 B at 253+ items), making Descriptor::plan pick a heavier 18,051-byte plan over an available 18,050-byte path."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini"
      role: "clean-room research and dynamic verification"
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-969808"
lease: "LSE-286122"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): Satisfaction::thresh and Satisfaction::thresh_mall add a standalone CompactSize item-count varint to each sub-stack, imposing a phantom +2-byte penalty on sub-satisfactions with 253 or more items and causing Descriptor::plan and Descriptor::plan_mall to choose a strictly heavier witness (18,051 vs 18,050 Plan::witness_size; 18,055 vs 18,054 BIP 141 wire bytes) contrary to Plan's documented cheapest-path contract while leaving consensus validity and key security intact. Consistent with accepted low severity of cross-pin precedent FND-142647 and same-pin witness-selection defect FND-130407."
claim: "In SatoshiPortal/bdk-hashcover branch miniscript at commit 6db34cb14f8b40e9a9603f52b5036f554a472d39 (PIN-EXT-ext-bdk-hashcover-miniscript), Satisfaction::thresh (src/miniscript/satisfy.rs L1032-1056) and Satisfaction::thresh_mall (L1150-1169) rank threshold sub-expressions by subtracting the dissatisfaction witness_size from the satisfaction witness_size (src/util.rs L45-48), adding a per-substack CompactSize item-count varint (1 byte for <=252 items, 3 bytes for >=253 items) even though Witness::combine (L893-902) and Satisfaction::concatenate_rev (L939-946) flatten all sub-stacks into one witness serialized with a single outer item count. On the valid, sane Taproot descriptor D = tr(K, thresh(1, utv:multi_a(1,K1..K254), a:and_b(pk(X1),a:and_b(pk(X2),a:and_b(pk(X3),a:and_b(pk(X4),s:pk(X5))))), a:multi_a(1,J1..J253))) with distinct x-only keys, a compiled cargo test at 6db34cb1 proves that D.plan({K1}) yields Plan::witness_size = 18050 (template_len = 515, wire witness = 18054 B) and D.plan({X1..X5}) yields Plan::witness_size = 18051 (template_len = 261, wire witness = 18055 B), yet D.plan({K1, X1..X5}) selects the heavier {X1..X5} path with Plan::witness_size = 18051 (template_len = 261, wire witness = 18055 B), violating Plan's documented cheapest-path contract (src/plan.rs L214-217); Descriptor::plan_mall exhibits the identical mis-selection."
targets:
  - "IMP-bdk-hashcover"
  - "COD-bdk-hashcover-miniscript-mr"
assumptions:
  - "A valid, sane, non-malleable Tapscript (0xc0) descriptor contains a thresh fragment where one satisfiable sub-expression produces >=253 stack items (with a <=252-item dissatisfaction), another produces <=252 stack items, and sibling items keep the combined witness >=253 elements under either choice."
  - "All keys in the descriptor are distinct x-only secp256k1 keys and Taproot script-path signatures are 64-byte SIGHASH_DEFAULT Schnorr signatures."
  - "Verified by static blob/line inspection of commit 6db34cb14f8b40e9a9603f52b5036f554a472d39 and two compiled cargo test runs with identical printed metrics using fresh synthetic keys."
evidence: "Verified SHA-1 blobs at PIN-EXT-ext-bdk-hashcover-miniscript (commit 6db34cb14f8b40e9a9603f52b5036f554a472d39): src/plan.rs (ce731cc6722bca63dd177c05cc49c5b3b0b9564f, L214-267), src/miniscript/satisfy.rs (19324ea8038d3e51e21ed294cc177fd55ad0540d, L745-761, L893-902, L939-946, L1032-1056, L1150-1169), src/util.rs (d73446db6145935a5c7a24d62a581136cecaf27c, L13-48), and src/descriptor/tr.rs (faf943931852b30d043459c8e520fb2b297cfa64, L373-433). Built and executed clean-room Rust integration test tests/thresh_plan_repro.rs against commit 6db34cb1 across two consecutive cargo test runs (0 test warnings, identical metrics excluding elapsed time): plan({K1}) -> witness_size=18050, satisfaction_weight=18054, template_len=515, wire_witness_bytes=18054; plan({X1..X5}) -> witness_size=18051, satisfaction_weight=18055, template_len=261, wire_witness_bytes=18055; plan({K1, X1..X5}) -> witness_size=18051, satisfaction_weight=18055, template_len=261, wire_witness_bytes=18055 (identical inversion in plan_mall)."
finder_confidence: 0.99
prior_art: "Checked MCP search (9 queries, 167 fetched records via MCP get), context_pack on COD-bdk-hashcover-miniscript-mr and IMP-bdk-hashcover, and live duplicate_check on the final title (duplicate: false). Zero prior records test or report Satisfaction::thresh / Descriptor::plan per-substack CompactSize misranking in SatoshiPortal/bdk-hashcover. FND-142647 (accepted, low) reported the analogous root cause in the separate shrincsnet/rust-miniscript-dev repository (PIN-R4-net-miniscript @ 5365f5e1, blob 174d997c, different line offsets, static Python only); following accepted cross-pin precedents (FND-130407 vs FND-005975), SatoshiPortal/bdk-hashcover is a distinct upstream repository and external campaign pin (PIN-EXT-ext-bdk-hashcover-miniscript @ 6db34cb1, blob 19324ea8), verified here via a live compiled cargo test. Distinct from same-pin findings FND-130407 (ItemSize for Vec<u8> omitting per-item length prefixes in P2MR selectors construct_mr_witness and Mr::get_satisfaction) and FND-050386 (unvalidated short proprietary signature entries in MrLeaf::satisfy). Accounts for FND-026959 (Placeholder::TapScript and TapControlBlock omitting 3 B + 1 B element-length prefixes in Plan::witness_size, producing the constant 4-byte offset between 18050/18051 and 18054/18055 BIP 141 wire bytes)."
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/plan.rs"
    blob: "ce731cc6722bca63dd177c05cc49c5b3b0b9564f"
    lines: "214-267"
    symbol: "Plan, Plan::satisfaction_weight, Plan::witness_size"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/plan.rs#L214-L267"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/miniscript/satisfy.rs"
    blob: "19324ea8038d3e51e21ed294cc177fd55ad0540d"
    lines: "1032-1056"
    symbol: "Satisfaction::thresh"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/miniscript/satisfy.rs#L1032-L1056"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/miniscript/satisfy.rs"
    blob: "19324ea8038d3e51e21ed294cc177fd55ad0540d"
    lines: "1150-1169"
    symbol: "Satisfaction::thresh_mall"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/miniscript/satisfy.rs#L1150-L1169"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/miniscript/satisfy.rs"
    blob: "19324ea8038d3e51e21ed294cc177fd55ad0540d"
    lines: "893-946"
    symbol: "Witness::combine, Satisfaction::concatenate_rev"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/miniscript/satisfy.rs#L893-L946"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/miniscript/satisfy.rs"
    blob: "19324ea8038d3e51e21ed294cc177fd55ad0540d"
    lines: "745-761"
    symbol: "Ord for Witness<Placeholder<Pk>>"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/miniscript/satisfy.rs#L745-L761"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/util.rs"
    blob: "d73446db6145935a5c7a24d62a581136cecaf27c"
    lines: "13-48"
    symbol: "varint_len, ItemSize for Placeholder, witness_size"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/util.rs#L13-L48"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/tr.rs"
    blob: "faf943931852b30d043459c8e520fb2b297cfa64"
    lines: "373-433"
    symbol: "Tr::get_satisfaction, Tr::get_satisfaction_mall, Tr::plan_satisfaction, Tr::plan_satisfaction_mall"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/tr.rs#L373-L433"
evidence_receipts:
  - claim: "Satisfaction::thresh (L1032-1056) and thresh_mall (L1150-1169) sort threshold branches using witness_size(sat) - witness_size(dissat), adding per-substack CompactSize item counts."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Verified SHA-1 blob 19324ea8038d3e51e21ed294cc177fd55ad0540d and src/util.rs blob d73446db6145935a5c7a24d62a581136cecaf27c at commit 6db34cb14f8b40e9a9603f52b5036f554a472d39."
  - claim: "Witness::combine (L893-902) and Satisfaction::concatenate_rev (L939-946) flatten sub-stacks into one Vec so the final witness has only one outer CompactSize item count."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Direct inspection of src/miniscript/satisfy.rs L893-946 at commit 6db34cb14f8b40e9a9603f52b5036f554a472d39."
  - claim: "Clean-room cargo test confirms D.plan({K1}) = 18050 (515 items, 18054 wire B) < D.plan({X1..X5}) = 18051 (261 items, 18055 wire B), yet D.plan({K1, X1..X5}) selects 18051 (261 items, 18055 wire B)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Executed against unmodified commit 6db34cb14f8b40e9a9603f52b5036f554a472d39 across two identical cargo test runs with fresh synthetic x-only keys and 64-byte Schnorr signatures."
links:
  - type: "about"
    target: "IMP-bdk-hashcover"
  - type: "about"
    target: "COD-bdk-hashcover-miniscript-mr"
  - type: "cites"
    target: "PIN-EXT-ext-bdk-hashcover-miniscript"
  - type: "cites"
    target: "FND-142647"
    note: "Analogous per-substack CompactSize defect on separate repository shrincsnet/rust-miniscript-dev (PIN-R4-net-miniscript @ 5365f5e1, static Python only); this finding proves the defect dynamically via cargo test on SatoshiPortal/bdk-hashcover (PIN-EXT-ext-bdk-hashcover-miniscript @ 6db34cb1)."
  - type: "cites"
    target: "FND-130407"
    note: "Same bdk-hashcover miniscript pin, distinct defect: ItemSize for Vec<u8> omitting per-item length prefixes in P2MR selectors rather than per-substack item-count varints in Tapscript thresh planning."
  - type: "cites"
    target: "FND-050386"
    note: "Same bdk-hashcover miniscript pin, distinct defect: MrLeaf::satisfy accepting unvalidated short proprietary signature entries."
  - type: "cites"
    target: "FND-026959"
    note: "Explains the constant 4-byte gap between Plan::witness_size (18050/18051) and BIP 141 wire witness size (18054/18055) via omitted TapScript and TapControlBlock length prefixes."
  - type: "cites"
    target: "FND-005975"
    note: "Cross-pin precedent paired with FND-130407 establishing that defects in separate pinned repositories are tracked as separate findings."
follow_ups: []
---

## What the text says

In `SatoshiPortal/bdk-hashcover`'s `miniscript` branch, `Plan` (`src/plan.rs`, lines 214–217) is documented as representing the cheapest spending path possible for the given `Assets`, and `Tr::get_satisfaction` and `Tr::get_satisfaction_mall` (`src/descriptor/tr.rs`, lines 373–408) are documented as returning a minimum-weight satisfying witness.

## The issue

This finding concerns Tapscript `thresh` witness planning in `bdk-hashcover`'s `miniscript` branch, not SHRINCS itself. Both `Satisfaction::thresh` (`src/miniscript/satisfy.rs`, lines 1032–1056) and `Satisfaction::thresh_mall` (lines 1150–1169) rank threshold branches by subtracting the dissatisfaction score from the satisfaction score using `witness_size` (`src/util.rs`, lines 45–48). That helper adds the CompactSize byte length of each sub-stack's own element count—1 byte up to 252 elements, 3 bytes from 253 elements—even though `Witness::combine` and `Satisfaction::concatenate_rev` (lines 893–946) merge all sub-stacks into one flat witness with a single outer element count. When sibling items already keep the combined witness at 253 or more elements, a sub-satisfaction reaching 253 elements receives a phantom 2-byte penalty and loses to a strictly heavier branch.

## Does it matter

A wallet planning a `thresh` spend over valid Tapscript leaves can pick a heavier spending path than another path satisfiable with the same `Assets`, paying unnecessary weight and reporting a fee estimate higher than the cheapest spend promised by `Plan`. Consensus validity and key security are unaffected.

## What would fix it

Score intermediate sub-stacks in `Satisfaction::thresh`, `Satisfaction::thresh_mall`, and `Ord for Witness` by summing element sizes alone without adding a per-substack CompactSize element-count prefix.

## Words I introduce

None.

## Detailed analysis

### Direct answer to `ASK-019530`

**No.** On `SatoshiPortal/bdk-hashcover` branch `miniscript` at commit `6db34cb14f8b40e9a9603f52b5036f554a472d39` (`PIN-EXT-ext-bdk-hashcover-miniscript`), for the descriptor `D = tr(K, thresh(1, utv:multi_a(1,K1..K254), a:and_b(pk(X1),a:and_b(pk(X2),a:and_b(pk(X3),a:and_b(pk(X4),s:pk(X5))))), a:multi_a(1,J1..J253)))` with distinct x-only keys, `Plan::witness_size` of `D.plan` with `Assets` `{K1, X1..X5}` is **not** equal to the smaller of `D.plan({K1})` and `D.plan({X1..X5})`:

| Assets provided to `D.plan` | `Plan::witness_size()` | `Plan::satisfaction_weight()` | `Plan::witness_template().len()` | Serialized BIP 141 witness (`Witness::size()`) | Selected branch |
|---|---:|---:|---:|---:|---|
| `{K1}` | `18050` | `18054` | `515` | `18054` B | Branch 0 (`utv:multi_a(1, K1..K254)`) |
| `{X1..X5}` | `18051` | `18055` | `261` | `18055` B | Branch 1 (`a:and_b(...)`) |
| `{K1, X1..X5}` | **`18051`** | **`18055`** | **`261`** | **`18055` B** | **Branch 1 (heavier by +1 WU)** |

`Descriptor::plan_mall` exhibits the exact same mis-selection (`18051` vs `18050`; `18055` vs `18054` serialized wire bytes).

### Root cause in `6db34cb14f8b40e9a9603f52b5036f554a472d39`

1. **Per-substack CompactSize count in `witness_size` (`src/util.rs`, L45–48):** `witness_size` sums `ItemSize::size` over all items in the slice and then adds `varint_len(wit.len())`, which is `1` byte for `0..=252` items and `3` bytes for `253..=65535` items.
2. **Sub-stack flattening (`src/miniscript/satisfy.rs`, L893–946):** `Witness::combine` appends one sub-stack vector onto another into a single flat `Vec`, and `Satisfaction::concatenate_rev` combines sub-satisfactions via `Witness::combine`. On the wire (and in `Plan::witness_size`), only the final combined witness carries one outer CompactSize element-count prefix.
3. **Sub-stack sort keys in `Satisfaction::thresh` (L1032–1056) and `Satisfaction::thresh_mall` (L1150–1169):** Both methods rank candidate threshold branches by computing the difference between `witness_size` of the branch's satisfaction stack and `witness_size` of its dissatisfaction stack (the same per-substack `witness_size` call also appears in `Ord for Witness<Placeholder<Pk>>` at L745–761):
   - **Branch 0 (`utv:multi_a(1, K1..K254)`):** Its satisfaction has `255` items (one 64-byte Schnorr signature placeholder of size `65`, `253` zero pushes of size `1`, and one `PushOne` of size `2`, summing to `320` bytes) and `varint_len(255) = 3`, giving `witness_size(sat) = 323`. Its dissatisfaction is a single `PushZero` (`1` byte) with `varint_len(1) = 1`, giving `witness_size(dissat) = 2`. The computed sort key is `323 - 2 = 321`, whereas the true marginal payload delta is `320 - 1 = 319` (a phantom `+2`-byte penalty).
   - **Branch 1 (`a:and_b(pk(X1), ..., s:pk(X5))`):** Its satisfaction has `5` items (`5 * 65 = 325` bytes) with `varint_len(5) = 1`, giving `witness_size(sat) = 326`. Its dissatisfaction has `5` `PushZero` items (`5` bytes) with `varint_len(5) = 1`, giving `witness_size(dissat) = 6`. The computed sort key is `326 - 6 = 320`, matching its true marginal payload delta `325 - 5 = 320`.
   - **Branch 2 (`a:multi_a(1, J1..J253)`):** Unavailable signatures force dissatisfaction with `253` `PushZero` items (`253` bytes), guaranteeing that the combined Tapscript witness exceeds `252` items under either branch (`515` items for `{K1}` vs `261` items for `{X1..X5}`, both having outer `varint_len = 3`).
4. **Inversion:** Because `320 < 321`, both `Satisfaction::thresh` and `Satisfaction::thresh_mall` rank Branch 1 ahead of Branch 0 and choose Branch 1 even though Branch 0 produces a strictly smaller witness (`18050` vs `18051` in `Plan::witness_size`, and `18054` vs `18055` serialized BIP 141 witness bytes). The constant 4-byte difference between `Plan::witness_size` and actual BIP 141 `Witness::size()` reflects `Placeholder::TapScript` (`17436` B script missing its 3-byte length varint) and `Placeholder::TapControlBlock` (`33` B control block missing its 1-byte length varint) at `src/util.rs` L35–36, previously noted in `FND-026959`; both metrics identically show the `+1` WU mis-selection.

### Prior-art distinction

- **`FND-142647` (accepted, low):** Targets the separate repository `shrincsnet/rust-miniscript-dev` (`PIN-R4-net-miniscript` @ `5365f5e1`, targets `IMP-net-miniscript` and `COD-net-miniscript-psbt-mr-witness`, `src/miniscript/satisfy.rs` blob `174d997c`, lines 786–802 / 1076–1093 / 1194–1205) and used static Python verification only. `SatoshiPortal/bdk-hashcover` (`PIN-EXT-ext-bdk-hashcover-miniscript` @ `6db34cb14f8b40e9a9603f52b5036f554a472d39`, `src/miniscript/satisfy.rs` blob `19324ea8`, lines 745–761 / 1032–1056 / 1150–1169) is a separate repository and external campaign pin, following the accepted cross-pin precedent of `FND-130407` vs `FND-005975`, and is verified here with a compiled `cargo test`.
- **`FND-130407` (accepted, low):** Targets the same `bdk-hashcover` miniscript pin, but covers a distinct root cause and call site: `ItemSize for Vec<u8>` omitting per-item CompactSize length prefixes in P2MR leaf selectors (`construct_mr_witness` and `Mr::get_satisfaction`), whereas this finding covers per-substack item-count CompactSize overcharging in Tapscript `Satisfaction::thresh` / `Satisfaction::thresh_mall` during `Descriptor::plan` / `Descriptor::plan_mall`.
- **`FND-050386` (accepted, medium):** Targets the same pin, but covers `MrLeaf::satisfy` accepting unvalidated short proprietary signature entries.

## Reproduction script

Clean-room Rust integration test (`tests/thresh_plan_repro.rs`) compiled and executed against unmodified `SatoshiPortal/bdk-hashcover` commit `6db34cb14f8b40e9a9603f52b5036f554a472d39` using fresh synthetic distinct x-only keys and synthetic 64-byte `SIGHASH_DEFAULT` Schnorr signatures:

```rust
use std::collections::BTreeMap;
use std::str::FromStr;

use bitcoin::secp256k1::{Keypair, Secp256k1, SecretKey, XOnlyPublicKey};
use bitcoin::taproot::{Signature as TaprootSignature, TapLeafHash};
use bitcoin::{TapSighashType, Witness};
use miniscript::descriptor::{DefiniteDescriptorKey, DescriptorPublicKey, SinglePub, SinglePubKey};
use miniscript::plan::Assets;
use miniscript::{Descriptor, Satisfier};

fn synthetic_xonly_key(secp: &Secp256k1<bitcoin::secp256k1::All>, index: u32) -> (Keypair, XOnlyPublicKey) {
    let mut secret_bytes = [0u8; 32];
    secret_bytes[28..32].copy_from_slice(&index.to_be_bytes());
    let sk = SecretKey::from_slice(&secret_bytes).expect("nonzero synthetic scalar");
    let kp = Keypair::from_secret_key(secp, &sk);
    let (xonly, _parity) = XOnlyPublicKey::from_keypair(&kp);
    (kp, xonly)
}

fn xonly_to_dpk(xonly: XOnlyPublicKey) -> DescriptorPublicKey {
    DescriptorPublicKey::Single(SinglePub {
        origin: None,
        key: SinglePubKey::XOnly(xonly),
    })
}

struct SyntheticTapSatisfier {
    sigs: BTreeMap<XOnlyPublicKey, TaprootSignature>,
}

impl Satisfier<DefiniteDescriptorKey> for SyntheticTapSatisfier {
    fn lookup_tap_leaf_script_sig(
        &self,
        pk: &DefiniteDescriptorKey,
        _leaf_hash: &TapLeafHash,
    ) -> Option<TaprootSignature> {
        let dpk: DescriptorPublicKey = pk.clone().into();
        if let DescriptorPublicKey::Single(sp) = dpk {
            if let SinglePubKey::XOnly(xonly) = sp.key {
                return self.sigs.get(&xonly).copied();
            }
        }
        None
    }
}

#[test]
fn thresh_plan_selects_heavier_witness_at_253_item_boundary() {
    let secp = Secp256k1::new();

    // Fresh synthetic distinct x-only keys: K (internal), K1..K254, X1..X5, J1..J253.
    let (_kp_int, internal_key) = synthetic_xonly_key(&secp, 1);

    let mut k_keys = Vec::with_capacity(254);
    let mut k_kps = Vec::with_capacity(254);
    for i in 0..254u32 {
        let (kp, pk) = synthetic_xonly_key(&secp, 100 + i);
        k_kps.push(kp);
        k_keys.push(pk);
    }

    let mut x_keys = Vec::with_capacity(5);
    let mut x_kps = Vec::with_capacity(5);
    for i in 0..5u32 {
        let (kp, pk) = synthetic_xonly_key(&secp, 1000 + i);
        x_kps.push(kp);
        x_keys.push(pk);
    }

    let mut j_keys = Vec::with_capacity(253);
    for i in 0..253u32 {
        let (_kp, pk) = synthetic_xonly_key(&secp, 2000 + i);
        j_keys.push(pk);
    }

    let k_list = k_keys.iter().map(|k| k.to_string()).collect::<Vec<_>>().join(",");
    let j_list = j_keys.iter().map(|k| k.to_string()).collect::<Vec<_>>().join(",");

    let desc_str = format!(
        "tr({},thresh(1,utv:multi_a(1,{}),a:and_b(pk({}),a:and_b(pk({}),a:and_b(pk({}),a:and_b(pk({}),s:pk({}))))),a:multi_a(1,{})))",
        internal_key,
        k_list,
        x_keys[0],
        x_keys[1],
        x_keys[2],
        x_keys[3],
        x_keys[4],
        j_list
    );

    let desc = Descriptor::<DefiniteDescriptorKey>::from_str(&desc_str)
        .expect("descriptor must parse and satisfy Tapscript sanity checks");
    desc.sanity_check().expect("descriptor must pass sanity_check()");

    // Build Assets for {K1}, {X1..X5}, and {K1, X1..X5}.
    let assets_k1 = Assets::new().add(xonly_to_dpk(k_keys[0]));

    let mut assets_x1_x5 = Assets::new();
    for &xk in &x_keys {
        assets_x1_x5 = assets_x1_x5.add(xonly_to_dpk(xk));
    }

    let mut assets_both = Assets::new().add(xonly_to_dpk(k_keys[0]));
    for &xk in &x_keys {
        assets_both = assets_both.add(xonly_to_dpk(xk));
    }

    // Build synthetic 64-byte Schnorr signatures (SIGHASH_DEFAULT) for Plan::satisfy wire check.
    let dummy_msg = bitcoin::secp256k1::Message::from_digest([0x42u8; 32]);
    let mut sig_map = BTreeMap::new();
    sig_map.insert(
        k_keys[0],
        TaprootSignature {
            signature: secp.sign_schnorr_no_aux_rand(&dummy_msg, &k_kps[0]),
            sighash_type: TapSighashType::Default,
        },
    );
    for (kp, &xk) in x_kps.iter().zip(x_keys.iter()) {
        sig_map.insert(
            xk,
            TaprootSignature {
                signature: secp.sign_schnorr_no_aux_rand(&dummy_msg, kp),
                sighash_type: TapSighashType::Default,
            },
        );
    }
    let stfr = SyntheticTapSatisfier { sigs: sig_map };

    // Non-malleable Descriptor::plan
    let plan_k1 = desc.clone().plan(&assets_k1).expect("{K1} plan must succeed");
    let plan_x = desc.clone().plan(&assets_x1_x5).expect("{X1..X5} plan must succeed");
    let plan_both = desc.clone().plan(&assets_both).expect("{K1, X1..X5} plan must succeed");

    let (wit_k1, _) = plan_k1.satisfy(&stfr).expect("{K1} satisfy");
    let (wit_x, _) = plan_x.satisfy(&stfr).expect("{X1..X5} satisfy");
    let (wit_both, _) = plan_both.satisfy(&stfr).expect("{K1, X1..X5} satisfy");

    let wire_k1 = Witness::from_slice(&wit_k1).size();
    let wire_x = Witness::from_slice(&wit_x).size();
    let wire_both = Witness::from_slice(&wit_both).size();

    println!(
        "plan {{K1}}:          witness_size={} satisfaction_weight={} template_len={} wire_witness_bytes={}",
        plan_k1.witness_size(),
        plan_k1.satisfaction_weight(),
        plan_k1.witness_template().len(),
        wire_k1
    );
    println!(
        "plan {{X1..X5}}:      witness_size={} satisfaction_weight={} template_len={} wire_witness_bytes={}",
        plan_x.witness_size(),
        plan_x.satisfaction_weight(),
        plan_x.witness_template().len(),
        wire_x
    );
    println!(
        "plan {{K1, X1..X5}}:  witness_size={} satisfaction_weight={} template_len={} wire_witness_bytes={}",
        plan_both.witness_size(),
        plan_both.satisfaction_weight(),
        plan_both.witness_template().len(),
        wire_both
    );

    // Also verify plan_mall exhibits the same mis-selection.
    let plan_mall_k1 = desc.clone().plan_mall(&assets_k1).expect("{K1} plan_mall");
    let plan_mall_x = desc.clone().plan_mall(&assets_x1_x5).expect("{X1..X5} plan_mall");
    let plan_mall_both = desc.plan_mall(&assets_both).expect("{K1, X1..X5} plan_mall");

    let (mwit_k1, _) = plan_mall_k1.satisfy(&stfr).expect("{K1} plan_mall satisfy");
    let (mwit_x, _) = plan_mall_x.satisfy(&stfr).expect("{X1..X5} plan_mall satisfy");
    let (mwit_both, _) = plan_mall_both.satisfy(&stfr).expect("{K1, X1..X5} plan_mall satisfy");

    println!(
        "plan_mall {{K1}}:         witness_size={} template_len={} wire_witness_bytes={}",
        plan_mall_k1.witness_size(),
        plan_mall_k1.witness_template().len(),
        Witness::from_slice(&mwit_k1).size()
    );
    println!(
        "plan_mall {{X1..X5}}:     witness_size={} template_len={} wire_witness_bytes={}",
        plan_mall_x.witness_size(),
        plan_mall_x.witness_template().len(),
        Witness::from_slice(&mwit_x).size()
    );
    println!(
        "plan_mall {{K1, X1..X5}}: witness_size={} template_len={} wire_witness_bytes={}",
        plan_mall_both.witness_size(),
        plan_mall_both.witness_template().len(),
        Witness::from_slice(&mwit_both).size()
    );

    // Confirm the defect: {K1} is strictly smaller than {X1..X5}, yet {K1, X1..X5} picks {X1..X5}.
    assert!(plan_k1.witness_size() < plan_x.witness_size());
    assert_eq!(plan_both.witness_size(), plan_x.witness_size());
    assert!(plan_both.witness_size() > plan_k1.witness_size());
    assert_eq!(plan_both.witness_template().len(), plan_x.witness_template().len());
    assert!(wire_k1 < wire_x);
    assert_eq!(wire_both, wire_x);

    assert!(plan_mall_k1.witness_size() < plan_mall_x.witness_size());
    assert_eq!(plan_mall_both.witness_size(), plan_mall_x.witness_size());
}
```

Exact verbatim stdout from one run of `cargo test --test thresh_plan_repro -- --nocapture` (all printed metrics and pass status identical across 2 consecutive runs; elapsed duration varies per run; 0 test compiler warnings):

```text
running 1 test
plan {K1}:          witness_size=18050 satisfaction_weight=18054 template_len=515 wire_witness_bytes=18054
plan {X1..X5}:      witness_size=18051 satisfaction_weight=18055 template_len=261 wire_witness_bytes=18055
plan {K1, X1..X5}:  witness_size=18051 satisfaction_weight=18055 template_len=261 wire_witness_bytes=18055
plan_mall {K1}:         witness_size=18050 template_len=515 wire_witness_bytes=18054
plan_mall {X1..X5}:     witness_size=18051 template_len=261 wire_witness_bytes=18055
plan_mall {K1, X1..X5}: witness_size=18051 template_len=261 wire_witness_bytes=18055
test thresh_plan_selects_heavier_witness_at_253_item_boundary ... ok

test result: ok. 1 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 4.42s
```

## Subagent verification

The `gemini` subagent (`antigravity`, role `clean-room research and dynamic verification`) performed the MCP search and deduplication across 167 fetched records, verified all SHA-1 blob hashes and line ranges on commit `6db34cb14f8b40e9a9603f52b5036f554a472d39`, wrote and ran the clean-room Rust test across two `cargo test` passes with identical printed metrics, and confirmed all validator checks; the coordinator independently verified the blob hashes, line anchors, deduplication results, and verbatim test output with no claims overruled.
