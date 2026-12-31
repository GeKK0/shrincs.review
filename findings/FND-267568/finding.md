---
id: "FND-267568"
type: "finding"
finding_type: "impl-bug"
title: "Cargo.toml omits default-features = false on actual-serde, pulling std into no-std serde builds"
summary: "While mr.rs, Descriptor::Mr, DescriptorType::Mr and P2MR PSBT helpers contain no direct std items, Cargo.toml declares actual-serde without default-features = false, enabling serde's default std feature and breaking bare-metal no_std + serde builds."
claim: "Under --no-default-features --features no-std,serde on a bare-metal no_std target lacking std (such as thumbv7m-none-eabi), Cargo.toml line 29 declares actual-serde without default-features = false, enabling serde's default std feature and breaking compilation of Descriptor (including Descriptor::Mr) serialization, contrary to README.md lines 30-31 and 134-140 and contrib/test_vars.sh line 12."
authors: [83616987]
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-978020"
lease: "LSE-308982"
targets: ["COD-net-miniscript-descriptor-mr-variant"]
claimed_severity: "low"
severity_argument: "Fits policy/severity.yaml low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): Cargo.toml deviates from the documented no-std + serde build contract and breaks bare-metal compilation of Descriptor/Descriptor::Mr serialization without impairing cryptographic or consensus security."
finder_confidence: 0.95
assumptions:
  - "Static read-only inspection of shrincsnet/rust-miniscript-dev at 5365f5e14b8cd98ed564e226441faf93ed03565c (PIN-R4-net-miniscript); no Rust compilation or execution was performed (protocol F2/A4)."
  - "Cargo enables a dependency's default feature set whenever default-features = false is omitted; serde 1.0.x (including 1.0.103 and locked 1.0.199) defines default = [\"std\"], which links std and fails on bare-metal targets without std (such as thumbv7m-none-eabi)."
evidence: "Static audit of shrincsnet/rust-miniscript-dev@5365f5e14b8cd98ed564e226441faf93ed03565c: Cargo.toml L13-29 (actual-serde omits default-features = false while bech32 and bitcoin set it), README.md L30-31 and L134-140, contrib/test_vars.sh L10-12, embedded/Cargo.toml L18, src/lib.rs L76-111 and L754-819, src/macros.rs L23-92 (visit_string at L66), src/descriptor/mod.rs L35-45, L86, L150, L1000-1048, src/descriptor/mr.rs L75-97 and L1087-1115, src/descriptor/key.rs L1148-1167, src/psbt/mod.rs L12-13, L283-288, L1250-1260, and src/psbt/finalizer.rs L372-455, L538-541."
prior_art: "Checked MCP search, duplicate_check, and context_pack on COD-net-miniscript-descriptor-mr-variant. Prior records: GRV-130931 checked only 41 lines of src/descriptor/mod.rs and src/descriptor/mr.rs and concluded no-std,serde builds without inspecting Cargo.toml L29; GRV-131751 ran cargo check --lib --no-default-features --features 'no-std compiler trace serde rand base64' on host x86_64 where std exists, masking the bare-metal failure; FND-216238 documented the omitted pointer-width atomic requirement (alloc::sync::Arc in MrTree) for no-std builds; GRV-139214 recorded the intentional compile_error! when neither std nor no-std is enabled; GRV-133440 and GRV-141780 documented that serde is implemented on Descriptor<Pk> via serde_string_impl_pk! under feature serde rather than on Mr<Pk> directly; GRV-033552 noted serde pulling std in bdk-hashcover. None reported actual-serde omitting default-features = false in rust-miniscript-dev Cargo.toml."
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - role: "clean-room worker"
      tool: "antigravity"
      model: "gemini"
    - role: "red-team auditor"
      tool: "antigravity"
      model: "gemini"
  guardrail_encountered: false
