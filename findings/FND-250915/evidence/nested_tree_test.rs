// Add inside `mod tests` of src/descriptor/mr.rs (bdk-hashcover, branch miniscript, 6db34cb1).
// Passes on the unmodified crate; fails for changes M1, M2 and M3 in mutation_results.txt.
    #[test]
    fn control_blocks_of_nested_left_subtrees() {
        // Same leaves, three shapes: left-nested, nested on both sides, uneven on both sides.
        let l = |n: u8| format!("pk_mr(shrincs({}))", shrincs(n));
        let shapes: [(String, &[usize]); 3] = [
            (format!("mr({{{{{},{}}},{}}})", l(1), l(2), l(3)), &[2, 2, 1]),
            (format!("mr({{{{{},{}}},{{{},{}}}}})", l(1), l(2), l(3), l(4)), &[2, 2, 2, 2]),
            (
                format!("mr({{{{{},{{{},{}}}}},{{{{{},{}}},{}}}}})", l(1), l(2), l(3), l(4), l(5), l(6)),
                &[2, 3, 3, 3, 3, 2],
            ),
        ];
        for (s, depths) in &shapes {
            let desc = Descriptor::<DescriptorPublicKey>::from_str(s).unwrap();
            let spk = desc.at_derivation_index(0).unwrap().script_pubkey();
            let mr = match &desc {
                Descriptor::Mr(mr) => mr,
                _ => unreachable!(),
            };
            let leaves = mr.leaves();
            assert_eq!(leaves.iter().map(|x| x.depth).collect::<Vec<_>>(), *depths);
            for info in &leaves {
                assert_eq!(
                    verify_p2mr_commitment(&spk, &info.script, &info.control_block),
                    Some(info.leaf_hash)
                );
            }
        }
    }
