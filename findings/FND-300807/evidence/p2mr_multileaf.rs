//! Additional executed checks for ASK-031199: sign_pqc on a P2MR input whose tree has two
//! distinct PQC leaves sharing one SHRINCS key.

use bdk_wallet::bitcoin::psbt::raw::ProprietaryKey;
use bdk_wallet::bitcoin::{Amount, FeeRate, Psbt, ScriptBuf, TapSighashType, Witness};
use bdk_wallet::p2mr::{self, MrKey, MrLeafVersion, p521};
use bdk_wallet::shrincs::{
    self, KeyState, MemoryStateStore, ShrincsSigner, SignatureKind, SignError, StateStore,
    Structure,
};
use bdk_wallet::test_utils::*;
use bdk_wallet::Wallet;
use rand::rngs::StdRng;
use rand::{Rng, SeedableRng};

type TxBuilder<'a> =
    bdk_wallet::TxBuilder<'a, bdk_wallet::coin_selection::DefaultCoinSelectionAlgorithm>;

fn seed(tag: u8) -> [u8; 48] {
    core::array::from_fn(|i| (i as u8).wrapping_mul(17) ^ tag)
}

fn recipient() -> ScriptBuf {
    ScriptBuf::from_hex("0014c692ecf13534982a9a2834565cbd37add8027140").unwrap()
}

fn shrincs_signer_with(tag: u8, structure: Structure) -> ShrincsSigner {
    ShrincsSigner::generate(&seed(tag), structure, MemoryStateStore::new()).unwrap()
}

fn shrincs_signer(tag: u8) -> ShrincsSigner {
    shrincs_signer_with(tag, Structure::unbalanced(8))
}

fn build(wallet: &mut Wallet, fee_rate: FeeRate, configure: impl FnOnce(&mut TxBuilder)) -> Psbt {
    let mut builder = wallet.build_tx();
    builder
        .add_recipient(recipient(), Amount::from_sat(20_000))
        .fee_rate(fee_rate);
    configure(&mut builder);
    builder.finish().unwrap()
}

fn two_leaf_descriptor(pk: &str, pk2: &str) -> String {
    format!("mr({{pk_mr(shrincs({pk})),multi_mr(2,shrincs({pk}),shrincs({pk2}))}})")
}

fn leaf_entries(psbt: &Psbt) -> usize {
    psbt.inputs[0]
        .proprietary
        .keys()
        .filter(|key| key.subtype == p2mr::PSBT_P2MR_LEAF_SCRIPT_SUBTYPE)
        .count()
}

fn sig_entries(psbt: &Psbt) -> usize {
    psbt.inputs[0]
        .proprietary
        .keys()
        .filter(|key| key.subtype == p2mr::PSBT_P2MR_SIG_SUBTYPE)
        .count()
}

