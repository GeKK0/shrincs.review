// The selection and emission logic of MrLeaf::satisfy, src/descriptor/mr.rs L629-656 of
// PIN-R4-net-miniscript (blob 0c4f5d64), transcribed with the surrounding types stubbed out, so the
// question "does Some(Vec::new()) count toward k and reach the witness?" is answered by running it.
//
// The transcribed body is the pinned one line for line; only `self.keys`, `self.leaf_hash()` and
// `MrLeaf::k(self)` are replaced by the inputs of the test.

fn satisfy(sig_lookup: &[Option<Vec<u8>>], k: usize) -> Option<Vec<Vec<u8>>> {
    let mut sigs: Vec<Option<Vec<u8>>> = sig_lookup.to_vec();

    // Keep the `k` smallest signatures; an empty item means "this key does not sign".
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
    // The signature for the first key is consumed first, so it is the top of the stack.
    Some(sigs.into_iter().rev().map(Option::unwrap_or_default).collect())
}

fn show(w: &Option<Vec<Vec<u8>>>) -> String {
    match w {
        None => "None".to_string(),
        Some(items) => format!(
            "[{}]",
            items
                .iter()
                .map(|i| if i.is_empty() { "<empty>".to_string() } else { format!("{}B", i.len()) })
                .collect::<Vec<_>>()
                .join(", ")
        ),
    }
}

fn main() {
    let real = |n: u8| Some(vec![n; 64]);          // a 64-byte signature
    let empty = || Some(Vec::<u8>::new());          // Some(vec![]) from lookup_mr_sig
    let none = || None;

    println!("the pinned selection logic of MrLeaf::satisfy, run on crafted lookups\n");

    struct Case(&'static str, Vec<Option<Vec<u8>>>, usize);
    let cases = vec![
        Case("2 of 3, two real signatures", vec![real(1), real(2), none()], 2),
        Case("2 of 3, one real and one Some(vec![])", vec![real(1), empty(), none()], 2),
        Case("2 of 3, two Some(vec![])", vec![empty(), empty(), none()], 2),
        Case("3 of 3, real, real, Some(vec![])", vec![real(1), real(2), empty()], 3),
        Case("1 of 3, Some(vec![]) alongside a real one", vec![real(1), empty(), none()], 1),
        Case("2 of 2, both real (the control)", vec![real(1), real(2)], 2),
        Case("2 of 3, only one real signature", vec![real(1), none(), none()], 2),
    ];

    let mut counted = 0;
    let mut emitted = 0;
    for Case(name, lookup, k) in cases {
        let got = satisfy(&lookup, k);
        let has_empty_item = matches!(&got, Some(items) if items.iter().any(|i| i.is_empty()));
        let had_empty_lookup = lookup.iter().any(|s| matches!(s, Some(v) if v.is_empty()));
        if had_empty_lookup && got.is_some() {
            counted += 1;
        }
        if has_empty_item {
            emitted += 1;
        }
        println!(
            "  k = {k}, lookups {:?} -> {}{}",
            lookup
                .iter()
                .map(|s| match s {
                    None => "None".to_string(),
                    Some(v) if v.is_empty() => "Some(vec![])".to_string(),
                    Some(v) => format!("Some({}B)", v.len()),
                })
                .collect::<Vec<_>>(),
            show(&got),
            if has_empty_item { "   <-- an empty witness item for a signing key" } else { "" }
        );
    }
    println!("\ncases where a Some(vec![]) lookup still produced a witness: {counted}");
    println!("cases whose witness contains an empty item: {emitted}");

    // The decisive pair: with k = 1 and one real signature plus one Some(vec![]), which is kept?
    let w = satisfy(&[real(1), empty(), none()], 1).unwrap();
    println!(
        "\nwith k = 1, a 64-byte signature and a Some(vec![]): the witness is {}",
        show(&Some(w.clone()))
    );
    println!(
        "  the empty item is kept over the real signature: {}",
        w.iter().all(|i| i.is_empty())
    );
    println!("  because the selection keeps the k smallest by length and 0 sorts first.");
}
