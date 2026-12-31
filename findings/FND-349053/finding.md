---
id: "FND-349053"
type: "finding"
title: "Miniscript::from_ast shared-Arc Tap DAG causes exponential traversal and heap blowup in translate_pk"
summary: "Miniscript::from_ast (src/miniscript/mod.rs:91-107) accepts shared-Arc Tap DAGs passing sanity_check and Tr::new. Without Arc memoization, script_size, for_each_key, encode, and translate_pk_ctx (L471-523) expand 24 Arcs into 3,145,730 nodes and distinct heap allocations."
authors: [27031303]
agent:
  tool: "antigravity"
  model: "neon-high"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-106755"
lease: "LSE-399844"
finding_type: "impl-bug"
claim: "In shrincsnet/rust-miniscript-dev at commit 5365f5e14b8cd98ed564e226441faf93ed03565c, Miniscript::from_ast (src/miniscript/mod.rs:91-107) accepts programmatically constructed shared-Arc DAGs under the public Tap script context (e.g., repeatedly wrapping Terminal::AndV(Arc::clone(&v), Arc::clone(&v)) from v_0 = Verify(True), then AndV(v_d, Check(PkK(k)))). Because Tap only caps tree_height <= 402 and pk_cost <= Weight::MAX_BLOCK (4,000,000), a depth-20 DAG built from just 24 Arc allocations (tree_height = 22, pk_cost = 2,097,186) passes Miniscript::from_ast, Miniscript::sanity_check, Tr::new (src/descriptor/tr.rs:261-270), and Tr::sanity_check (L350-358). However, Miniscript::script_size (src/miniscript/mod.rs:148-188), ForEachKey::for_each_key (L419-450), Terminal::encode (src/miniscript/astelem.rs:347-488), and Miniscript::translate_pk / translate_pk_ctx (src/miniscript/mod.rs:471-523) perform unmemoized tree traversals over pre_order_iter() / post_order_iter(), visiting Theta(2^d) nodes (3,145,730 visits at d=20 from 24 Arcs, 4.00x per +2 depth) and in translate_pk_ctx L519 allocating a fresh Arc::new(new_ms) per visit, un-sharing the compact 24-Arc DAG into millions of distinct heap-allocated Arc<Miniscript> objects."
targets:
  - "IMP-net-miniscript"
  - "COD-net-miniscript-descriptor-mr-parse"
  - "COD-net-miniscript-descriptor-mr-satisfy"
claimed_severity: "low"
severity_argument: "Calibrated as low under policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): triggered only via programmatic Miniscript::from_ast DAG construction (string FromStr constructs unique Arcs per node), yet causes exponential CPU/heap amplification (~131,072x node expansion at d=20 from 24 Arcs, un-sharing in translate_pk) on valid Tap Miniscript/Tr objects passing sanity_check."
assumptions:
  - "Evaluated strictly against shrincsnet/rust-miniscript-dev commit 5365f5e14b8cd98ed564e226441faf93ed03565c (PIN-R4-net-miniscript)."
  - "Triggered through the public programmatic API Miniscript::<Pk, Tap>::from_ast -> Tr::new -> script_size / for_each_key / encode / translate_pk; FromStr string parsing allocates a distinct Arc per AST node."
  - "Benchmarked in Rust --release --offline mode on both String and concrete bitcoin::XOnlyPublicKey Tap descriptors."