#[test]
fn repro_two_leaves_share_key_burn_two_counters() {
    let fee_rate = FeeRate::from_sat_per_vb(5).unwrap();
    let mut signer = shrincs_signer(5);
    let pk = signer.public_key();
    let pk2 = shrincs::scheme::keygen(&seed(6), Structure::unbalanced(8))
        .unwrap()
        .1;
    let descriptor = two_leaf_descriptor(&pk.to_string(), &pk2.to_string());
    let (mut wallet, _) = get_funded_wallet_single(&descriptor);
    let size = signer.max_next_signature_size(2).unwrap();
    let mut psbt = build(&mut wallet, fee_rate, |builder| {
        builder.shrincs_signature_size(size);
    });
    assert_eq!(leaf_entries(&psbt), 2, "wallet PSBT lists both committed leaves");
    assert_eq!(
        signer.store().unwrap().state(&pk).unwrap(),
        Some(KeyState::Next(0))
    );

    let signed = p2mr::sign_pqc(&mut psbt, &mut signer, None, None).unwrap();
    let state_after = signer.store().unwrap().state(&pk).unwrap();
    println!(
        "repro: one sign_pqc call on one input with 2 distinct PQC leaves sharing the key: signed {} signatures, state {:?}, signature entries {}",
        signed.len(),
        state_after,
        sig_entries(&psbt)
    );
    for s in &signed {
        println!(
            "  signed leaf_hash={} key={:?} shrincs={:?} size={}",
            s.leaf_hash, s.key, s.shrincs, s.size
        );
    }
    assert_eq!(signed.len(), 2);
    assert_ne!(signed[0].leaf_hash, signed[1].leaf_hash);
    assert!(signed.iter().all(|s| matches!(s.key, MrKey::Shrincs(_))));
    assert!(signed
        .iter()
        .all(|s| matches!(s.shrincs, Some(SignatureKind::Stateful { .. }))));
    assert_eq!(state_after, Some(KeyState::Next(2)));
    assert_eq!(sig_entries(&psbt), 2);

    let again = p2mr::sign_pqc(&mut psbt, &mut signer, None, None).unwrap();
    assert!(again.is_empty());
    assert_eq!(
        signer.store().unwrap().state(&pk).unwrap(),
        Some(KeyState::Next(2))
    );

    assert!(wallet.finalize_psbt(&mut psbt).unwrap());
    let spend = p2mr::verify_finalized_psbt_input(&psbt, 0).unwrap();
    println!(
        "repro: after finalize, witness leaf={:?}, shrincs signatures kept={}, state {:?}",
        spend.leaf.leaf_version(),
        spend.shrincs_signatures.len(),
        signer.store().unwrap().state(&pk).unwrap()
    );
    assert_eq!(spend.leaf.leaf_version(), MrLeafVersion::Pqc);
    assert_eq!(spend.shrincs_signatures.len(), 1);
    assert_eq!(
        signer.store().unwrap().state(&pk).unwrap(),
        Some(KeyState::Next(2))
    );

    // Control: two identical leaf scripts collapse to one leaf hash and one signature/counter.
    let mut signer3 = shrincs_signer(7);
    let pk3 = signer3.public_key();
    let identical = p2mr::shrincs_descriptor(&pk3);
    let (mut wallet3, _) = get_funded_wallet_single(&identical);
    let size3 = signer3.max_next_signature_size(2).unwrap();
    let mut psbt3 = build(&mut wallet3, fee_rate, |builder| {
        builder.shrincs_signature_size(size3);
    });
    let entries3 = leaf_entries(&psbt3);
    let signed3 = p2mr::sign_pqc(&mut psbt3, &mut signer3, None, None).unwrap();
    println!(
        "control identical leaves: {} leaf entries in PSBT, signed {} signatures, state {:?}",
        entries3,
        signed3.len(),
        signer3.store().unwrap().state(&pk3).unwrap()
    );
    assert!(entries3 >= 1);
    assert_eq!(signed3.len(), 1);
    assert_eq!(
        signer3.store().unwrap().state(&pk3).unwrap(),
        Some(KeyState::Next(1))
    );
}