pins:
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "258589b54074038be4c67f9edf8e6d81bf2ef988"
    lines: "1000-1048"
    symbol: "Descriptor FromStr, Debug, Display, serde_string_impl_pk!"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mod.rs#L1000-L1048"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "0c4f5d64599007ab1430218d594e7534c4b8be5a"
    lines: "75-97"
    symbol: "mr module imports"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mr.rs#L75-L97"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/key.rs"
    blob: "a343a82c57763069d32664134a1aad17271e18da"
    lines: "1148-1167"
    symbol: "DescriptorPublicKey serde Deserialize and Serialize"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/key.rs#L1148-L1167"
  - pin: "PIN-R4-net-miniscript"
    path: "src/psbt/mod.rs"
    blob: "9f57a3dc1693fd8447c52ba7198b9eb49b76bd27"
    lines: "283-288"
    symbol: "PsbtInputSatisfier::lookup_mr_sig"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/psbt/mod.rs#L283-L288"
  - pin: "PIN-R4-net-miniscript"
    path: "src/psbt/finalizer.rs"
    blob: "09a92efde269cf0e2e97b9d30bd95602b57f3bac"
    lines: "372-428"
    symbol: "construct_mr_witness and mr_spend_commitment_check"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/psbt/finalizer.rs#L372-L428"
links:
  - type: "about"
    target: "COD-net-miniscript-descriptor-mr-variant"
  - type: "cites"
    target: "GRV-130931"
  - type: "cites"
    target: "GRV-131751"
  - type: "cites"
    target: "FND-216238"
follow_ups: []
---

## What the text says

README.md (lines 30-31 and 134-140) states that disabling default features and enabling no-std makes the crate usable without std and that any feature combination should compile. contrib/test_vars.sh (line 12) lists serde under FEATURES_WITH_NO_STD. Cargo.toml sets default-features = false on bech32 (line 25) and bitcoin (line 26), but declares actual-serde with package = "serde", version = "1.0.103", optional = true (line 29).

## The issue

This issue is in rust-miniscript-dev, not the SHRINCS scheme itself. The Rust code for pub mod mr, Descriptor::Mr, DescriptorType::Mr, and P2MR PSBT helpers contains no direct std paths, and bare --no-default-features triggers the documented compile_error! in src/lib.rs (lines 98-99). However, Cargo.toml (line 29) omits default-features = false on actual-serde, so building with no-std and serde enables serde's default std feature. Host CI masks this because Linux toolchains provide std, while embedded/Cargo.toml (line 18) omits serde.

## Does it matter

Hardware signers and embedded wallets targeting bare-metal no_std architectures such as thumbv7m-none-eabi fail to compile Descriptor (including Descriptor::Mr) serialization with no-std and serde enabled because serde attempts to link std. No cryptographic or consensus property is broken.

## What would fix it

Add default-features = false and features = ["alloc"] to actual-serde in Cargo.toml (line 29), since serde_string_impl_pk! (src/macros.rs, line 66) overrides visit_string and src/descriptor/key.rs (line 1154) calls String::deserialize, both requiring serde's alloc feature. Enable serde in a bare-metal CI check.

## Words I introduce

None.

---

## Detailed Static Analysis

### 1. Audit of P2MR source code (`mr.rs`, `descriptor/mod.rs`, `psbt/`, `satisfy.rs`, `plan.rs`)

Static inspection of `shrincsnet/rust-miniscript-dev` at commit `5365f5e14b8cd98ed564e226441faf93ed03565c` (`PIN-R4-net-miniscript`) verifies that the unconditional P2MR code itself contains no direct `std`-only imports or trait implementations:

- **`src/lib.rs` (blob `6f6218606b9c54b115c3d964f371de85ca2756bd`):**
  - Line 76: `#![cfg_attr(all(not(feature = "std"), not(test)), no_std)]` activates `no_std` when `std` is disabled outside tests.
  - Lines 98-99: `#[cfg(not(any(feature = "std", feature = "no-std")))] compile_error!(...)` intentionally rejects bare `--no-default-features` (and `--no-default-features --features serde` without `no-std`), matching `README.md` lines 134-136 (already recorded in `GRV-139214`).
  - Lines 103-105: `#[cfg(not(feature = "std"))] #[macro_use] extern crate alloc;` provides `format!` and `vec!` macros in `no_std`.
  - Lines 754-819: internal `prelude` re-exports `alloc::{borrow::*, boxed::Box, collections::{VecDeque, BTreeMap, BTreeSet, BinaryHeap}, rc, slice, string::{String, ToString}, sync, vec::Vec}` under `all(not(feature = "std"), not(test))`, while `HashMap`/`HashSet` are only re-exported under `any(feature = "std", test)`. `impl error::Error for Error` (line 570) is gated on `#[cfg(feature = "std")]`.
