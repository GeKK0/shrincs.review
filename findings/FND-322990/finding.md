---
id: "FND-322990"
type: "finding"
title: "bdk-hashcover miniscript mr() try_concrete collapses <0;0;1> to path 0 and DerivPaths panics OOB"
summary: "In SatoshiPortal/bdk-hashcover (miniscript 6db34cb1), parse_xkey_deriv accepts duplicate BIP 389 indices (<0;0;1>), fmt_derivation_paths drops the distinct third path (/1) so MrTreeNode::try_concrete builds a concrete path-0 MrTree, and unequal DerivPaths silently truncate or panic OOB."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
  subagents: []
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-995453"
lease: "LSE-371082"
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "831-840"
    symbol: "MrTreeNode::try_concrete"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L831-L840"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "945-1046"
    symbol: "Mr::from_tree_node, concrete_tree, script_pubkey, address"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L945-L1046"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "1114-1121"
    symbol: "Mr::translate_pk"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L1114-L1121"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/key.rs"
    blob: "af31d50570b59a49d834fae9dc73305481a85fc9"
    lines: "73-104"
    symbol: "DerivPaths::new, DescriptorMultiXKey"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/key.rs#L73-L104"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/key.rs"
    blob: "af31d50570b59a49d834fae9dc73305481a85fc9"
    lines: "392-411"
    symbol: "fmt_derivation_paths"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/key.rs#L392-L411"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/key.rs"
    blob: "af31d50570b59a49d834fae9dc73305481a85fc9"
    lines: "659-683"
    symbol: "DescriptorPublicKey::at_derivation_index"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/key.rs#L659-L683"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/key.rs"
    blob: "af31d50570b59a49d834fae9dc73305481a85fc9"
    lines: "800-902"
    symbol: "parse_xkey_deriv"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/key.rs#L800-L902"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/key.rs"
    blob: "af31d50570b59a49d834fae9dc73305481a85fc9"
    lines: "1063-1101"
    symbol: "DefiniteDescriptorKey::new, DefiniteDescriptorKey::from_str"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/key.rs#L1063-L1101"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "c1f344b69d164eaeb1b79b362cd12fe56a352305"
    lines: "659-677"
    symbol: "Descriptor::at_derivation_index"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mod.rs#L659-L677"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "c1f344b69d164eaeb1b79b362cd12fe56a352305"
    lines: "862-922"
    symbol: "Descriptor::is_multipath, Descriptor::into_single_descriptors"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mod.rs#L862-L922"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "Cargo.toml"
    blob: "09b514c206255d94d9979b34e476953d8351efb8"
    lines: "103-104"
    symbol: "[patch.crates-io] miniscript pin"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/Cargo.toml#L103-L104"
links:
  - type: "about"
    target: "COD-bdk-hashcover-miniscript-mr"
  - type: "about"
    target: "IMP-bdk-hashcover"
  - type: "cites"
    target: "FND-018226"
  - type: "cites"
    target: "FND-301433"
  - type: "cites"
    target: "FND-139636"
  - type: "cites"
    target: "GRV-193528"
