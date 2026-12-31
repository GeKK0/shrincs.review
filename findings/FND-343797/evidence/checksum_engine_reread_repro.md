# Evidence: `bdk-hashcover` Miniscript `checksum::Engine` Re-Read & Post-Read Input Corruption

## Pinned Target & Verified Git Blob SHAs
- **Repository / Branch / Commit:** `SatoshiPortal/bdk-hashcover`, branch `miniscript`, commit `6db34cb14f8b40e9a9603f52b5036f554a472d39` (`PIN-EXT-ext-bdk-hashcover-miniscript`)
- **Verified git blob SHAs:**
  - `src/descriptor/checksum.rs`: `ec286f7e5553f2db1eea00e955f1d197d8165b19` (`L28-32` `desc_checksum`, `L106-131` `Engine::checksum_chars`/`checksum`, `L152-178` `Formatter`)
  - `src/descriptor/mod.rs`: `c1f344b69d164eaeb1b79b362cd12fe56a352305` (`L49` `pub mod checksum;`)
  - `src/descriptor/mr.rs`: `26423bdf503998c78cc81c722f538729c380d0ab`

## Standalone Rust Reproduction (`src/main.rs`)
Linked directly via `Cargo.toml` dependency `miniscript = { path = "<pinned_checkout>" }`:
```rust
use miniscript::descriptor::checksum::{desc_checksum, Engine};

fn main() {
    let ctrl = "raw(deadbeef)";
    let mut e_ctrl = Engine::new();
    e_ctrl.input(ctrl).unwrap();
    let ctrl_dc = desc_checksum(ctrl).unwrap();
    let ctrl_r1 = e_ctrl.checksum();
    println!(
        "CONTROL: text={:?} len={} mod3={} desc_checksum={} engine_read1={} matches_bip380={}",
        ctrl, ctrl.len(), ctrl.len() % 3, ctrl_dc, ctrl_r1, ctrl_dc == "89f8spxm" && ctrl_r1 == "89f8spxm"
    );

    let key = "0279be667ef9dcbbac55a06295ce870b07029bfcdb2dce28d959f2815b16f81798";
    let base = format!("mr(pk_mr({}))", key);
    let cases = [
        ("base", base.clone()),
        ("base+a", format!("{}a", base)),
        ("base+ab", format!("{}ab", base)),
    ];

    println!("\n--- Double checksum() read on fresh Engine ---");
    for (label, text) in &cases {
        let dc = desc_checksum(text).unwrap();
        let mut eng = Engine::new();
        eng.input(text).unwrap();
        let r1 = eng.checksum();
        let r2 = eng.checksum();
        println!("CASE {:7} len={} mod3={} text={:?}", label, text.len(), text.len() % 3, text);
        println!("  desc_checksum = {}", dc);
        println!("  read1         = {} (eq_desc={})", r1, r1 == dc);
        println!("  read2         = {} (eq_desc={})", r2, r2 == dc);
    }

    println!("\n--- input(\"x\") after first checksum() ---");
    for (label, text) in &cases {
        let ext = format!("{}x", text);
        let dc_base = desc_checksum(text).unwrap();
        let dc_ext = desc_checksum(&ext).unwrap();
        let mut eng = Engine::new();
        eng.input(text).unwrap();
        let r1 = eng.checksum();
        eng.input("x").unwrap();
        let r_ext = eng.checksum();
        println!("CASE {:7} (+x len={} mod3={})", label, ext.len(), ext.len() % 3);
        println!("  read1             = {} (eq_base={})", r1, r1 == dc_base);
        println!("  desc_checksum(+x) = {}", dc_ext);
        println!("  after_input_x     = {} (eq_ext={})", r_ext, r_ext == dc_ext);
    }
}
```

## Verbatim Execution Output (`cargo run --quiet`)
```text
CONTROL: text="raw(deadbeef)" len=13 mod3=1 desc_checksum=89f8spxm engine_read1=89f8spxm matches_bip380=true

--- Double checksum() read on fresh Engine ---
CASE base    len=77 mod3=2 text="mr(pk_mr(0279be667ef9dcbbac55a06295ce870b07029bfcdb2dce28d959f2815b16f81798))"
  desc_checksum = pk7z4mec
  read1         = pk7z4mec (eq_desc=true)
  read2         = dgpqj4yz (eq_desc=false)
CASE base+a  len=78 mod3=0 text="mr(pk_mr(0279be667ef9dcbbac55a06295ce870b07029bfcdb2dce28d959f2815b16f81798))a"
  desc_checksum = 2tdc2ujx
  read1         = 2tdc2ujx (eq_desc=true)
  read2         = g9cryrn4 (eq_desc=false)
CASE base+ab len=79 mod3=1 text="mr(pk_mr(0279be667ef9dcbbac55a06295ce870b07029bfcdb2dce28d959f2815b16f81798))ab"
  desc_checksum = 4pcw0l8s
  read1         = 4pcw0l8s (eq_desc=true)
  read2         = 6ae33rxl (eq_desc=false)

--- input("x") after first checksum() ---
CASE base    (+x len=78 mod3=0)
  read1             = pk7z4mec (eq_base=true)
  desc_checksum(+x) = 0unuegml
  after_input_x     = 538p55rg (eq_ext=false)
CASE base+a  (+x len=79 mod3=1)
  read1             = 2tdc2ujx (eq_base=true)
  desc_checksum(+x) = maxsf3z3
  after_input_x     = g9q5ujqd (eq_ext=false)
CASE base+ab (+x len=80 mod3=2)
  read1             = 4pcw0l8s (eq_base=true)
  desc_checksum(+x) = h9vpc440
  after_input_x     = 9x5helvr (eq_ext=false)
```
