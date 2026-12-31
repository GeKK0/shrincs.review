#[cfg(test)]
mod tests {
    use std::collections::BTreeMap;
    use std::str::FromStr;
    use std::sync::Arc;

    use miniscript::bitcoin::{
        self, absolute, key::UntweakedKeypair, opcodes::all as op, psbt::Psbt, secp256k1,
        sighash::{Prevouts, SighashCache, TapSighashType}, taproot, transaction, Amount, OutPoint,
        PublicKey, Transaction, TxIn, TxOut, Witness, XOnlyPublicKey,
    };
    use miniscript::descriptor::{Descriptor, DescriptorPublicKey, TapTree, Tr};
    use miniscript::miniscript::decode::Terminal;
    use miniscript::miniscript::types::Base;
    use miniscript::plan::Assets;
    use miniscript::policy::Liftable;
    use miniscript::psbt::{Error as PsbtError, InputError, PsbtExt};
    use miniscript::{BareCtx, DefiniteDescriptorKey, Error, Legacy, Miniscript, Segwitv0, Tap};

    fn make_keypair(seed: u8) -> (secp256k1::SecretKey, PublicKey, XOnlyPublicKey) {
        let secp = secp256k1::Secp256k1::new();
        let sk = secp256k1::SecretKey::from_slice(&[seed; 32]).unwrap();
        let pk = PublicKey::new(secp256k1::PublicKey::from_secret_key(&secp, &sk));
        let xonly = pk.inner.x_only_public_key().0;
        (sk, pk, xonly)
    }

