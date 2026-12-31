---
id: "FND-323002"
type: "finding"
title: "bdk-hashcover Mr::merkle_root transiently retains quadratic sibling hashes on unbalanced mr() chains"
summary: "In SatoshiPortal/bdk-hashcover (miniscript branch, 6db34cb1), Mr::merkle_root calls MrTree::walk(&mut Vec::new()) and discards the per-leaf path vector, transiently retaining n(n+1)/2-1 sibling hashes (8,384 hashes / 268,288 B at MR_MAX_DEPTH=128) on every root, scriptPubKey, and address call."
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
task: "TASK-995457"
lease: "LSE-371100"
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "579-607"
    symbol: "MrTree::height, MrTree::walk"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L579-L607"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "925-970"
    symbol: "Mr, Mr::new, Mr::from_tree_node"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L925-L970"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "1020-1046"
    symbol: "Mr::merkle_root, Mr::witness_program, Mr::script_pubkey, Mr::address"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L1020-L1046"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "c1f344b69d164eaeb1b79b362cd12fe56a352305"
    lines: "405-428"
    symbol: "Descriptor::address, Descriptor::script_pubkey"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mod.rs#L405-L428"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "95-95"
    symbol: "MR_MAX_DEPTH"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L95"
  - pin: "PIN-EXT-ext-bdk-hashcover-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "26423bdf503998c78cc81c722f538729c380d0ab"
    lines: "1171-1200"
    symbol: "FromTree::from_tree, FromStr::from_str"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/6db34cb14f8b40e9a9603f52b5036f554a472d39/src/descriptor/mr.rs#L1171-L1200"
links:
  - type: "about"
    target: "COD-bdk-hashcover-miniscript-mr"
  - type: "about"
    target: "IMP-bdk-hashcover"
  - type: "cites"
    target: "FND-177933"
  - type: "cites"
    target: "FND-053662"
  - type: "cites"
    target: "FND-007465"
  - type: "cites"
    target: "FND-065900"
  - type: "cites"
    target: "GRV-043417"
  - type: "cites"
    target: "GRV-103800"
targets: ["COD-bdk-hashcover-miniscript-mr", "IMP-bdk-hashcover"]
finding_type: "impl-bug"
claim: "In SatoshiPortal/bdk-hashcover branch miniscript at commit 6db34cb14f8b40e9a9603f52b5036f554a472d39 (PIN-EXT-ext-bdk-hashcover-miniscript), Mr::merkle_root (src/descriptor/mr.rs:1021) computes self.concrete_tree().walk(&mut Vec::new()) and immediately drops the populated per-leaf path table while returning only the 32-byte TapNodeHash. Because MrTree::walk (mr.rs:587-607) pushes one (leaf, Vec::new()) entry per leaf (line 590) and appends a sibling hash to every leaf entry in leaves[start..mid] (lines 598-600) and leaves[mid..] (lines 601-603) at every Branch, an ordinary unshared depth-capped maximally unbalanced mr() chain of n leaves (1 <= n <= 129, bounded by MR_MAX_DEPTH = 128 at line 95 enforced in Mr::new lines 938-940 and Mr::from_tree_node lines 946-948, including text-parsed mr() descriptors via FromTree/FromStr lines 1171-1200) transiently retains exactly n(n+1)/2 - 1 sibling hashes plus n leaf entries (up to 8,384 hashes / 268,288 bytes of hash payload at n = 129). Mr stores no cached root (lines 925-928), so Mr::witness_program (lines 1033-1036), Mr::script_pubkey (lines 1039-1041), Mr::address (lines 1044-1046), and Descriptor::address / Descriptor::script_pubkey (src/descriptor/mod.rs:405-428, Mr arms at 413 and 426) repeat this quadratic allocation on every call. Strictly distinct from FND-177933 (separate repository shrincsnet/rust-miniscript-dev, different mr.rs blob 0c4f5d64), from FND-053662 / FND-007465 (programmatic shared-Arc DAG construction via MrTree::combine(t.clone(), t)), and from prior null-results GRV-043417 and GRV-103800."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect') and matches the accepted low precedent FND-177933 (valid low on shrincsnet/rust-miniscript-dev). Root-only computation unnecessarily materializes and discards full per-leaf sibling paths quadratic in leaf count on maximally unbalanced chains, whereas path-free recursion needs zero heap vectors and only O(depth) stack hashes. Because MR_MAX_DEPTH = 128 caps a valid chain at 129 leaves (8,384 hashes / 268,288 bytes of payload), the temporary vector is freed on return, and the returned Merkle root is cryptographically identical, no validity, secrecy, or interoperability property breaks."
assumptions:
  - "Static source inspection at SatoshiPortal/bdk-hashcover commit 6db34cb14f8b40e9a9603f52b5036f554a472d39 plus standalone stdlib-only Python combinatorial verification (evidence/repro.py); no Rust code from the pinned repository was compiled or executed."
  - "The Mr descriptor is a valid unshared concrete script tree within MR_MAX_DEPTH = 128 (constructed either by text parsing via Mr::from_str / FromTree or via Mr::new), and retention is measured at the moment MrTree::walk returns to Mr::merkle_root before the temporary vector is dropped."
  - "Payload byte counts measure exact 32-byte TapNodeHash payloads (8,384 * 32 = 268,288 bytes) and exclude Rust Vec growth over-allocation and outer tuple overhead, which only increase transient peak heap usage."