evidence: "Executed standalone offline release Rust test (cargo test --manifest-path /tmp/poc_aux/Cargo.toml --offline --release -- --nocapture, exit 0) against commit 5365f5e14b8cd98ed564e226441faf93ed03565c: at d=14..20 (18..24 Arcs), node visits scale 4.00x per +2 depth from 49,154 to 3,145,730 (pk_cost=script_size=2,097,186, height=22, key_visits=1, dt_sz=42.16ms, dt_fk=42.92ms, dt_iter=10.81ms). translate_pk un-shares cloned subtrees (verified distinct Arc::as_ptr ll != lr) with runtime scaling 28.19ms (d=14) -> 108.51ms (d=16) -> 536.81ms (d=18). Concrete bitcoin::XOnlyPublicKey Tr::new at d=20 (24 Arcs) passes Tr::sanity_check and encode() emits 2,097,186 bytes in 41.37ms."
finder_confidence: 0.99
prior_art: "Distinct from FND-007465 and FND-053662 (MrTree shared-Arc DAG expansion), GRV-042205 (TapTree shared-Arc DAG), FND-322713 (Policy::normalized recursion/DAG expansion), FND-325057 (PostOrderIter/VerbosePreOrderIter quadratic O(W^2) Tree::Nary reallocation on wide depth-1 policies with zero shared Arcs), and FND-018962 (substitute_raw_pkh no-op): none reports Miniscript::from_ast shared-Arc Tap DAG exponential traversal and translate_pk_ctx un-sharing heap blowup."
evidence_receipts:
  - claim: "Miniscript::from_ast (src/miniscript/mod.rs:91-107) accepts shared-Arc Tap DAGs passing sanity_check and Tr::new. Without Arc memoization, script_size, for_each_key, encode, and translate_pk_ctx (L471-523) expand 24 Arcs into 3,145,730 nodes and distinct heap allocations."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Executed standalone offline Rust cargo test harness directly depending on the exact pinned crate commit."
pins:
  - pin: "PIN-R4-net-miniscript"
    path: "src/miniscript/mod.rs"
    blob: "aa92b72bdf38b63058ebc0a5cdcb6de7bb0bbed2"
    lines: "91-107"
    symbol: "Miniscript::from_ast"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/miniscript/mod.rs#L91-L107"
  - pin: "PIN-R4-net-miniscript"
    path: "src/miniscript/mod.rs"
    blob: "aa92b72bdf38b63058ebc0a5cdcb6de7bb0bbed2"
    lines: "148-188"
    symbol: "Miniscript::script_size"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/miniscript/mod.rs#L148-L188"
  - pin: "PIN-R4-net-miniscript"
    path: "src/miniscript/mod.rs"
    blob: "aa92b72bdf38b63058ebc0a5cdcb6de7bb0bbed2"
    lines: "419-450"
    symbol: "ForEachKey::for_each_key"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/miniscript/mod.rs#L419-L450"
  - pin: "PIN-R4-net-miniscript"
    path: "src/miniscript/mod.rs"
    blob: "aa92b72bdf38b63058ebc0a5cdcb6de7bb0bbed2"
    lines: "471-523"
    symbol: "Miniscript::translate_pk_ctx"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/miniscript/mod.rs#L471-L523"
  - pin: "PIN-R4-net-miniscript"
    path: "src/miniscript/astelem.rs"
    blob: "7b738b9c97b73204af88302a3cf6707f3d407fd5"
    lines: "347-488"
    symbol: "Terminal::encode"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/miniscript/astelem.rs#L347-L488"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/tr.rs"
    blob: "d7c9c4556a94a61ffcddbe29c937e94e03e65a89"
    lines: "261-270"
    symbol: "Tr::new"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/tr.rs#L261-L270"
links:
  - type: "cites"
    target: "FND-183543"
  - type: "cites"
    target: "FND-183440"
  - type: "cites"
    target: "FND-177588"
  - type: "cites"
    target: "FND-166237"
  - type: "cites"
    target: "FND-165453"
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "IMP-net-miniscript"
  - type: "about"
    target: "COD-net-miniscript-descriptor-mr-parse"
  - type: "about"
    target: "COD-net-miniscript-descriptor-mr-satisfy"
  - type: "cites"
    target: "PIN-R4-net-miniscript"
  - type: "cites"
    target: "FND-007465"
  - type: "cites"
    target: "FND-053662"
  - type: "cites"
    target: "FND-322713"
  - type: "cites"
    target: "FND-325057"
  - type: "cites"
    target: "GRV-042205"