#[test]
fn limit_counter_capacity_and_max_leaves() {
    let fee_rate = FeeRate::from_sat_per_vb(5).unwrap();

    // Depth 1 unbalanced: capacity 2 counters; both leaves take them.
    let mut signer = shrincs_signer_with(10, Structure::unbalanced(1));
    let pk = signer.public_key();
    let pk2 = shrincs::scheme::keygen(&seed(11), Structure::unbalanced(1))
        .unwrap()
        .1;
    let descriptor = two_leaf_descriptor(&pk.to_string(), &pk2.to_string());
    let (mut wallet, _) = get_funded_wallet_single(&descriptor);
    let size = signer.max_next_signature_size(2).unwrap();
    let mut psbt = build(&mut wallet, fee_rate, |builder| {
        builder.shrincs_signature_size(size);
    });
    let signed = p2mr::sign_pqc(&mut psbt, &mut signer, None, None).unwrap();
    let state = signer.store().unwrap().state(&pk).unwrap();
    println!(
        "limit depth 1 (capacity 2): signed {} signatures, state {:?}, kinds {:?}",
        signed.len(),
        state,
        signed.iter().map(|s| s.shrincs).collect::<Vec<_>>()
    );
    assert_eq!(signed.len(), 2);
    assert!(signed
        .iter()
        .all(|s| matches!(s.shrincs, Some(SignatureKind::Stateful { .. }))));
    assert_eq!(state, Some(KeyState::Exhausted));

    // Depth 0: no usable stateful counter; both leaves sign statelessly, no counter exists.
    let mut signer0 = shrincs_signer_with(12, Structure::unbalanced(0));
    let pk0 = signer0.public_key();
    let pk02 = shrincs::scheme::keygen(&seed(13), Structure::unbalanced(0))
        .unwrap()
        .1;
    let descriptor0 = two_leaf_descriptor(&pk0.to_string(), &pk02.to_string());
    let (mut wallet0, _) = get_funded_wallet_single(&descriptor0);
    let mut psbt0 = build(&mut wallet0, fee_rate, |_| {});
    let signed0 = p2mr::sign_pqc(&mut psbt0, &mut signer0, None, None).unwrap();
    let state0 = signer0.store().unwrap().state(&pk0).unwrap();
    println!(
        "limit depth 0 (capacity 0): signed {} signatures, state {:?}, kinds {:?}",
        signed0.len(),
        state0,
        signed0.iter().map(|s| s.shrincs).collect::<Vec<_>>()
    );
    assert_eq!(signed0.len(), 2);
    assert!(signed0
        .iter()
        .all(|s| matches!(s.shrincs, Some(SignatureKind::Stateless))));
    assert_eq!(state0, Some(KeyState::Exhausted));

    // max_leaves below the tree's leaf_count (9 for unbalanced(8)): refused before any counter.
    let mut limited = shrincs_signer(14).with_max_leaves(1);
    let pkl = limited.public_key();
    let pkl2 = shrincs::scheme::keygen(&seed(15), Structure::unbalanced(8))
        .unwrap()
        .1;
    let descriptor_l = two_leaf_descriptor(&pkl.to_string(), &pkl2.to_string());
    let (mut wallet_l, _) = get_funded_wallet_single(&descriptor_l);
    let mut psbt_l = build(&mut wallet_l, fee_rate, |_| {});
    let err = p2mr::sign_pqc(&mut psbt_l, &mut limited, None, None).unwrap_err();
    println!(
        "limit max_leaves=1 on 9-leaf tree: error {:?}, state {:?}, signatures {}",
        err,
        limited.store().unwrap().state(&pkl).unwrap(),
        sig_entries(&psbt_l)
    );
    assert!(matches!(
        err,
        SignError::Shrincs(shrincs::scheme::Error::TreeTooLarge)
    ));
    assert_eq!(sig_entries(&psbt_l), 0);
    assert_eq!(
        limited.store().unwrap().state(&pkl).unwrap(),
        Some(KeyState::Next(0))
    );

    // max_leaves at the tree's own leaf_count (9): signing proceeds and burns two counters.
    let mut allowed = shrincs_signer(16).with_max_leaves(9);
    let pka = allowed.public_key();
    let pka2 = shrincs::scheme::keygen(&seed(17), Structure::unbalanced(8))
        .unwrap()
        .1;
    let descriptor_a = two_leaf_descriptor(&pka.to_string(), &pka2.to_string());
    let (mut wallet_a, _) = get_funded_wallet_single(&descriptor_a);
    let size_a = allowed.max_next_signature_size(2).unwrap();
    let mut psbt_a = build(&mut wallet_a, fee_rate, |builder| {
        builder.shrincs_signature_size(size_a);
    });
    let signed_a = p2mr::sign_pqc(&mut psbt_a, &mut allowed, None, None).unwrap();
    println!(
        "limit max_leaves=9 on 9-leaf tree: signed {} signatures, state {:?}",
        signed_a.len(),
        allowed.store().unwrap().state(&pka).unwrap()
    );
    assert_eq!(signed_a.len(), 2);
    assert_eq!(
        allowed.store().unwrap().state(&pka).unwrap(),
        Some(KeyState::Next(2))
    );
}

