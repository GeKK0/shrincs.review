# Evidence: `Descriptor::plan` Empty-Path Panic in `SatoshiPortal/bdk-hashcover` (`6db34cb1`)

## Target & Verified Blobs
- Repository: `SatoshiPortal/bdk-hashcover`, branch `miniscript`, commit `6db34cb14f8b40e9a9603f52b5036f554a472d39` (`PIN-EXT-ext-bdk-hashcover-miniscript`)
- `src/plan.rs`: blob `ce731cc6722bca63dd177c05cc49c5b3b0b9564f` (`is_key_direct_child_of` L538-554, panic at L548)
- `src/descriptor/mod.rs`: blob `c1f344b69d164eaeb1b79b362cd12fe56a352305` (`Descriptor::plan` L534-560)
- `src/descriptor/key.rs`: blob `af31d50570b59a49d834fae9dc73305481a85fc9` (`master_fingerprint` L519-554, `full_derivation_paths` L591-609)

## Environment
- `rustc 1.100.0 (0ef1bc386 2026-11-09)`
- `cargo 1.100.0`
- Crate dependencies: `miniscript v12.3.8` (unmodified checkout of `6db34cb14f8b40e9a9603f52b5036f554a472d39`), `bitcoin v0.32.103`

## Standalone Reproduction Harness (`src/main.rs`)

```rust
use std::panic;
use std::str::FromStr;
use std::sync::{Arc, Mutex};

use miniscript::plan::Assets;
use miniscript::{DefiniteDescriptorKey, Descriptor, DescriptorPublicKey};

fn run_case(label: &str, desc_str: &str, asset_str: &str) {
    let desc: Descriptor<DefiniteDescriptorKey> =
        Descriptor::from_str(desc_str).expect("valid descriptor");
    let asset_key = DescriptorPublicKey::from_str(asset_str).expect("valid asset key");
    let assets = Assets::new().add(asset_key);

    let captured: Arc<Mutex<Option<String>>> = Arc::new(Mutex::new(None));
    let captured_hook = Arc::clone(&captured);
    let prev_hook = panic::take_hook();
    panic::set_hook(Box::new(move |info| {
        let loc = info
            .location()
            .map(|l| format!("{}:{}:{}", l.file(), l.line(), l.column()))
            .unwrap_or_else(|| "<unknown>".to_string());
        let msg = if let Some(s) = info.payload().downcast_ref::<&str>() {
            (*s).to_string()
        } else if let Some(s) = info.payload().downcast_ref::<String>() {
            s.clone()
        } else {
            "<non-string panic>".to_string()
        };
        *captured_hook.lock().unwrap() = Some(format!("PANIC at {}: {}", loc, msg));
    }));

    let res = panic::catch_unwind(panic::AssertUnwindSafe(|| desc.plan(&assets)));
    panic::set_hook(prev_hook);

    match res {
        Ok(Ok(_plan)) => println!("[{}] => Ok(Plan)", label),
        Ok(Err(e)) => println!("[{}] => Err({:?})", label, e),
        Err(_) => {
            let detail = captured.lock().unwrap().clone().unwrap_or_default();
            println!("[{}] => {}", label, detail);
        }
    }
}

fn main() {
    let profile = if cfg!(debug_assertions) { "debug" } else { "release" };
    println!("=== Profile: {} ===", profile);

    let k = "02c6047f9441ed7d6d3045406e95c07cd85c778e4b8cef3ca7abac09b95c709ee5";
    let k_pk = DescriptorPublicKey::from_str(k).unwrap();
    let fp_k = k_pk.master_fingerprint();
    println!("K = {}, fp(K) = {}", k, fp_k);

    let xpub = "xpub661MyMwAqRbcFtXgS5sYJABqqG9YLmC4Q1Rdap9gSE8NqtwybGhePY2gZ29ESFjqJoCu1Rupje8YtGqsefD265TMg7usUDFdp6W1EGMcet8";
    let xpub_pk = DescriptorPublicKey::from_str(xpub).unwrap();
    let fp_xpub = xpub_pk.master_fingerprint();
    println!("xpub = {}, fp(xpub) = {}", xpub, fp_xpub);

    run_case(
        "Case 1: wpkh(K) vs [fp(K)/0]K",
        &format!("wpkh({})", k),
        &format!("[{}/0]{}", fp_k, k),
    );
    run_case(
        "Case 2: wpkh(xpub) vs [fp(xpub)/0]xpub",
        &format!("wpkh({})", xpub),
        &format!("[{}/0]{}", fp_xpub, xpub),
    );
    run_case("Control 1: wpkh(K) vs K", &format!("wpkh({})", k), k);
    run_case(
        "Control 2: wpkh(K) vs [deadbeef/0]K",
        &format!("wpkh({})", k),
        &format!("[deadbeef/0]{}", k),
    );
}
```

## Observed Output

### Debug Profile (`cargo run`)
```text
=== Profile: debug ===
K = 02c6047f9441ed7d6d3045406e95c07cd85c778e4b8cef3ca7abac09b95c709ee5, fp(K) = 06afd46b
xpub = xpub661MyMwAqRbcFtXgS5sYJABqqG9YLmC4Q1Rdap9gSE8NqtwybGhePY2gZ29ESFjqJoCu1Rupje8YtGqsefD265TMg7usUDFdp6W1EGMcet8, fp(xpub) = 3442193e
[Case 1: wpkh(K) vs [fp(K)/0]K] => PANIC at src/plan.rs:548:62: attempt to subtract with overflow
[Case 2: wpkh(xpub) vs [fp(xpub)/0]xpub] => PANIC at src/plan.rs:548:62: attempt to subtract with overflow
[Control 1: wpkh(K) vs K] => Ok(Plan)
[Control 2: wpkh(K) vs [deadbeef/0]K] => Err(Descriptor)
```

### Release Profile (`cargo run --release`)
```text
=== Profile: release ===
K = 02c6047f9441ed7d6d3045406e95c07cd85c778e4b8cef3ca7abac09b95c709ee5, fp(K) = 06afd46b
xpub = xpub661MyMwAqRbcFtXgS5sYJABqqG9YLmC4Q1Rdap9gSE8NqtwybGhePY2gZ29ESFjqJoCu1Rupje8YtGqsefD265TMg7usUDFdp6W1EGMcet8, fp(xpub) = 3442193e
[Case 1: wpkh(K) vs [fp(K)/0]K] => PANIC at src/plan.rs:548:59: range end index 18446744073709551615 out of range for slice of length 0
[Case 2: wpkh(xpub) vs [fp(xpub)/0]xpub] => PANIC at src/plan.rs:548:59: range end index 18446744073709551615 out of range for slice of length 0
[Control 1: wpkh(K) vs K] => Ok(Plan)
[Control 2: wpkh(K) vs [deadbeef/0]K] => Err(Descriptor)
```