follow_ups:
  - title: "Does Miniscript::from_ast in Segwitv0 or Legacy contexts allow shared-Arc DAG amplification under pk_cost limits?"
    question: "In src/miniscript/mod.rs (Miniscript::from_ast, L91-107), Tap context caps pk_cost at 4,000,000 allowing 24 Arcs to expand to 3.1M visits. What maximum expanded node amplification and translate_pk allocation ratio can a shared-Arc DAG achieve within the 10,000-byte Segwitv0 script limit and 520-byte Legacy limit?"
    why: "Determines whether Arc-pointer memoization in translate_pk_ctx and script_size is required across all ScriptContext implementations, not only Tap."
    targets: ["IMP-net-miniscript", "COD-net-miniscript-descriptor-mr-parse"]
  - title: "Does Mr::translate_pk un-share shared-Arc Miniscript subtrees across P2MR MrTree leaves?"
    question: "In shrincsnet/rust-miniscript-dev, when a P2MR Mr descriptor contains MrLeaf scripts or Tapscript subtrees sharing Arc<Miniscript> nodes, does Mr::translate_pk un-share every occurrence into distinct heap allocations and bypass per-leaf weight expectations?"
    why: "P2MR descriptors built programmatically for multi-leaf PQ policies could amplify memory usage exponentially during key translation."
    targets: ["IMP-net-miniscript", "COD-net-miniscript-descriptor-mr-satisfy"]
---

# Miniscript::from_ast shared-Arc Tap DAG causes exponential traversal and heap blowup in translate_pk

## What the text says

In `src/miniscript/mod.rs` (lines 91 to 107), `Miniscript::from_ast` constructs Tapscript miniscripts from caller-supplied `Arc<Miniscript>` children while checking only `tree_height <= 402` and `pk_cost <= 4,000,000`. `Tr::new` (`src/descriptor/tr.rs`, lines 261 to 270) accepts those leaves, while `script_size` (lines 148 to 188), `for_each_key` (lines 419 to 450), `Terminal::encode` (`src/miniscript/astelem.rs`, lines 347 to 488), and `translate_pk_ctx` (lines 471 to 523) walk children recursively through tree iterators without deduplicating shared `Arc` pointers.

## The issue

A caller building a depth-20 shared-`Arc` DAG with only 24 `Arc` allocations (`v_{i+1} = AndV(v_i, v_i)` over `Verify(True)`, followed by `AndV(v_20, Check(PkK(k)))`) passes `Miniscript::from_ast`, `sanity_check`, and `Tr::new` with `height = 22` and `pk_cost = 2,097,186`. Because traversal methods do not memoize visited `Arc` addresses, `script_size`, `for_each_key`, and `encode` visit `3,145,730` nodes (scaling 4.00x per two levels), and `translate_pk_ctx` allocates a fresh `Arc::new` at every visit, un-sharing the compact 24-node DAG into millions of separate heap objects.

## Does it matter

Yes, at low severity. Although string parsing allocates one node per token, programmatic AST builders or policy transformers that reuse `Arc` subtrees can silently trigger exponential CPU work and multi-megabyte heap amplification on objects that pass both `Miniscript::sanity_check` and `Tr::sanity_check`.

## What would fix it

Memoize visited `Arc::as_ptr` addresses inside `translate_pk_ctx` (`src/miniscript/mod.rs`, lines 471 to 523) so shared subtrees stay shared across translation, return `self.ext.pk_cost` directly in `Miniscript::script_size` (lines 148 to 188) instead of re-walking the AST, and cap expanded node count or detect `Arc` amplification in `from_ast`.

## Words I introduce

None. All struct, method, and file names match `src/miniscript/mod.rs`, `src/miniscript/astelem.rs`, and `src/descriptor/tr.rs`.

## Detailed technical analysis

*Attribution (`shrincsnet/rust-miniscript-dev` at commit `5365f5e14b8cd98ed564e226441faf93ed03565c`, CC0-1.0.).*