#[test]
fn documented_claim_matches_behaviour() {
    let fee_rate = FeeRate::from_sat_per_vb(5).unwrap();
    let mut signer = shrincs_signer(20);
    let pk = signer.public_key();
    let pk2 = shrincs::scheme::keygen(&seed(21), Structure::unbalanced(8))
        .unwrap()
        .1;
    let descriptor = two_leaf_descriptor(&pk.to_string(), &pk2.to_string());
    let (mut wallet, _) = get_funded_wallet_single(&descriptor);
    let size = signer.max_next_signature_size(2).unwrap();
    let mut psbt = build(&mut wallet, fee_rate, |builder| {
        builder.shrincs_signature_size(size);
    });
    let signed = p2mr::sign_pqc(&mut psbt, &mut signer, None, None).unwrap();
    let state1 = signer.store().unwrap().state(&pk).unwrap();
    let again = p2mr::sign_pqc(&mut psbt, &mut signer, None, None).unwrap();
    let state2 = signer.store().unwrap().state(&pk).unwrap();
    println!(
        "doc claim 'consumes one unit of state per signature, skips a key which already has a valid signature': signatures {} -> state {:?}; re-call {} -> state {:?}",
        signed.len(),
        state1,
        again.len(),
        state2
    );
    assert_eq!(signed.len(), 2);
    assert_eq!(state1, Some(KeyState::Next(2)));
    assert_eq!((again.len(), state2), (0, Some(KeyState::Next(2))));

    // Module doc: a hybrid key is only signed for when all of its secret keys are given.
    let mut hybrid_signer = shrincs_signer(22);
    let hp = hybrid_signer.public_key();
    let p521_key = p521::SecretKey::from_seed(b"doc hybrid");
    let descriptor_h = p2mr::hybrid_and_ecc_descriptor(&hp, &p521_key.public_key());
    let (mut wallet_h, _) = get_funded_wallet_single(&descriptor_h);
    let size_h = hybrid_signer.max_next_signature_size(2).unwrap();
    let mut psbt_h = build(&mut wallet_h, fee_rate, |builder| {
        builder.shrincs_signature_size(size_h);
    });
    let no_p521 = p2mr::sign_pqc(&mut psbt_h, &mut hybrid_signer, None, None).unwrap();
    let state_no = hybrid_signer.store().unwrap().state(&hp).unwrap();
    println!(
        "doc claim 'hybrid key only signed when all its secret keys are given': without p521 secret signed {} signatures, state {:?}",
        no_p521.len(),
        state_no
    );
    assert_eq!(no_p521.len(), 0);
    assert_eq!(state_no, Some(KeyState::Next(0)));
    let with_p521 = p2mr::sign_pqc(&mut psbt_h, &mut hybrid_signer, Some(&p521_key), None).unwrap();
    let state_yes = hybrid_signer.store().unwrap().state(&hp).unwrap();
    println!(
        "with p521 secret signed {} signatures, state {:?}",
        with_p521.len(),
        state_yes
    );
    assert_eq!(with_p521.len(), 1);
    assert_eq!(state_yes, Some(KeyState::Next(1)));
}

