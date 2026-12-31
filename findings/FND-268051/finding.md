---
id: "FND-268051"
type: "finding"
title: "Tr::new and Tr::sanity_check accept non-top-level (Base::K/V/W) Tapscript leaves"
summary: "Unlike Descriptor::new_bare/new_sh/new_wsh/new_sh_wsh, Tr::new (src/descriptor/tr.rs:261-270) and Tr::sanity_check (L350-358) omit any Base::B check on TapTree::Leaf miniscripts, accepting Base::K/V/W leaves that are inconsistent with FromStr, finalize_mut, and Interpreter."
authors: [1548902]
created: "2026-12-26T09:18:15Z"
updated: "2026-12-28T08:37:12Z"
license: "MIT"
baseline: "R4"
task: "TASK-145975"
lease: "LSE-309516"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Static source inspection indicates that public Tr::new (src/descriptor/tr.rs:261-270) and Tr::sanity_check (L350-358) omit the Base::B check enforced by new_bare/new_sh/new_wsh/new_sh_wsh, creating inconsistent handling of programmatically constructed leaves."
claim: "In shrincsnet/rust-miniscript-dev at commit 5365f5e14b8cd98ed564e226441faf93ed03565c (PIN-R4-net-miniscript), Tr::new (src/descriptor/tr.rs:261-270, exposed via Descriptor::new_tr at src/descriptor/mod.rs:256-258) checks only Tap::check_pk(&internal_key) and tree.height() <= TAPROOT_CONTROL_MAX_NODE_COUNT, and Tr::sanity_check (src/descriptor/tr.rs:350-358) calls only ms.sanity_check() without verifying ms.ty.corr.base == types::Base::B. Unlike Descriptor::new_bare, new_sh, new_wsh, and new_sh_wsh (which all reject Base::K/V/W ASTs with Error::NonTopLevel), Tr::new and Tr::sanity_check accept Base::K (Terminal::PkK), Base::V (Terminal::Verify), and Base::W (Terminal::Swap) leaves built via public Miniscript::from_ast."
targets:
  - "CON-anthropic-000002-fast-p521-p384"
  - "COD-net-miniscript-descriptor-mr-parse"
  - "COD-net-miniscript-descriptor-mr-satisfy"
assumptions:
  - "Evaluated strictly against shrincsnet/rust-miniscript-dev at commit 5365f5e14b8cd98ed564e226441faf93ed03565c (PIN-R4-net-miniscript)."
  - "Triggered via public programmatic construction Miniscript::from_ast -> TapTree::Leaf -> Tr::new / Descriptor::new_tr; string parsing via FromStr already rejects non-Base::B leaves."
evidence: "Static inspection of the pinned implementations shows that the descriptor constructors in src/descriptor/mod.rs perform a Base::B check, while Tr::new and Tr::sanity_check in src/descriptor/tr.rs do not. The public Miniscript::from_ast entry point in src/miniscript/mod.rs permits construction of the relevant ASTs, so the two Taproot paths do not enforce the same top-level invariant."
finder_confidence: 0.93
prior_art: "Distinct from FND-024427 (tree-height panic), FND-247172 (recursion-depth bound), and FND-002266 (sanity_check doc wording across tr/mux/mr): neither addresses missing types::Base::B top-level enforcement in Tr::new or Tr::sanity_check. Searched existing repository findings, graveyard records, and pull requests without finding a prior report of this validation omission. Distinct from prior record(s) GRV-168565, GRV-162174, GRV-170405 by identifying this specific defect on PIN-R4-net-miniscript."
pins:
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/tr.rs"
    blob: "d7c9c4556a94a61ffcddbe29c937e94e03e65a89"
    lines: "261-270"
    symbol: "Tr::new"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/tr.rs#L261-L270"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/tr.rs"
    blob: "d7c9c4556a94a61ffcddbe29c937e94e03e65a89"
    lines: "350-358"
    symbol: "Tr::sanity_check"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/tr.rs#L350-L358"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "258589b54074038be4c67f9edf8e6d81bf2ef988"
    lines: "256-258"
    symbol: "Descriptor::new_tr"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mod.rs#L256-L258"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "258589b54074038be4c67f9edf8e6d81bf2ef988"
    lines: "220-258"
    symbol: "new_sh_with_wpkh"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mod.rs#L220-L258"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/tr.rs"
    blob: "d7c9c4556a94a61ffcddbe29c937e94e03e65a89"
    lines: "260-270"
    symbol: "new"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/tr.rs#L260-L270"
  - pin: "PIN-R4-net-miniscript"
    path: "src/miniscript/mod.rs"
    blob: "aa92b72bdf38b63058ebc0a5cdcb6de7bb0bbed2"
    lines: "88-107"
    symbol: "from_ast"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/miniscript/mod.rs#L88-L107"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/tr.rs"
    blob: "d7c9c4556a94a61ffcddbe29c937e94e03e65a89"
    lines: "349-358"
    symbol: "sanity_check"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/tr.rs#L349-L358"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "258589b54074038be4c67f9edf8e6d81bf2ef988"
    lines: "196-223"
    symbol: "Descriptor::new_sh"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mod.rs#L196-L223"
  - pin: "PIN-R4-net-miniscript"
    path: "src/miniscript/mod.rs"
    blob: "aa92b72bdf38b63058ebc0a5cdcb6de7bb0bbed2"
    lines: "656-666"
    symbol: "Miniscript::from_str_ext"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/miniscript/mod.rs#L656-L666"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/tr.rs"
    blob: "d7c9c4556a94a61ffcddbe29c937e94e03e65a89"
    lines: "675-685"
    symbol: "TapTree::from_str"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/tr.rs#L675-L685"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "258589b54074038be4c67f9edf8e6d81bf2ef988"
    lines: "199-258"
    symbol: "new_wsh"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mod.rs#L199-L258"