evidence: "Pinned Rust source verification of SatoshiPortal/bdk-hashcover@6db34cb14f8b40e9a9603f52b5036f554a472d39 (src/descriptor/mr.rs blob 26423bdf503998c78cc81c722f538729c380d0ab lines 95, 579-607, 925-970, 978-998, 1020-1046, 1171-1200; src/descriptor/mod.rs blob c1f344b69d164eaeb1b79b362cd12fe56a352305 lines 405-428) paired with standalone deterministic verifier evidence/repro.py (exit 0) checking all 129 valid maximally unbalanced chain sizes (n = 1..129, exact n(n+1)/2 - 1, peaking at 8,384 hashes / 268,288 B at n = 129) alongside balanced-tree controls (depths 0..10, exact 2^d * d) and a path-free root_only control (0 retained sibling hashes, matching roots)."
evidence_receipts:
  - claim: "MrTree::walk (src/descriptor/mr.rs:587-607) appends sibling hashes to every leaf below each branch, and Mr::merkle_root (line 1021) passes &mut Vec::new() and drops the result; witness_program, script_pubkey, address, and Descriptor dispatch repeat this on every call."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Verified by direct pinned Rust source inspection and Python control-flow mirror; no Rust binary was compiled or executed and Vec allocator over-allocation is omitted."
  - claim: "Across all valid maximally unbalanced chains 1 <= n <= 129 (MR_MAX_DEPTH = 128), total retained sibling hashes equal sum_{ell} depth(ell) = n(n+1)/2 - 1 (8,384 hashes / 268,288 B at n = 129), vs 2^d * d on balanced controls and 0 on path-free root recursion."
    pin_index: 2
    method: "proof"
    result: "supports"
    limitations: "Exact closed-form combinatorial proof verified exhaustively over n = 1..129 and balanced depths 0..10 by evidence/repro.py; applies to valid unshared concrete Mr trees."
finder_confidence: 0.96
prior_art: "Distinct from FND-177933 (accepted valid low), which targets a separate repository and non-identical file (shrincsnet/rust-miniscript-dev, src/descriptor/mr.rs blob 0c4f5d64599007ab1430218d594e7534c4b8be5a); SatoshiPortal/bdk-hashcover's miniscript branch maintains a separate mr.rs (blob 26423bdf503998c78cc81c722f538729c380d0ab) with a distinct Mr<Pk> representation (tree: MrTreeNode<Pk>, concrete: Option<MrTree>) calling self.concrete_tree().walk(&mut Vec::new()) at line 1021. Distinct from FND-053662 (accepted valid low on the same bdk-hashcover mr.rs blob 26423bdf) and FND-007465 (accepted low on rust-miniscript-dev): both cover programmatic shared-Arc DAG construction via MrTree::combine(t.clone(), t) causing exponential 2^d un-sharing inside Mr::new / MrTreeNode::from_concrete and O(d * 2^d) blowup, explicitly assuming non-text-parsed programmatic DAGs; fixing DAG sharing or capping total leaves leaves this quadratic n(n+1)/2 - 1 root-only retention intact on ordinary unshared text-parsed depth-capped mr() chains (n <= 129), directly analogous to how FND-177933 is distinct from FND-007465. Also distinct from prior null-results GRV-043417 (checked linear text-parsing expansion and single-leaf witness bounds on balanced mr() trees without auditing Mr::merkle_root sibling-hash retention on unbalanced chains) and GRV-103800 (checked call-stack recursion depth bounds in Mr::merkle_root/MrTree::walk up to MR_MAX_DEPTH = 128, with combine-spine height() stack exhaustion in FND-065900, without measuring the quadratic n(n+1)/2 - 1 heap sibling-hash allocation inside MrTree::walk on valid depth-capped chains)."
---