- **`src/descriptor/mr.rs` (blob `0c4f5d64599007ab1430218d594e7534c4b8be5a`):**
  - Lines 75-97 import only `core::{convert::TryFrom, fmt, marker::PhantomData, str::FromStr}`, `bitcoin::*`, `sync::Arc` (from `crate::prelude::*`, noting the pointer-width atomic requirement already filed in `FND-216238`), `super::{checksum, mux}`, `crate::policy`, `crate::prelude::*`, `crate::util`, and crate traits/errors. Line 89 imports `super::mux::{ShrincsPk, SHRINCS_MAX_SIGNATURE_SIZE}`, and `src/descriptor/mux.rs` (blob `30c328b506f74a5de3cf6f6a0468747a2bf729ad`, lines 33-46) likewise uses only `core`, `bitcoin`, and `crate::prelude::*` with zero non-test `std` items.
  - Zero occurrences of `std::`, `HashMap`, `HashSet`, or custom `std::error::Error` impls across all 1,146 non-test lines (all errors use `crate::Error`).
  - `Display`, `Debug`, `FromStr`, `FromTree`, `Liftable`, and `ForEachKey` (lines 1073-1145) use only `core`, `alloc` macros (`format!`, `vec!`), and `checksum::Formatter` (`src/descriptor/checksum.rs`, blob `ec286f7e5553f2db1eea00e955f1d197d8165b19`, which uses `core`, `bech32`, and `crate::prelude::*`).
- **`src/descriptor/mod.rs` (blob `258589b54074038be4c67f9edf8e6d81bf2ef988`):**
  - `pub mod mr` (line 35), re-exports (line 44), `Descriptor::Mr(Mr<Pk>)` (line 86), `From<Mr<Pk>>` (lines 119-122), `DescriptorType::Mr` (line 150) and `segwit_version` (line 161), and all match arms (`desc_type`, `sanity_check`, `max_weight_to_satisfy*`, `address`, `script_pubkey`, `unsigned_script_sig`, `explicit_script`, `script_code`, `get_satisfaction*`, `plan*`, `translate_pk`, `for_each_key`, `FromTree`, `FromStr`, `Debug`, `Display`) use only `core`, `alloc`/`prelude`, and `bitcoin`.
  - Line 1048 invokes `serde_string_impl_pk!(Descriptor, "a script descriptor");` (defined in `src/macros.rs`, blob `6e4631f622d3b4d8ffc4218280f23eea53504ecd`, lines 23-92 under `#[cfg(feature = "serde")]`), delegating `Serialize` to `Display` (`serializer.collect_str(&self)`) and `Deserialize` to `Descriptor::from_str`. `DescriptorType` derives only core traits (`Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, Debug`) with no serde impl.
- **`src/psbt/mod.rs` (blob `9f57a3dc1693fd8447c52ba7198b9eb49b76bd27`) and `src/psbt/finalizer.rs` (blob `09a92efde269cf0e2e97b9d30bd95602b57f3bac`):**
  - `PsbtInputSatisfier::lookup_mr_sig` (`src/psbt/mod.rs` lines 283-288), the `Descriptor::Mr` arm in `update_item` (lines 1250-1260), and `construct_mr_witness` / `mr_spend_commitment_check` / `interpreter_inp_check` / `finalize_input_helper` (`src/psbt/finalizer.rs` lines 372-455, 538-541) use only `core`, `BTreeMap`/`Vec` from `crate::prelude::*`, and `bitcoin`. All `impl error::Error` blocks in `src/psbt/mod.rs` (lines 73, 149, 1306, 1348, 1401) are gated on `#[cfg(feature = "std")]`.
- **`src/miniscript/satisfy.rs` (blob `174d997ca366b47d6f5a84566074bb4e42537ba0`) and `src/plan.rs` (blob `ce731cc6722bca63dd177c05cc49c5b3b0b9564f`):**
  - `Satisfier::lookup_mr_sig` (line 68) and `lookup_shrincs_sig` (line 58) use `Vec<u8>` from `prelude`; all `HashMap` satisfier impls (lines 172, 202, 238, 275) and `LoggerAssetProvider` (`src/plan.rs` lines 110-125) are gated on `#[cfg(feature = "std")]`.

### 2. Concrete manifest defect breaking bare-metal `no_std` + `serde` builds