#[test]
fn property_sign_pqc_counter_accounting() {
    let fee_rate = FeeRate::from_sat_per_vb(5).unwrap();
    let structure = Structure::unbalanced(4);
    let (secret_key, public_key) = shrincs::scheme::keygen(&seed(30), structure).unwrap();
    let pk2 = shrincs::scheme::keygen(&seed(31), structure).unwrap().1;
    let descriptor = two_leaf_descriptor(&public_key.to_string(), &pk2.to_string());
    let (mut wallet, _) = get_funded_wallet_single(&descriptor);
    let size = {
        let mut store = MemoryStateStore::new();
        store.register(&public_key).unwrap();
        let template = ShrincsSigner::new(secret_key.clone(), store);
        template.max_next_signature_size(2).unwrap()
    };
    let base_psbt = build(&mut wallet, fee_rate, |builder| {
        builder.shrincs_signature_size(size);
    });
    let leaf_keys: Vec<_> = base_psbt.inputs[0]
        .proprietary
        .keys()
        .filter(|key| key.subtype == p2mr::PSBT_P2MR_LEAF_SCRIPT_SUBTYPE)
        .cloned()
        .collect();
    assert_eq!(leaf_keys.len(), 2);

    let sighash_types = [
        TapSighashType::All,
        TapSighashType::SinglePlusAnyoneCanPay,
        TapSighashType::AllPlusAnyoneCanPay,
        TapSighashType::NonePlusAnyoneCanPay,
        TapSighashType::Single,
    ];
    let mut rng = StdRng::seed_from_u64(0x5123_1199);
    let cases = 1200usize;
    let mut stateful_sigs = 0usize;
    for case in 0..cases {
        let mut psbt = base_psbt.clone();
        let mask = rng.gen_range(0u8..4);
        for (i, key) in leaf_keys.iter().enumerate() {
            if mask & (1 << i) == 0 {
                psbt.inputs[0].proprietary.remove(key);
            }
        }
        if rng.gen_bool(0.5) {
            let ty = sighash_types[rng.gen_range(0..sighash_types.len())];
            psbt.inputs[0].sighash_type = Some(ty.into());
        }
        let finalized = rng.gen_bool(0.12);
        if finalized {
            psbt.inputs[0].final_script_witness = Some(Witness::from_slice(&[vec![1u8]]));
        }
        let missing_prevout = !finalized && rng.gen_bool(0.10);
        if missing_prevout {
            psbt.inputs[0].witness_utxo = None;
            psbt.inputs[0].non_witness_utxo = None;
        }
        let mut store = MemoryStateStore::new();
        store.register(&public_key).unwrap();
        let mut signer = ShrincsSigner::new(secret_key.clone(), store);
        let expected = mask.count_ones() as usize;
        let result = p2mr::sign_pqc(&mut psbt, &mut signer, None, None);
        if finalized {
            let signed = result.unwrap();
            assert_eq!(signed.len(), 0, "case {case}: finalized input skipped");
            assert_eq!(
                signer.store().unwrap().state(&public_key).unwrap(),
                Some(KeyState::Next(0)),
                "case {case}"
            );
        } else if missing_prevout && expected > 0 {
            assert!(
                matches!(result, Err(SignError::Sighash(_))),
                "case {case}: expected sighash error, got {:?}",
                result.map(|v| v.len())
            );
            assert_eq!(
                signer.store().unwrap().state(&public_key).unwrap(),
                Some(KeyState::Next(0)),
                "case {case}"
            );
            assert_eq!(sig_entries(&psbt), 0, "case {case}");
        } else {
            let signed = result.unwrap();
            assert_eq!(signed.len(), expected, "case {case}: mask {mask}");
            assert_eq!(
                signer.store().unwrap().state(&public_key).unwrap(),
                Some(KeyState::Next(expected as u64)),
                "case {case}: mask {mask}"
            );
            assert_eq!(sig_entries(&psbt), expected, "case {case}: mask {mask}");
            assert!(signed
                .iter()
                .all(|s| matches!(s.key, MrKey::Shrincs(_)) && s.input_index == 0));
            assert!(signed
                .iter()
                .all(|s| matches!(s.shrincs, Some(SignatureKind::Stateful { .. }))));
            stateful_sigs += signed.len();

            let again = p2mr::sign_pqc(&mut psbt, &mut signer, None, None).unwrap();
            assert!(again.is_empty(), "case {case}: re-call must add nothing");
            assert_eq!(
                signer.store().unwrap().state(&public_key).unwrap(),
                Some(KeyState::Next(expected as u64)),
                "case {case}: re-call must not consume state"
            );
        }
    }
    println!(
        "{cases} cases, deterministic property test driving sign_pqc over 2 committed PQC leaves sharing one SHRINCS key, random leaf subsets, sighash types, finalized inputs and missing prevouts: every case matched its expected signature count and counter state, {stateful_sigs} stateful signatures verified"
    );
}

#[test]
fn test_gap_two_pqc_leaves_different_keys() {
    let fee_rate = FeeRate::from_sat_per_vb(5).unwrap();
    let mut signer_a = shrincs_signer(50);
    let mut signer_b = shrincs_signer(51);
    let pk_a = signer_a.public_key();
    let pk_b = signer_b.public_key();
    let descriptor = format!(
        "mr({{pk_mr(shrincs({pk_a})),pk_mr(shrincs({pk_b}))}})"
    );
    let (mut wallet, _) = get_funded_wallet_single(&descriptor);
    let size = signer_a.max_next_signature_size(1).unwrap();
    let mut psbt = build(&mut wallet, fee_rate, |builder| {
        builder.shrincs_signature_size(size);
    });
    assert_eq!(leaf_entries(&psbt), 2, "two committed PQC leaf entries");
    let signed_a = p2mr::sign_pqc(&mut psbt, &mut signer_a, None, None).unwrap();
    let state_a = signer_a.store().unwrap().state(&pk_a).unwrap();
    let signed_b = p2mr::sign_pqc(&mut psbt, &mut signer_b, None, None).unwrap();
    let state_b = signer_b.store().unwrap().state(&pk_b).unwrap();
    println!(
        "two PQC leaves with different keys: signer A signed {} state {:?}; signer B signed {} state {:?}; signature entries {}",
        signed_a.len(),
        state_a,
        signed_b.len(),
        state_b,
        sig_entries(&psbt)
    );
    assert_eq!(signed_a.len(), 1);
    assert_eq!(signed_b.len(), 1);
    assert_eq!(state_a, Some(KeyState::Next(1)));
    assert_eq!(state_b, Some(KeyState::Next(1)));
    assert_eq!(sig_entries(&psbt), 2);
    assert!(wallet.finalize_psbt(&mut psbt).unwrap());
    let spend = p2mr::verify_finalized_psbt_input(&psbt, 0).unwrap();
    assert_eq!(spend.shrincs_signatures.len(), 1);
}