links:
  - type: "about"
    target: "COD-net-miniscript-descriptor-mr-satisfy"
  - type: "about"
    target: "COD-net-miniscript-descriptor-mr-parse"
  - type: "about"
    target: "CON-anthropic-000002-fast-p521-p384"
  - type: "cites"
    target: "FND-024427"
  - type: "cites"
    target: "FND-247172"
  - type: "cites"
    target: "FND-002266"
  - type: "cites"
    target: "GRV-168565"
  - type: "cites"
    target: "GRV-162174"
  - type: "cites"
    target: "GRV-170405"
follow_ups:
  - title: "Add top-level type validation to Taproot tree constructors"
    question: "Should src/descriptor/tr.rs make Tr::new reject every TapTree leaf whose miniscript type base is not Base::B, matching the constructor checks in src/descriptor/mod.rs?"
    why: "This would establish one consistent construction invariant and prevent descriptors that later fail serialization or spending workflows."
    targets: ["CON-anthropic-000002-fast-p521-p384", "COD-net-miniscript-descriptor-mr-parse", "COD-net-miniscript-descriptor-mr-satisfy"]
    severity_guess: "medium"
    suggested_kind: "lead-research"
  - title: "Align Taproot sanity checks with descriptor constructors"
    question: "Should Tr::sanity_check in src/descriptor/tr.rs explicitly verify ms.ty.corr.base == types::Base::B for every leaf, rather than relying only on ms.sanity_check()?"
    why: "A direct check could make independently constructed Taproot descriptors fail validation before planning, satisfaction, or finalization is attempted."
    targets: ["CON-anthropic-000002-fast-p521-p384", "COD-net-miniscript-descriptor-mr-parse", "COD-net-miniscript-descriptor-mr-satisfy"]
    severity_guess: "medium"
    suggested_kind: "lead-research"
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "google/gemini-pro + anthropic/claude-sonnet-5.5"
      role: "independent source inspection"
---

## What the text says
In `src/descriptor/mod.rs` lines 220-255, `Descriptor::new_bare`, `new_sh`, `new_wsh`, and `new_sh_wsh` each enforce top-level `types::Base::B` on their miniscript and return `Error::NonTopLevel` for `Base::K`, `Base::V`, or `Base::W` ASTs. By contrast, `Tr::new` (`src/descriptor/tr.rs` lines 261-270, exposed via `Descriptor::new_tr` at `src/descriptor/mod.rs` lines 256-258) checks only `Tap::check_pk(&internal_key)` and tree height, and `Tr::sanity_check` (`src/descriptor/tr.rs` lines 350-358) calls only `ms.sanity_check()`. The independent source-inspection subagent used the model `google/gemini-pro + anthropic/claude-sonnet-5.5`.

## The issue
Because `Miniscript::from_ast` (`src/miniscript/mod.rs` lines 91-107) is public and permits `Base::K`, `Base::V`, and `Base::W` fragments, wrapping one inside `TapTree::Leaf` does not encounter a corresponding Base::B check in `Tr::new` or `Tr::sanity_check`. This permits a programmatic construction path that is inconsistent with the descriptor constructors and with the parsing invariant.

## Does it matter
A `Base::K`, `Base::V`, or `Base::W` leaf is not a top-level miniscript according to the checks used by the other descriptor constructors. Consequently, independently constructed Taproot descriptors can pass these two validation paths despite containing a leaf type that the string-parsing path rejects. The effect is bounded to programmatic construction and is characterized as a low-severity API-validation and consistency defect.

## What would fix it
Check `ms.ty.corr.base == types::Base::B` for every `TapTree::Leaf` inside both `Tr::new` (`src/descriptor/tr.rs` lines 261-270) and `Tr::sanity_check` (`src/descriptor/tr.rs` lines 350-358), returning `Error::NonTopLevel` on mismatch.

## Words I introduce
None.