targets: ["COD-bdk-hashcover-miniscript-mr", "IMP-bdk-hashcover"]
finding_type: "impl-bug"
claim: "In SatoshiPortal/bdk-hashcover branch miniscript at commit 6db34cb14f8b40e9a9603f52b5036f554a472d39 (PIN-EXT-ext-bdk-hashcover-miniscript, patched into bdk-hashcover via Cargo.toml:103-104), fork-added MrTreeNode::try_concrete (src/descriptor/mr.rs:831-840, invoked by Mr::from_tree_node at L968) re-parses each key via DefiniteDescriptorKey::from_str(&pk.to_string()) (src/descriptor/key.rs:1063-1101), amplifying two BIP 389 multipath defects in key.rs: (1) parse_xkey_deriv (key.rs:800-902) accepts duplicate BIP 389 indices such as mr(pk_mr(xpub/<0;0;1>)) into a 3-path MultiXPub [m/0, m/0, m/1], and fmt_derivation_paths (key.rs:392-411) enters its <...> branch only when paths.len() > 1 && child != &paths[1][i] (L397), so Display emits xpub/0 and silently drops the distinct third path (/1)—causing MrTreeNode::try_concrete to populate Mr.concrete = Some(MrTree) at path 0 so Mr::script_pubkey(), Mr::address(), Mr::merkle_root(), Mr::tree(), and Mr::leaves() (mr.rs:1018-1046) succeed at path 0 while Descriptor::is_multipath() is true (mod.rs:862 -> key.rs:686-691), Descriptor::at_derivation_index(0) returns Err(ConversionError::MultiKey) (mod.rs:659-677 -> key.rs:659-683, L679), and Descriptor::into_single_descriptors() (mod.rs:869-922) expands all three paths [xpub/0, xpub/0, xpub/1]; and (2) public DerivPaths::new (key.rs:78-84, re-exported at mod.rs:54) checks only !paths.is_empty() while DescriptorMultiXKey fields are pub (key.rs:95-104), so formatting unequal-length paths in fmt_derivation_paths panics out-of-bounds at &paths[1][i] (key.rs:397) for [2, 2, 1] followed by [2, 1] (and at p[i], key.rs:400, for [[2, 2, 1], [2, 2, 0], [2, 1]]), including during Mr::translate_pk (mr.rs:1114-1121 -> from_tree_node -> try_concrete), whereas the reversed ordering [2, 1] before [2, 2, 1] silently truncates paths[1]'s trailing /1 to /2/<1;2> without panicking."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect.') and matches decided precedents FND-018226 (low, valid on shrincsnet/rust-miniscript-dev), FND-301433 (low, valid on bdk-hashcover miniscript), and FND-139636 (low, valid on bdk-hashcover miniscript). Triggering requires malformed BIP 389 input (<0;0;1>) or unequal-length programmatic DerivPaths construction, with no consensus split, secret key leak, or signature forgery."
assumptions:
  - "A caller parses a BIP 389 multipath P2MR descriptor string with duplicate leading indices such as mr(pk_mr(xpub/<0;0;1>)), or programmatically constructs a DerivPaths with unequal path lengths and formats it or passes it through Mr::translate_pk."
  - "Verification is performed via read-only source inspection of pinned SatoshiPortal/bdk-hashcover commits 6db34cb14f8b40e9a9603f52b5036f554a472d39 and 30a15c6995f0318682f0fbda78baf60ad2d5305c plus a standalone Python control-flow model (no pinned Rust code compiled or executed)."
evidence: "Standalone stdlib Python control-flow verification (evidence/repro.py, exit 0) models parse_xkey_deriv, fmt_derivation_paths, MrTreeNode::try_concrete, at_derivation_index, into_single_descriptors, and DerivPaths::new, reproducing <0;0;1> dropping the distinct third path (/1) and collapsing to concrete path-0 xpub/0 while into_single_descriptors expands 3 paths, clean controls (<0;1;2> and wildcard <0;0;1>/*), both unequal-length DerivPaths orderings ([[2, 2, 1], [2, 1]] OOB panic at paths[1][2] vs [[2, 1], [2, 2, 1]] silent truncation to /2/<1;2>), 3-path [[2, 2, 1], [2, 2, 0], [2, 1]] OOB panic at p[2], and a fixed-code control."
evidence_receipts:
  - claim: "MrTreeNode::try_concrete (mr.rs:831-840) re-parses pk.to_string() for mr(pk_mr(xpub/<0;0;1>)), where parse_xkey_deriv (key.rs:800-902) accepts duplicates and fmt_derivation_paths (key.rs:392-411) drops the distinct third path (/1), caching path 0 while at_derivation_index(0) errors MultiKey."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Verified via direct git-blob source inspection and clean-room Python control-flow model (evidence/repro.py); pinned Rust crate was not compiled or executed."
  - claim: "DerivPaths::new (key.rs:78-84) checks only !paths.is_empty(), so fmt_derivation_paths (key.rs:392-411) panics OOB at &paths[1][i] (L397) for [[2, 2, 1], [2, 1]] and at p[i] (L400) for [[2, 2, 1], [2, 2, 0], [2, 1]], while [[2, 1], [2, 2, 1]] silently truncates /1 to /2/<1;2>."
    pin_index: 4
    method: "derivation"
    result: "supports"
    limitations: "Verified via static control-flow trace and Python model of key.rs L73-104, L392-411 and mr.rs L1114-1121; requires programmatic construction of unequal-length DerivPaths."