    #[test]
    fn tr_new_and_sanity_check_accept_non_top_level_leaves() {
        let secp = secp256k1::Secp256k1::new();
        let (_sk1, pk1, _x1) = make_keypair(1);
        let (sk2, pk2, x2) = make_keypair(2);

        // 1. Control: Bare, Sh, Wsh, ShWsh constructors ALL reject non-Base::B Miniscript with NonTopLevel.
        let ms_k_segwit: Miniscript<PublicKey, Segwitv0> =
            Miniscript::from_ast(Terminal::PkK(pk2)).unwrap();
        let ms_k_legacy: Miniscript<PublicKey, Legacy> =
            Miniscript::from_ast(Terminal::PkK(pk2)).unwrap();
        let ms_k_bare: Miniscript<PublicKey, BareCtx> =
            Miniscript::from_ast(Terminal::PkK(pk2)).unwrap();

        assert!(matches!(Descriptor::new_wsh(ms_k_segwit.clone()), Err(Error::NonTopLevel(_))));
        assert!(matches!(Descriptor::new_sh_wsh(ms_k_segwit), Err(Error::NonTopLevel(_))));
        assert!(matches!(Descriptor::new_sh(ms_k_legacy), Err(Error::NonTopLevel(_))));
        assert!(matches!(Descriptor::new_bare(ms_k_bare), Err(Error::NonTopLevel(_))));
        println!("CONTROL OK: new_bare, new_sh, new_wsh, new_sh_wsh all reject Base::K with Error::NonTopLevel");

        // 2. Construct valid non-Base::B Tapscript ASTs via public Miniscript::from_ast:
        //    - Base::K: pk_k(pk2)  -> encodes `OP_PUSHBYTES_32 <x2>` (NO OP_CHECKSIG -> anyone-can-spend!)
        //    - Base::V: v:pk(pk2)  -> encodes `OP_PUSHBYTES_32 <x2> OP_CHECKSIGVERIFY` (empty stack -> unspendable!)
        //    - Base::W: s:pk(pk2)  -> encodes `OP_SWAP OP_PUSHBYTES_32 <x2> OP_CHECKSIG` (stack underflow!)
        let ms_k: Miniscript<PublicKey, Tap> =
            Miniscript::from_ast(Terminal::PkK(pk2)).unwrap();
        let ms_b: Miniscript<PublicKey, Tap> =
            Miniscript::from_ast(Terminal::Check(Arc::new(ms_k.clone()))).unwrap();
        let ms_v: Miniscript<PublicKey, Tap> =
            Miniscript::from_ast(Terminal::Verify(Arc::new(ms_b.clone()))).unwrap();
        let ms_w: Miniscript<PublicKey, Tap> =
            Miniscript::from_ast(Terminal::Swap(Arc::new(ms_b))).unwrap();

        assert_eq!(ms_k.ty.corr.base, Base::K);
        assert_eq!(ms_v.ty.corr.base, Base::V);
        assert_eq!(ms_w.ty.corr.base, Base::W);

        // Verify exact encoded Tapscript bytes for Base::K: literally just 0x20 || x2 (no OP_CHECKSIG!).
        let k_script = ms_k.encode();
        assert_eq!(k_script.len(), 33);
        assert_eq!(k_script.as_bytes()[0], 0x20);
        assert_eq!(&k_script.as_bytes()[1..], &x2.serialize());
        assert!(!k_script.as_bytes().contains(&op::OP_CHECKSIG.to_u8()));

        // Verify exact encoded Tapscript bytes for Base::V: 0x20 || x2 || OP_CHECKSIGVERIFY.
        let v_script = ms_v.encode();
        assert_eq!(v_script.len(), 34);
        assert_eq!(v_script.as_bytes()[33], op::OP_CHECKSIGVERIFY.to_u8());

        let d_pk1 = DefiniteDescriptorKey::from_str(&pk1.to_string()).unwrap();
        let d_pk2 = DefiniteDescriptorKey::from_str(&pk2.to_string()).unwrap();
        let assets = Assets::new().add(DescriptorPublicKey::from_str(&pk2.to_string()).unwrap());

        for (label, ms) in [
            ("Base::K (pk_k)", ms_k),
            ("Base::V (v:pk)", ms_v),
            ("Base::W (s:pk)", ms_w),
        ] {
            // Tr::new and Descriptor::new_tr accept the non-Base::B leaf!
            assert!(Tr::new(pk1, Some(TapTree::Leaf(Arc::new(ms.clone())))).is_ok());
            let desc = Descriptor::new_tr(pk1, Some(TapTree::Leaf(Arc::new(ms.clone())))).unwrap();

            // Tr::sanity_check() / Descriptor::sanity_check() ALSO return Ok(())!
            assert!(desc.sanity_check().is_ok());

            // Lift falsely reports or(pk(pk1), pk(pk2)) as if the leaf required pk2's signature!
            let lifted = desc.lift().unwrap();
            assert!(lifted.to_string().contains(&pk2.to_string()));

            // Display -> FromStr round-trip breaks with Error::NonTopLevel!
            let s = desc.to_string();
            let reparsed = Descriptor::<PublicKey>::from_str(&s);
            assert!(matches!(reparsed, Err(Error::NonTopLevel(_))));

            // DefiniteDescriptorKey version: Plan::plan succeeds!
            let d_ms = match label {
                "Base::K (pk_k)" => {
                    Miniscript::<DefiniteDescriptorKey, Tap>::from_ast(Terminal::PkK(d_pk2.clone()))
                        .unwrap()
                }
                "Base::V (v:pk)" => {
                    let k = Miniscript::from_ast(Terminal::PkK(d_pk2.clone())).unwrap();
                    let b = Miniscript::from_ast(Terminal::Check(Arc::new(k))).unwrap();
                    Miniscript::from_ast(Terminal::Verify(Arc::new(b))).unwrap()
                }
                _ => {
                    let k = Miniscript::from_ast(Terminal::PkK(d_pk2.clone())).unwrap();
                    let b = Miniscript::from_ast(Terminal::Check(Arc::new(k))).unwrap();
                    Miniscript::from_ast(Terminal::Swap(Arc::new(b))).unwrap()
                }
            };
            let d_desc =
                Descriptor::new_tr(d_pk1.clone(), Some(TapTree::Leaf(Arc::new(d_ms)))).unwrap();
            assert!(d_desc.clone().plan(&assets).is_ok());

            // PSBT update succeeds, signing produces a valid Schnorr sig, yet finalize_mut fails!
            let spk = desc.script_pubkey();
            let tx = Transaction {
                version: transaction::Version::TWO,
                lock_time: absolute::LockTime::ZERO,
                input: vec![TxIn { previous_output: OutPoint::null(), ..Default::default() }],
                output: vec![TxOut { value: Amount::from_sat(1000), script_pubkey: spk.clone() }],
            };
            let prevout = TxOut { value: Amount::from_sat(2000), script_pubkey: spk.clone() };
            let mut psbt = Psbt::from_unsigned_tx(tx.clone()).unwrap();
            psbt.inputs[0].witness_utxo = Some(prevout.clone());
            psbt.update_input_with_descriptor(0, &d_desc).unwrap();

            let leaf_script = ms.encode();
            let leaf_hash =
                taproot::TapLeafHash::from_script(&leaf_script, taproot::LeafVersion::TapScript);
            let mut cache = SighashCache::new(&tx);
            let prevouts_arr = [prevout];
            let prevouts = Prevouts::All(&prevouts_arr);
            let sighash = cache
                .taproot_script_spend_signature_hash(
                    0,
                    &prevouts,
                    leaf_hash,
                    TapSighashType::Default,
                )
                .unwrap();
            let kp2 = UntweakedKeypair::from_secret_key(&secp, &sk2);
            let sig = secp.sign_schnorr_no_aux_rand(&secp256k1::Message::from(sighash), &kp2);
            let tap_sig =
                taproot::Signature { signature: sig, sighash_type: TapSighashType::Default };

            psbt.inputs[0].tap_script_sigs.insert((x2, leaf_hash), tap_sig);
            let fin_err = psbt.finalize_mut(&secp).unwrap_err();
            assert!(matches!(
                fin_err.as_slice(),
                [PsbtError::InputError(InputError::CouldNotSatisfyTr, 0)]
            ));

            // Direct Descriptor::get_satisfaction succeeds, yet Interpreter::from_txdata rejects its witness!
            let mut sat_map = BTreeMap::new();
            sat_map.insert((pk2, leaf_hash), tap_sig);
            let (wit_vecs, script_sig) = desc.get_satisfaction(&sat_map).unwrap();
            assert_eq!(wit_vecs.len(), 3);
            let wit = Witness::from_slice(&wit_vecs);
            let interp_err = miniscript::interpreter::Interpreter::from_txdata(
                &spk,
                &script_sig,
                &wit,
                bitcoin::Sequence::MAX,
                absolute::LockTime::ZERO,
            )
            .err()
            .expect("interpreter must reject non-top-level witness");

            println!(
                "PROVED {}: script={:?} | Tr::new=Ok | sanity_check=Ok | lift={} | from_str={:?} | plan=Ok | psbt.finalize_mut=Err(CouldNotSatisfyTr) | get_satisfaction=Ok(3 items) | interpreter={:?}",
                label,
                leaf_script,
                lifted,
                reparsed.unwrap_err(),
                interp_err
            );
        }
    }
}