In `Cargo.toml` (blob `0bfd757d4f632a045ab8e5bdc2b37a5cafc45725`, lines 13-29):

- Line 14: `default = ["std"]`
- Line 15: `std = ["bitcoin/std", "bitcoin/secp-recovery", "bech32/std"]`
- Line 16: `no-std = ["bech32/alloc"]`
- Line 20: `serde = ["actual-serde", "bitcoin/serde"]`
- Line 25: `bech32 = { version = "0.11.0", default-features = false }`
- Line 26: `bitcoin = { version = "0.32.6", default-features = false }`
- Line 29: `actual-serde = { package = "serde", version = "1.0.103", optional = true }`

Unlike `bech32` (line 25) and `bitcoin` (line 26), `actual-serde` (line 29) omits `default-features = false`. Because `serde` 1.0.x (locked at `1.0.199` in `Cargo-minimal.lock` blob `53971cd3937480a75acee8730a508cff87cb53e8` and `Cargo-recent.lock` blob `6e83b59a99f4b026845e088a084db5947a1ca9ce`) defines `default = ["std"]`, enabling `--no-default-features --features no-std,serde` activates `serde/std` unconditionally. Transitive verification confirms that `bitcoin 0.32.6` (which declares `serde` with `default-features = false, features = ["derive", "alloc"]`) and all of its `serde`-forwarding dependencies (`bitcoin_hashes 0.14.0`, `secp256k1 0.29.0`, `bitcoin-internals 0.3.0`, `bitcoin-units 0.1.2`) set `default-features = false` on `serde`, so `rust-miniscript-dev/Cargo.toml` line 29 is the sole trigger pulling `serde/std` under `--no-default-features --features no-std,serde` (and `bitcoin 0.32.6` itself serves as the MSRV-1.56.1 control for the proposed fix). Note that `Cargo.toml` line 29 is inherited unchanged from the upstream `rust-miniscript` merge base `8f54b5e3fb7129ed9fbed53f1cb9e6e62ea4c151` (`Cargo.toml` blob `65c0f24b7afb7d0539bdb354c0d619370c24b02f` line 29) rather than introduced by the `p2mr` branch, so it affects `Descriptor::Mr` alongside all other `Descriptor` variants.

### 3. Why CI and prior review missed it

1. `contrib/test_vars.sh` (blob `337c4e9215e29970a09debca848a080c1797e7de`, line 12) tests `FEATURES_WITH_NO_STD="compiler trace serde rand base64"` inside `.github/workflows/rust.yml` (blob `c7ce509b3ee9aaa351b667f77666cfb9b061b606`, `Stable`, `Nightly`, `MSRV`) on `ubuntu-latest` (`x86_64-unknown-linux-gnu`), where `std` exists in the host toolchain. Although `miniscript` itself compiles under `#![no_std]`, Cargo silently compiles `serde` with `std`. Likewise, `GRV-131751` ran `cargo check --lib --no-default-features --features "no-std compiler trace serde rand base64"` on host `x86_64` and observed exit 0 for the same reason.
2. The only bare-metal `no_std` CI job (`Embedded` in `.github/workflows/rust.yml` lines 227-247, targeting `thumbv7m-none-eabi`) builds `embedded/Cargo.toml` (blob `744c517334e17ea68e6322cefafb1be351e5de26`, line 18), which sets `default-features = false, features = ["no-std"]` without `"serde"`.
3. Prior record `GRV-130931` inspected only `src/descriptor/mod.rs` and `src/descriptor/mr.rs` (41 lines) without inspecting `Cargo.toml` line 29, so it did not observe the missing `default-features = false` on `actual-serde`.

### 4. Required fix detail (`alloc` feature on `serde`)

Simply adding `default-features = false` to `actual-serde` is insufficient on its own:

- `src/macros.rs` (blob `6e4631f622d3b4d8ffc4218280f23eea53504ecd`) line 66 (`serde_string_impl_pk!`, invoked for `Descriptor` at `src/descriptor/mod.rs` line 1048, `Miniscript` at `src/miniscript/mod.rs` line 696, and `Policy` at `src/policy/semantic.rs` line 287 / `src/policy/concrete.rs` line 890) overrides `serde::de::Visitor::visit_string(&self, v: String)`.
- `src/descriptor/key.rs` line 1154 (`Deserialize` for `DescriptorPublicKey`) calls `String::deserialize(deserializer)`.