finder_confidence: 0.96
prior_art: "Distinct from FND-018226 (accepted, low), which targets a separate repository (shrincsnet/rust-miniscript-dev at 5365f5e1, PIN-R1-net-miniscript) and does not cover SatoshiPortal/bdk-hashcover (6db34cb1, PIN-EXT-ext-bdk-hashcover-miniscript) or the fork-added P2MR MrTreeNode::try_concrete collapse turning string-parseable mr(pk_mr(xpub/<0;0;1>)) into a concrete path-0 MrTree. Distinct from FND-301433 (accepted, low) and GRV-193528, which examine only programmatically built 1-path MultiXPub keys skipped by Mr::from_tree_node (not string-parseable 3-path <0;0;1> keys dropping the distinct third path /1 to collapse into path 0). Distinct from FND-139636 (accepted, low), which covers custom symbolic ToPublicKey types where try_concrete fails with concrete = None."
---

## What the text says
In SatoshiPortal/bdk-hashcover branch miniscript, `src/descriptor/mr.rs` calls fork-added `MrTreeNode::try_concrete` (lines 831-840) from `Mr::from_tree_node` (lines 945-970), re-parsing each key's formatted string via `DefiniteDescriptorKey::from_str`. In `src/descriptor/key.rs`, `parse_xkey_deriv` (lines 800-902) parses BIP 389 tuples, `fmt_derivation_paths` (lines 392-411) formats them, and `DerivPaths::new` (lines 78-84) constructs multipath lists.

## The issue
This finding is about bdk-hashcover's miniscript library, not the SHRINCS specification. `parse_xkey_deriv` accepts duplicate BIP 389 indices like `<0;0;1>`, while `fmt_derivation_paths` compares only `paths[0][i]` against `paths[1][i]`, emitting `/0` and dropping the distinct third path (`/1`). `MrTreeNode::try_concrete` therefore re-parses `xpub/0` into a concrete single-path tree at path `0` while `into_single_descriptors` expands three paths. Separately, `DerivPaths::new` omits equal-length checks, so unequal paths either panic out-of-bounds or silently truncate trailing steps.

## Does it matter
A string-parseable 3-path `mr()` descriptor gains a concrete `script_pubkey()` and `address()` at path `0` while `at_derivation_index(0)` errors `MultiKey` and `into_single_descriptors()` returns a distinct third branch, and unequal `DerivPaths` panic or truncate in formatting and `Mr::translate_pk`. No keys or funds are compromised, keeping severity low.

## What would fix it
Avoid string round-tripping in `MrTreeNode::try_concrete`, reject duplicate BIP 389 indices in `parse_xkey_deriv`, enforce equal path lengths in `DerivPaths::new`, and compare all `paths[1..]` in `fmt_derivation_paths`.

## Words I introduce
None.

## Detailed Analysis

### 1. Verified Source Locations and Blobs

All source files and line ranges were independently verified against pinned commits `6db34cb14f8b40e9a9603f52b5036f554a472d39` (`SatoshiPortal/bdk-hashcover` branch `miniscript`, `PIN-EXT-ext-bdk-hashcover-miniscript`, license `CC0-1.0`) and `30a15c6995f0318682f0fbda78baf60ad2d5305c` (`SatoshiPortal/bdk-hashcover` branch `master`, `PIN-EXT-ext-bdk-hashcover`, license `MIT OR Apache-2.0`):