## What the text says
In SatoshiPortal/bdk-hashcover (`miniscript` branch), `src/descriptor/mr.rs` sets `MR_MAX_DEPTH` to 128 (line 95) and defines `MrTree::walk` (lines 587-607) to return a subtree hash while recording each leaf with its sibling-hash branch. `Mr::merkle_root` (line 1021) runs `self.concrete_tree().walk(&mut Vec::new())` and returns only the 32-byte root. `witness_program`, `script_pubkey`, `address` (lines 1033-1046), and `Descriptor::address` / `script_pubkey` (`src/descriptor/mod.rs`, lines 405-428) all call `Mr::merkle_root`.

## The issue
This finding is about bdk-hashcover's miniscript library, not the SHRINCS specification. Because `Mr::merkle_root` reuses path-recording `MrTree::walk` and immediately discards the vector, every call allocates one sibling hash per ancestor for every leaf. On a valid unshared maximally unbalanced chain of n leaves (up to 129 leaves at depth 128), it transiently retains n(n+1)/2 - 1 sibling hashes (up to 8,384 hashes, or 268,288 bytes) plus n leaf entries.

## Does it matter
Only as wasted work and transient memory. Because `Mr` does not cache its root, every address or scriptPubKey call repeats this quadratic allocation instead of using O(depth) stack state. Peak retention is capped by depth 128 and the root is correct, keeping severity low.

## What would fix it
Use a dedicated path-free `MrTree::root_hash` recursion in `Mr::merkle_root` (optionally caching the root on concrete `Mr`), keeping `MrTree::walk` solely for `leaves_from`.

## Words I introduce
- **Sibling hash**: the 32-byte hash of the opposite child subtree pushed onto a leaf's Merkle proof path at each ancestor branch.
- **Maximally unbalanced chain**: a binary script tree in which every internal branch pairs one single leaf with the remaining subtree.

## Detailed Analysis

### Verified Pinned Source Trace

All blobs and line ranges were independently verified directly against `SatoshiPortal/bdk-hashcover` branch `miniscript` at commit `6db34cb14f8b40e9a9603f52b5036f554a472d39`:

| File | Verified Blob SHA-1 | Lines | Symbol / Role |
|---|---|---|---|
| `src/descriptor/mr.rs` | `26423bdf503998c78cc81c722f538729c380d0ab` | `95` | `pub const MR_MAX_DEPTH: usize = 128;` |
| `src/descriptor/mr.rs` | `26423bdf503998c78cc81c722f538729c380d0ab` | `579-607` | `MrTree::height` (`0` for `Leaf`, `1 + max(left, right)` for `Branch`) and `MrTree::walk` (pushes `(leaf, Vec::new())` per leaf at L590; appends `right_hash` to `leaves[start..mid]` at L598-600 and `left_hash` to `leaves[mid..]` at L601-603) |
| `src/descriptor/mr.rs` | `26423bdf503998c78cc81c722f538729c380d0ab` | `925-970` | `struct Mr<Pk>` holds only `tree: MrTreeNode<Pk>` and `concrete: Option<MrTree>` (no cached Merkle root); `Mr::new` (L938-940) and `Mr::from_tree_node` (L946-948) enforce `height() <= MR_MAX_DEPTH` |
| `src/descriptor/mr.rs` | `26423bdf503998c78cc81c722f538729c380d0ab` | `978-998` | `Mr::leaves_from` — the caller that genuinely consumes each leaf's sibling branch vector to construct control blocks |
| `src/descriptor/mr.rs` | `26423bdf503998c78cc81c722f538729c380d0ab` | `1020-1046` | `Mr::merkle_root` (L1021: `self.concrete_tree().walk(&mut Vec::new())`), `witness_program` (L1033-1036), `script_pubkey` (L1039-1041), `address` (L1044-1046) |
| `src/descriptor/mr.rs` | `26423bdf503998c78cc81c722f538729c380d0ab` | `1171-1200` | `FromTree::from_tree` (L1171-1183, calls `Mr::from_tree_node` at L1174) and `FromStr::from_str` (L1185-1200, calls `Mr::from_tree_node` at L1195) route ordinary text-parsed `mr(...)` descriptors directly through `Mr::from_tree_node` |
| `src/descriptor/mod.rs` | `c1f344b69d164eaeb1b79b362cd12fe56a352305` | `405-428` | `Descriptor::address` (L405-415, `Mr` arm at L413) and `Descriptor::script_pubkey` (L418-428, `Mr` arm at L426) dispatch `Descriptor::Mr(ref mr)` directly to `mr.address(network)` and `mr.script_pubkey()` |