Both `Visitor::visit_string` and `Deserialize` for `String` are gated in `serde` on `any(feature = "std", feature = "alloc")`. Therefore, `Cargo.toml` line 29 should declare:
`actual-serde = { package = "serde", version = "1.0.103", default-features = false, features = ["alloc"], optional = true }`
(compatible with the crate's Rust 1.56.1 MSRV, which predates Cargo 1.60 `dep?/feat` syntax, and matching `bitcoin 0.32.6`), and `embedded/` (or a bare-metal CI check on `thumbv7m-none-eabi`) should verify `no-std` + `serde`.

### Controls Worksheet (Research Method)

- **Pinned input:** `shrincsnet/rust-miniscript-dev@5365f5e14b8cd98ed564e226441faf93ed03565c`, `Cargo.toml` L13-30, `src/descriptor/mod.rs` L35-45, L86, L150, L1000-1048, `src/descriptor/mr.rs` L75-97, L1073-1145, `src/descriptor/mux.rs` L33-46, `src/macros.rs` L23-92.
- **Expected result:** Under `--no-default-features --features no-std,serde`, `miniscript` and all active dependencies stay `no_std` + `alloc` so `Descriptor<Pk>` (including `Descriptor::Mr`) compiles on bare-metal targets.
- **Observation:** `mr.rs`, `mux.rs`, `descriptor/mod.rs`, and P2MR PSBT helpers are free of direct `std` paths, and `bitcoin/serde` keeps `default-features = false`, but `Cargo.toml` L29 omits `default-features = false` on `actual-serde`, unconditionally activating `serde/std`.
- **Control and its result:** `bech32` (L25) and `bitcoin` (L26) in the same `[dependencies]` table both explicitly set `default-features = false`, and `no-std` (L16) enables `bech32/alloc`; only `actual-serde` (L29) lacks `default-features = false` and `alloc`.
- **Omitted checks:** Live `cargo check --target thumbv7m-none-eabi --no-default-features --features no-std,serde` compilation was not executed under protocol F2/A4 read-only constraints.

### Subagent Verification

- **Clean-room worker** (`antigravity`/`gemini`) statically audited `Cargo.toml`, `README.md`, `contrib/test_vars.sh`, `embedded/Cargo.toml`, `src/lib.rs`, `src/macros.rs`, `src/descriptor/{mod,mr,checksum,key}.rs`, `src/psbt/{mod,finalizer}.rs`, `src/miniscript/satisfy.rs`, and `src/plan.rs` at `PIN-R4-net-miniscript`, identifying the missing `default-features = false` on `actual-serde` (L29) and the `alloc` requirement for `visit_string` / `String::deserialize`.
- **Red-team auditor** (`antigravity`/`gemini`) independently re-verified all 14 blob SHAs and line citations, audited `src/descriptor/mux.rs`, confirmed `bitcoin 0.32.6` and all transitive `serde` crates set `default-features = false` (proving L29 is the sole trigger), traced upstream merge-base inheritance (`8f54b5e3fb7129ed9fbed53f1cb9e6e62ea4c151`), and added `GRV-131751` lineage coverage. All four auditor polish items were verified and applied before final validation.

### Attribution

- `shrincsnet/rust-miniscript-dev` at commit `5365f5e14b8cd98ed564e226441faf93ed03565c`, `Cargo.toml`, `Cargo-minimal.lock`, `Cargo-recent.lock`, `.github/workflows/rust.yml`, `README.md`, `contrib/test_vars.sh`, `embedded/Cargo.toml`, `src/lib.rs`, `src/macros.rs`, `src/descriptor/mod.rs`, `src/descriptor/mr.rs`, `src/descriptor/mux.rs`, `src/descriptor/checksum.rs`, `src/descriptor/key.rs`, `src/psbt/mod.rs`, `src/psbt/finalizer.rs`, `src/miniscript/mod.rs`, `src/miniscript/satisfy.rs`, `src/plan.rs`, `src/policy/semantic.rs`, `src/policy/concrete.rs`, `https://github.com/shrincsnet/rust-miniscript-dev/tree/5365f5e14b8cd98ed564e226441faf93ed03565c`, dedicated to the public domain under CC0-1.0. Not copied into this repository.