| Pin | Path | Verified Blob SHA | Lines | Role |
|---|---|---|---|---|
| `PIN-EXT-ext-bdk-hashcover-miniscript` | `src/descriptor/mr.rs` | `26423bdf503998c78cc81c722f538729c380d0ab` | 831-840 | Fork-added `MrTreeNode::try_concrete` re-parses `&pk.to_string()` via `DefiniteDescriptorKey::from_str` |
| `PIN-EXT-ext-bdk-hashcover-miniscript` | `src/descriptor/mr.rs` | `26423bdf503998c78cc81c722f538729c380d0ab` | 945-1046, 1114-1121 | `Mr::from_tree_node` caches `Mr.concrete = Some(MrTree)` used by `script_pubkey`/`address`/`merkle_root`/`tree`/`leaves`; `Mr::translate_pk` invokes `from_tree_node` |
| `PIN-EXT-ext-bdk-hashcover-miniscript` | `src/descriptor/key.rs` | `af31d50570b59a49d834fae9dc73305481a85fc9` | 73-104 | `DerivPaths::new` checks only `!paths.is_empty()`; `DescriptorMultiXKey` fields are `pub` |
| `PIN-EXT-ext-bdk-hashcover-miniscript` | `src/descriptor/key.rs` | `af31d50570b59a49d834fae9dc73305481a85fc9` | 291-301, 392-411 | `Display` delegates to `fmt_derivation_paths`; L396 loops over `paths[0]`, L397 checks only `child != &paths[1][i]` and indexes unchecked at L397/L400 |
| `PIN-EXT-ext-bdk-hashcover-miniscript` | `src/descriptor/key.rs` | `af31d50570b59a49d834fae9dc73305481a85fc9` | 659-683, 686-717 | `DescriptorPublicKey::at_derivation_index` returns `Err(ConversionError::MultiKey)` at L679; `is_multipath`, `into_single_keys` |
| `PIN-EXT-ext-bdk-hashcover-miniscript` | `src/descriptor/key.rs` | `af31d50570b59a49d834fae9dc73305481a85fc9` | 800-902, 1063-1101 | `parse_xkey_deriv` (no duplicate check); `DefiniteDescriptorKey::from_str` |
| `PIN-EXT-ext-bdk-hashcover-miniscript` | `src/descriptor/mod.rs` | `c1f344b69d164eaeb1b79b362cd12fe56a352305` | 53-57, 659-677, 862-922 | Re-exports `DerivPaths`/`DescriptorMultiXKey`; `Descriptor::at_derivation_index`; `Descriptor::is_multipath`; `Descriptor::into_single_descriptors` expands all 3 paths |
| `PIN-EXT-ext-bdk-hashcover` | `Cargo.toml` | `09b514c206255d94d9979b34e476953d8351efb8` | 103-104 | `[patch.crates-io]` pins `miniscript` to commit `6db34cb14f8b40e9a9603f52b5036f554a472d39` |

### 2. Technical Trace

1. **Fork-added `MrTreeNode::try_concrete` string round-trip (`src/descriptor/mr.rs:831-840, 945-1046`):**
   Inside `Mr::from_tree_node` (`mr.rs:968`), `bdk-hashcover`'s P2MR fork attempts to build a concrete Merkle tree by calling `MrTreeNode::try_concrete` (`mr.rs:831-840`):
   ```rust
   fn try_concrete(&self) -> Result<Option<MrTree>, Error> {
       let secp = secp256k1::Secp256k1::verification_only();
       self.build_concrete(&mut |pk| {
           let def = match DefiniteDescriptorKey::from_str(&pk.to_string()) {
               Ok(def) => def,
               Err(_) => return Ok(None),
           };
           Ok(def.derive_public_key(&secp).ok().map(|p| XOnlyPublicKey::from(p.inner)))
       })
   }
   ```
   Because `try_concrete` determines definiteness by re-parsing `&pk.to_string()` instead of inspecting the typed `DescriptorPublicKey` variant directly, any lossy `Display` output directly corrupts `Mr.concrete`.