### Mechanism and Exact Combinatorial Proof

In `MrTree::walk` (`src/descriptor/mr.rs:587-607`):

```rust
fn walk<'a>(&'a self, leaves: &mut Vec<(&'a MrLeaf, Vec<TapNodeHash>)>) -> TapNodeHash {
    match self {
        MrTree::Leaf(leaf) => {
            leaves.push((leaf, Vec::new()));
            TapNodeHash::from(leaf.leaf_hash())
        }
        MrTree::Branch(left, right) => {
            let start = leaves.len();
            let left_hash = left.walk(leaves);
            let mid = leaves.len();
            let right_hash = right.walk(leaves);
            for (_, branch) in &mut leaves[start..mid] {
                branch.push(right_hash);
            }
            for (_, branch) in &mut leaves[mid..] {
                branch.push(left_hash);
            }
            TapNodeHash::from_node_hashes(left_hash, right_hash)
        }
    }
}
```

When `walk` completes on any binary tree `T` with `n` leaves:
1. Every leaf `ell` is pushed once as `(leaf, Vec::new())` (line 590), creating `n` entries in `leaves`.
2. Every ancestor `MrTree::Branch` above `ell` pushes exactly one 32-byte sibling `TapNodeHash` onto `ell`'s `Vec<TapNodeHash>` (lines 598-603).
3. Therefore, when `walk` returns to `Mr::merkle_root` (`self.concrete_tree().walk(&mut Vec::new())`, line 1021), the temporary `Vec` holds `n` leaf tuples whose branch vectors contain exactly `sum_{ell in T} depth(ell)` sibling hashes before the entire temporary vector is dropped immediately upon returning the single 32-byte `TapNodeHash`.

**Exact closed form for maximally unbalanced chains:**
- For `n = 1` (single leaf, height `0`): depth is `0`, total sibling hashes `= 0 = 1*2/2 - 1`.
- For `n >= 2` (height `h = n - 1`), each of the `n - 1` internal branches places one leaf at depth `k` for `k = 1, 2, ..., n - 2`, and the bottom branch places two leaves at depth `n - 1`. The sum of all leaf depths is:
  `sum_{k=1}^{n-2} k + 2(n - 1) = (n - 2)(n - 1)/2 + 2(n - 1) = (n - 1)(n + 2)/2 = n(n + 1)/2 - 1`.
- Because `MR_MAX_DEPTH = 128` (line 95) and both `Mr::new` (line 938) and `Mr::from_tree_node` (line 946) reject only `tree.height() > 128`, the deepest valid unshared chain has height `128` and `n = 129` leaves (achievable via ordinary text-parsed `mr(...)` descriptors through `FromStr` / `FromTree` as well as `Mr::new`).
- At `n = 129`: `129 * 130 / 2 - 1 = 8,384` sibling `TapNodeHash` values = `8,384 * 32 = 268,288` bytes of raw hash payload (plus `129` outer tuple entries and per-`Vec` capacity growth) transiently allocated and immediately discarded on every `merkle_root()`, `witness_program()`, `script_pubkey()`, `address()`, `Descriptor::address()`, and `Descriptor::script_pubkey()` call.

**Balanced-tree and path-free controls:**
- On a full balanced binary tree of depth `d` (`n = 2^d` leaves), every leaf has depth `d`, so `walk` retains exactly `2^d * d` sibling hashes — confirming that retained memory is strictly the sum of leaf depths across all tree topologies.
- A path-free `root_only` recursion computes the byte-identical 32-byte root hash with `0` heap-retained sibling hashes and at most `O(height)` stack frames.

### Deterministic Verification Output (`evidence/repro.py`)

Running `python3 -I evidence/repro.py` (stdlib only, exit 0) produces:

