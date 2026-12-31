// Assertions over the transcribed selection logic of MrLeaf::satisfy (mr.rs L629-656, blob
// 0c4f5d64). These are my own tests of the transcription: the pinned crate itself cannot be built
// in this container, which has no network and an empty cargo registry.
fn satisfy(sig_lookup: &[Option<Vec<u8>>], k: usize) -> Option<Vec<Vec<u8>>> {
    let mut sigs: Vec<Option<Vec<u8>>> = sig_lookup.to_vec();
    let mut available: Vec<(usize, usize)> = sigs
        .iter()
        .enumerate()
        .filter_map(|(i, sig)| sig.as_ref().map(|sig| (sig.len(), i)))
        .collect();
    if available.len() < k {
        return None;
    }
    available.sort_unstable();
    for (_, i) in available.drain(k..) {
        sigs[i] = None;
    }
    Some(sigs.into_iter().rev().map(Option::unwrap_or_default).collect())
}

fn real(n: u8) -> Option<Vec<u8>> { Some(vec![n; 64]) }
fn empty() -> Option<Vec<u8>> { Some(Vec::new()) }
fn nonsig() -> Option<Vec<u8>> { None }
fn nonempty(w: &[Vec<u8>]) -> usize { w.iter().filter(|i| !i.is_empty()).count() }

fn main() {
    let mut run = 0;
    let mut pass = 0;
    let mut check = |name: &str, cond: bool| {
        run += 1;
        if cond { pass += 1; }
        println!("  {} {}", if cond { "ok  " } else { "FAIL" }, name);
    };

    // 1. the control: two real signatures for k = 2 give two real witness items
    let w = satisfy(&[real(1), real(2), nonsig()], 2).unwrap();
    check("k=2 with two real signatures yields two non-empty items", nonempty(&w) == 2);

    // 2. a Some(vec![]) is counted toward k
    check("k=2 with one real signature and one Some(vec![]) returns Some, not None",
          satisfy(&[real(1), empty(), nonsig()], 2).is_some());

    // 3. and the witness then carries fewer than k real signatures
    let w = satisfy(&[real(1), empty(), nonsig()], 2).unwrap();
    check("that witness carries only one non-empty item for k=2", nonempty(&w) == 1);

    // 4. two empty lookups satisfy k=2 with no signature at all
    let w = satisfy(&[empty(), empty(), nonsig()], 2).unwrap();
    check("k=2 with two Some(vec![]) yields a witness of only empty items", nonempty(&w) == 0);

    // 5. the empty one is preferred over a real signature, since selection keeps the smallest
    let w = satisfy(&[real(1), empty(), nonsig()], 1).unwrap();
    check("k=1 keeps the Some(vec![]) and drops the 64-byte signature", nonempty(&w) == 0);

    // 6. a None lookup is handled correctly: it is not counted
    check("k=2 with one real signature and two None returns None",
          satisfy(&[real(1), nonsig(), nonsig()], 2).is_none());

    // 7. with k equal to the key count an empty lookup still passes
    let w = satisfy(&[real(1), real(2), empty()], 3).unwrap();
    check("k=3 over real, real, Some(vec![]) yields only two non-empty items", nonempty(&w) == 2);

    println!("\n{}/{} checks pass", pass, run);
    std::process::exit(if pass == run { 0 } else { 1 });
}