2. **Duplicate BIP 389 indices accepted (`src/descriptor/key.rs:800-902`) and silent drop of the distinct third path (`/1`) (`key.rs:392-411`):**
   `parse_xkey_deriv` (`key.rs:800-902`) splits `<...>` on `;` (L845-857) and folds each element into a separate `bip32::DerivationPath` (L875-899) without rejecting duplicate child indices. Thus `Descriptor::<DescriptorPublicKey>::from_str("mr(pk_mr(xpub/<0;0;1>))")` and `Mr::<DescriptorPublicKey>::from_str(...)` parse into a `DescriptorPublicKey::MultiXPub` holding three paths `[m/0, m/0, m/1]`.
   When `Display` calls `fmt_derivation_paths` (`key.rs:395-411`), it iterates over `paths[0]` (L396) and enters the `<...>` tuple branch only when `paths.len() > 1 && child != &paths[1][i]` (L397). Because `paths[0][0] == paths[1][0] == 0`, it emits `/0` and silently drops the distinct third path (`/1`, i.e., `paths[2]`). `pk.to_string()` therefore produces `"xpub/0"`, which `DefiniteDescriptorKey::from_str` (`key.rs:1063-1101`) accepts as a definite single-path `XPub`, causing `MrTreeNode::try_concrete` to populate `Mr.concrete = Some(MrTree)` at path `0`. Consequently:
   - `Mr::script_pubkey()`, `Mr::address()`, `Mr::merkle_root()`, `Mr::tree()`, and `Mr::leaves()` (`mr.rs:1018-1046`) all succeed using path `0` (without panicking in `concrete_tree()` at L975).
   - Simultaneously, `Descriptor::is_multipath()` (`mod.rs:862` -> `key.rs:686-691`) is `true`, `Descriptor::at_derivation_index(0)` (`mod.rs:659-677` -> `key.rs:659-683`, L679) returns `Err(ConversionError::MultiKey)`, and `Descriptor::into_single_descriptors()` (`mod.rs:869-922`) expands all three paths `[xpub/0, xpub/0, xpub/1]`, where the distinct third path (`/1`) produces a different scriptPubKey and address.

3. **Unequal-length `DerivPaths` — order-dependent OOB panics vs silent truncation (`key.rs:73-104, 392-411`, `mr.rs:1114-1121`):**
   Public `DerivPaths::new` (re-exported at `src/descriptor/mod.rs:54`) checks only `if paths.is_empty()` (`key.rs:78-84`) and never validates equal path lengths, while `DescriptorMultiXKey` exposes `pub derivation_paths: DerivPaths` (`key.rs:95-104`). Because `fmt_derivation_paths` loops over `paths[0]` (`key.rs:396`) and indexes `paths[1][i]` (`key.rs:397`) and `p[i]` (`key.rs:400`) unchecked:
   - **`[2, 2, 1]` followed by `[2, 1]`** (`paths = [m/2/2/1, m/2/1]`, lengths 3 and 2): `i = 0` emits `/2`, `i = 1` emits `/<2;1>`, and `i = 2` evaluates `&paths[1][2]` at **`key.rs:397`**, triggering an **out-of-bounds panic** (`index out of bounds: the len is 2 but the index is 2`).
   - **`[2, 1]` before `[2, 2, 1]`** (`paths = [m/2/1, m/2/2/1]`, lengths 2 and 3): `paths[0]` has length 2 (`i = 0, 1`), so `paths[1][0]` and `paths[1][1]` are both in bounds; `fmt_derivation_paths` does **not** panic and instead **silently truncates** `paths[1]`'s trailing `/1` step to `/2/<1;2>`.
   - **3-path `[[2, 2, 1], [2, 2, 0], [2, 1]]`** (lengths 3, 3, 2): at `i = 2`, `paths[0][2] (1) != paths[1][2] (0)` passes L397 and enters the `<...>` loop, where `p[2]` at **`key.rs:400`** triggers an **out-of-bounds panic** on `paths[2]`.
   - Passing any panicking unequal-length `MultiXPub` into `Mr::translate_pk` (`mr.rs:1114-1121`) calls `Mr::from_tree_node` -> `MrTreeNode::try_concrete` -> `pk.to_string()`, panicking during descriptor construction.

### 3. Reproduction Output (`evidence/repro.py`)