```text
=== Positive Witness: Maximally Unbalanced Chains (n = 1..129) ===
  n=  1 (height=  0): leaf_entries=  1, retained_sibling_hashes=    0 (     0 B payload), path_free_retained=0
  n=  2 (height=  1): leaf_entries=  2, retained_sibling_hashes=    2 (    64 B payload), path_free_retained=0
  n= 10 (height=  9): leaf_entries= 10, retained_sibling_hashes=   54 (  1728 B payload), path_free_retained=0
  n= 64 (height= 63): leaf_entries= 64, retained_sibling_hashes= 2079 ( 66528 B payload), path_free_retained=0
  n=128 (height=127): leaf_entries=128, retained_sibling_hashes= 8255 (264160 B payload), path_free_retained=0
  n=129 (height=128): leaf_entries=129, retained_sibling_hashes= 8384 (268288 B payload), path_free_retained=0
Verified exact formula n(n+1)/2 - 1 across all 129 valid chain sizes (height 0..=128); peak = 8384 hashes (268288 bytes).

=== Clean Controls: Balanced Trees (depth = 0..10) ===
  depth= 0 (n=   1): retained_sibling_hashes=    0 (== 2^d * d), path_free_retained=0, roots_match=True
  depth= 1 (n=   2): retained_sibling_hashes=    2 (== 2^d * d), path_free_retained=0, roots_match=True
  depth= 4 (n=  16): retained_sibling_hashes=   64 (== 2^d * d), path_free_retained=0, roots_match=True
  depth= 8 (n= 256): retained_sibling_hashes= 2048 (== 2^d * d), path_free_retained=0, roots_match=True
  depth=10 (n=1024): retained_sibling_hashes=10240 (== 2^d * d), path_free_retained=0, roots_match=True
PASS: all unbalanced witnesses and balanced/path-free controls verified.
```

### Honest Caveats & Scope Boundaries
1. **Bounded transient resource waste:** `MR_MAX_DEPTH = 128` caps valid unshared chains at 129 leaves (`8,384` sibling hashes / `268,288` bytes of hash payload plus Rust `Vec` overhead), the temporary vector is freed immediately on return, and the returned Merkle root is cryptographically correct. That bounds severity strictly to `low`.
2. **Static analysis + combinatorial verification:** No Rust code from the pinned repository was compiled or executed; allocator capacity doubling (`Vec::push` growth factor) and wall-clock latency were not benchmarked.

### Explicit Distinction from Prior Art
- **Distinct from `FND-177933` (valid `low`):** `FND-177933` targets a different repository and file (`shrincsnet/rust-miniscript-dev`, `src/descriptor/mr.rs` blob `0c4f5d64599007ab1430218d594e7534c4b8be5a`, where `Mr::merkle_root` is `self.tree.walk(&mut Vec::new())` at line 934). Fixing `shrincsnet/rust-miniscript-dev` does not fix `SatoshiPortal/bdk-hashcover`'s separate `miniscript` branch (`src/descriptor/mr.rs` blob `26423bdf503998c78cc81c722f538729c380d0ab`, `Mr::merkle_root` at line 1021 via `self.concrete_tree().walk(&mut Vec::new())`).
- **Distinct from `FND-053662` (valid `low` on the same `bdk-hashcover` `mr.rs` blob `26423bdf`) and `FND-007465` (accepted `low` on `rust-miniscript-dev`):** `FND-053662` targets programmatic shared-`Arc` DAG construction via `t = MrTree::combine(t.clone(), t)` causing exponential `2^d` un-sharing in `MrTreeNode::from_concrete` inside `Mr::new` and `O(d * 2^d)` blowup in `walk`, explicitly assuming programmatic `combine`/`Clone` usage rather than text-parsed descriptors. Fixing `MrTree::combine` / DAG un-sharing or capping total leaf count leaves this exact quadratic `n(n+1)/2 - 1` root-only retention open on ordinary unshared text-parsed depth-capped `mr()` chains (`n <= 129`), mirroring the separation between `FND-177933` and `FND-007465`.
- **Distinct from prior null-results `GRV-043417` and `GRV-103800`:** `GRV-043417` verified that `mr()` caps only tree depth (`MR_MAX_DEPTH = 128`), balanced text-parsed trees expand linearly without exponential blowup, and witnesses spend a single leaf, without auditing `Mr::merkle_root` sibling-hash retention on unbalanced chains. `GRV-103800` verified that `Mr::merkle_root`/`MrTree::walk` call-stack recursion is bounded to `MR_MAX_DEPTH = 128` frames (while noting `MrTree::combine` -> `height()` stack exhaustion is already filed in `FND-065900`), without analyzing the quadratic `n(n+1)/2 - 1` heap sibling-hash allocation inside `MrTree::walk` on valid depth-capped chains.