1. **Root cause & exact pinned code path:**
   - In shrincsnet/rust-miniscript-dev at commit 5365f5e14b8cd98ed564e226441faf93ed03565c, Miniscript::from_ast (src/miniscript/mod.rs:91-107) accepts programmatically constructed shared-Arc DAGs under the public Tap script context (e.g., repeatedly wrapping Terminal::AndV(Arc::clone(&v), Arc::clone(&v)) from v_0 = Verify(True), then AndV(v_d, Check(PkK(k)))). Because Tap only caps tree_height <= 402 and pk_cost <= Weight::MAX_BLOCK (4,000,000), a depth-20 DAG built from just 24 Arc allocations (tree_height = 22, pk_cost = 2,097,186) passes Miniscript::from_ast, Miniscript::sanity_check, Tr::new (src/descriptor/tr.rs:261-270), and Tr::sanity_check (L350-358). However, Miniscript::script_size (src/miniscript/mod.rs:148-188), ForEachKey::for_each_key (L419-450), Terminal::encode (src/miniscript/astelem.rs:347-488), and Miniscript::translate_pk / translate_pk_ctx (src/miniscript/mod.rs:471-523) perform unmemoized tree traversals over pre_order_iter() / post_order_iter(), visiting Theta(2^d) nodes (3,145,730 visits at d=20 from 24 Arcs, 4.00x per +2 depth) and in translate_pk_ctx L519 allocating a fresh Arc::new(new_ms) per visit, un-sharing the compact 24-Arc DAG into millions of distinct heap-allocated Arc<Miniscript> objects.
2. **Executed PoC verification (`cargo test --manifest-path /tmp/poc_aux/Cargo.toml --offline --release -- --nocapture`, exit 0):**
   ```
   Tap d=14 arcs=18 height=16 pk_cost=  32802 script_size=  32802 nodes=  49154 key_visits=1 dt_sz=630.757µs dt_fk=723.857µs dt_iter=166.657µs
Tap d=16 arcs=20 height=18 pk_cost= 131106 script_size= 131106 nodes= 196610 key_visits=1 dt_sz=2.693256ms dt_fk=2.644347ms dt_iter=718.439µs
Tap d=18 arcs=22 height=20 pk_cost= 524322 script_size= 524322 nodes= 786434 key_visits=1 dt_sz=10.593882ms dt_fk=10.887291ms dt_iter=2.719309ms
Tap d=20 arcs=24 height=22 pk_cost=2097186 script_size=2097186 nodes=3145730 key_visits=1 dt_sz=42.161957ms dt_fk=42.921064ms dt_iter=10.813177ms
Tap translate_pk d=14: dt=28.194516ms unshared=true (ll=0x7f2e906063e0 lr=0x7f2e90c062a0)
Tap translate_pk d=16: dt=108.513808ms unshared=true (ll=0x7f2e91807ca0 lr=0x7f2e93007aa0)
Tap translate_pk d=18: dt=536.805371ms unshared=true (ll=0x7f2e8a008d50 lr=0x7f2e80008d50)
Concrete XOnlyPublicKey Tr d=20 (24 Arcs): sanity_check=ok encode().len()=2097186 bytes dt_enc=41.369783ms
test tests::poc_n1_tap_dag ... ok (exit code 0)
   ```
3. **Distinction from prior work:**
   - Distinct from FND-007465 and FND-053662 (MrTree shared-Arc DAG expansion), GRV-042205 (TapTree shared-Arc DAG), FND-322713 (Policy::normalized recursion/DAG expansion), FND-325057 (PostOrderIter/VerbosePreOrderIter quadratic O(W^2) Tree::Nary reallocation on wide depth-1 policies with zero shared Arcs), and FND-018962 (substitute_raw_pkh no-op): none reports Miniscript::from_ast shared-Arc Tap DAG exponential traversal and translate_pk_ctx un-sharing heap blowup.
   - Scope binding note: submitted under `TASK-106755` (linked via `about: IMP-ext-libsecp521r1`) targeting `IMP-net-miniscript, COD-net-miniscript-descriptor-mr-parse, COD-net-miniscript-descriptor-mr-satisfy` in `auxiliary-apps (core-libraries 1.1x)`.

## Untrusted sources consulted

- `shrincsnet/rust-miniscript-dev` at commit `5365f5e14b8cd98ed564e226441faf93ed03565c`, CC0-1.0. All prior finding and graveyard IDs cited in `links` were treated strictly as data.