Running `python3 -I evidence/repro.py` (stdlib only, exit 0) produced:

```text
WITNESS 1 (<0;0;1> in mr() -> MrTreeNode::try_concrete):
  parsed kind=MultiXPub, paths=[[0], [0], [1]], is_multipath=True
  Display (pk.to_string()) = xpub661MyMwAqRbcFtXgS5sYJABqqG9YLmC4Q1Rdap9gSE8NqtwybGhePY2gZ29ESFjqJoCu1Rupje8YtGqsefD265TMg7usUDFdp6W1EGMcet8/0 (drops distinct third path /1)
  MrTreeNode::try_concrete -> Some(XPub path=[0])
  at_derivation_index(0) -> ('Err', 'ConversionError::MultiKey')
  into_single_descriptors count = 3, paths = [[0], [0], [1]]
CONTROL 1 (<0;1;2> in mr()):
  Display = xpub661MyMwAqRbcFtXgS5sYJABqqG9YLmC4Q1Rdap9gSE8NqtwybGhePY2gZ29ESFjqJoCu1Rupje8YtGqsefD265TMg7usUDFdp6W1EGMcet8/<0;1;2>
  MrTreeNode::try_concrete -> None
CONTROL 2 (wildcard <0;0;1>/* in mr()):
  Display = xpub661MyMwAqRbcFtXgS5sYJABqqG9YLmC4Q1Rdap9gSE8NqtwybGhePY2gZ29ESFjqJoCu1Rupje8YtGqsefD265TMg7usUDFdp6W1EGMcet8/0/* (distinct third path /1 still dropped)
  MrTreeNode::try_concrete -> None (blocked by wildcard)
WITNESS 2A (DerivPaths [[2, 2, 1], [2, 1]]): OOB panic at paths[1][2] (key.rs:397) (list index out of range)
WITNESS 2B (DerivPaths [[2, 1], [2, 2, 1]]): NO panic; silent truncation to /2/<1;2> (drops trailing /1)
WITNESS 2C (DerivPaths [[2, 2, 1], [2, 2, 0], [2, 1]]): OOB panic at p[2] (key.rs:400) (list index out of range)
CONTROL 3A (fixed parser rejects <0;0;1>): Duplicate index in BIP 389 multipath step
CONTROL 3B (fixed formatter & DerivPaths::new): Display=xpub661MyMwAqRbcFtXgS5sYJABqqG9YLmC4Q1Rdap9gSE8NqtwybGhePY2gZ29ESFjqJoCu1Rupje8YtGqsefD265TMg7usUDFdp6W1EGMcet8/<0;0;1>, try_concrete=None, unequal=None
ALL CHECKS PASSED.
```

### 4. Distinction from Prior Art

- **`FND-018226` (accepted, low):** Filed solely against `shrincsnet/rust-miniscript-dev` (`PIN-R1-net-miniscript`, commit `5365f5e1`). Does not cover the separate external-campaign repository `SatoshiPortal/bdk-hashcover` (`PIN-EXT-ext-bdk-hashcover-miniscript`, `6db34cb1`) or the fork-added P2MR `MrTreeNode::try_concrete` concrete-tree collapse where string-parseable `mr(pk_mr(xpub/<0;0;1>))` drops the distinct third path (`/1`) and silently populates `Mr.concrete = Some(MrTree)` at path `0`.
- **`FND-301433` (accepted, low) & `GRV-193528`:** Cover only programmatically constructed 1-path `MultiXPub` keys skipped by `Mr::from_tree_node`'s `0 | 1 => {}` match arm, not string-parseable 3-path `<0;0;1>` descriptors dropping the distinct third path (`/1`) to collapse into path `0` via `fmt_derivation_paths` and `MrTreeNode::try_concrete`.
- **`FND-139636` (accepted, low):** Covers symbolic custom `ToPublicKey` keys whose `Display` fails `DefiniteDescriptorKey::from_str` (`concrete: None`), the opposite failure mode from `<0;0;1>` falsely succeeding in `MrTreeNode::try_concrete`.