#[test]
fn beyond_malformed_leaf_records_no_panic_no_state() {
    let fee_rate = FeeRate::from_sat_per_vb(5).unwrap();
    let structure = Structure::unbalanced(4);
    let (secret_key, public_key) = shrincs::scheme::keygen(&seed(40), structure).unwrap();
    let pk2 = shrincs::scheme::keygen(&seed(41), structure).unwrap().1;
    let descriptor = two_leaf_descriptor(&public_key.to_string(), &pk2.to_string());
    let (mut wallet, _) = get_funded_wallet_single(&descriptor);
    let size = {
        let mut store = MemoryStateStore::new();
        store.register(&public_key).unwrap();
        let template = ShrincsSigner::new(secret_key.clone(), store);
        template.max_next_signature_size(2).unwrap()
    };
    let base_psbt = build(&mut wallet, fee_rate, |builder| {
        builder.shrincs_signature_size(size);
    });
    let leaf_items: Vec<(ProprietaryKey, Vec<u8>)> = base_psbt.inputs[0]
        .proprietary
        .iter()
        .filter(|(key, _)| key.subtype == p2mr::PSBT_P2MR_LEAF_SCRIPT_SUBTYPE)
        .map(|(key, value)| (key.clone(), value.clone()))
        .collect();
    assert_eq!(leaf_items.len(), 2);
    let valid_script = leaf_items[0].1.clone();
    let valid_control = leaf_items[0].0.key.clone();

    let mut rng = StdRng::seed_from_u64(0xb3_000d);
    let cases = 1000usize;
    let mut accepted_valid = 0usize;
    for case in 0..cases {
        let mut psbt = base_psbt.clone();
        psbt.inputs[0].proprietary.clear();
        let entries = rng.gen_range(1usize..4);
        for _ in 0..entries {
            let key_len = rng.gen_range(0usize..48);
            let key: Vec<u8> = (0..key_len).map(|_| rng.r#gen()).collect();
            let mut script = if rng.gen_bool(0.7) {
                let mut s = valid_script.clone();
                let edits = rng.gen_range(1usize..4);
                for _ in 0..edits {
                    let idx = rng.gen_range(0..s.len());
                    s[idx] ^= 1 << rng.gen_range(0..8);
                }
                s
            } else {
                let len = rng.gen_range(0usize..120);
                (0..len).map(|_| rng.r#gen()).collect()
            };
            if rng.gen_bool(0.2) {
                script = valid_script.clone();
            }
            let mut pkey = ProprietaryKey {
                prefix: p2mr::PSBT_P2MR_PREFIX.to_vec(),
                subtype: p2mr::PSBT_P2MR_LEAF_SCRIPT_SUBTYPE,
                key,
            };
            if rng.gen_bool(0.15) {
                pkey.key = valid_control.clone();
                if script.is_empty() {
                    script.push(rng.r#gen::<u8>() | 1);
                } else {
                    script[0] ^= rng.r#gen::<u8>() | 1;
                }
            }
            psbt.inputs[0].proprietary.insert(pkey, script);
        }
        let include_valid = rng.gen_bool(0.5);
        if include_valid {
            psbt.inputs[0]
                .proprietary
                .insert(leaf_items[0].0.clone(), leaf_items[0].1.clone());
        }
        let mut store = MemoryStateStore::new();
        store.register(&public_key).unwrap();
        let mut signer = ShrincsSigner::new(secret_key.clone(), store);
        let signed = p2mr::sign_pqc(&mut psbt, &mut signer, None, None)
            .unwrap_or_else(|e| panic!("case {case}: malformed leaf gave error {e:?}"));
        let expected = include_valid as usize;
        assert_eq!(signed.len(), expected, "case {case}");
        assert_eq!(
            signer.store().unwrap().state(&public_key).unwrap(),
            Some(KeyState::Next(expected as u64)),
            "case {case}"
        );
        assert_eq!(sig_entries(&psbt), expected, "case {case}");
        accepted_valid += expected;
    }
    println!(
        "{cases} cases, malformed and mutated P2MR proprietary leaf records (random control blocks, truncated or bit-flipped scripts, and a valid leaf mixed in) driven through sign_pqc: no panic, every malformed leaf ignored, state and signature count matched the valid leaf in {accepted_valid} cases with a valid leaf"
    );
}
