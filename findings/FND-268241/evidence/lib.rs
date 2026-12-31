#[cfg(test)]
mod tests {
    use bdk_chain::{BlockId, ConfirmationBlockTime};
    use bdk_wallet::descriptor::IntoWalletDescriptor;
    use bdk_wallet::psbt::{PsbtParams, SelectionStrategy};
    use bdk_wallet::test_utils::{
        get_test_tr_single_sig, get_test_wpkh, insert_anchor, insert_checkpoint, insert_tx,
        receive_output_in_latest_block,
    };
    use bdk_wallet::{KeychainKind, Wallet};
    use bitcoin::hashes::Hash as _;
    use bitcoin::transaction::Version;
    use bitcoin::{
        Amount, BlockHash, FeeRate, Network, OutPoint, ScriptBuf, Sequence, Transaction, TxOut,
        absolute,
    };
    use miniscript::descriptor::KeyMapWrapper;

    /// Witness 1: `Wallet::create_psbt` and `Wallet::replace_by_fee` silently ignore
    /// `PsbtParams::only_witness_utxo()` on all wallet-managed SegWit v0 and Taproot inputs
    /// because `Wallet::plan_input` (`src/wallet/mod.rs:3422-3459`) unconditionally calls
    /// `Input::from_prev_tx` (never `Input::from_prev_txout`), and
    /// `bdk_tx::Selection::create_psbt_with_rng` unconditionally copies `plan_input.prev_tx()`
    /// into `psbt_input.non_witness_utxo` regardless of `mandate_full_tx_for_segwit_v0`.
    #[test]
    fn witness_only_witness_utxo_ignored_in_create_psbt_and_rbf() {
        // --- Part A: SegWit v0 (wpkh) wallet with a 50-output batch parent tx ---
        let mut wpkh_wallet = Wallet::create_single(get_test_wpkh())
            .network(Network::Regtest)
            .create_wallet_no_persist()
            .unwrap();
        let blk = BlockId {
            height: 100,
            hash: BlockHash::from_byte_array([0xaa; 32]),
        };
        insert_checkpoint(&mut wpkh_wallet, blk);

        let recv_spk = wpkh_wallet
            .reveal_next_address(KeychainKind::External)
            .script_pubkey();
        let mut batch_outputs = vec![TxOut {
            value: Amount::from_sat(100_000),
            script_pubkey: recv_spk,
        }];
        for i in 1u8..50 {
            batch_outputs.push(TxOut {
                value: Amount::from_sat(10_000),
                script_pubkey: ScriptBuf::new_op_return([i; 32]),
            });
        }
        let batch_parent = Transaction {
            version: Version::TWO,
            lock_time: absolute::LockTime::ZERO,
            input: vec![],
            output: batch_outputs,
        };
        let batch_txid = batch_parent.compute_txid();
        insert_tx(&mut wpkh_wallet, batch_parent);
        insert_anchor(
            &mut wpkh_wallet,
            batch_txid,
            ConfirmationBlockTime {
                block_id: blk,
                confirmation_time: 1_700_000_000,
            },
        );
        let wpkh_op = OutPoint::new(batch_txid, 0);
        let recipient = wpkh_wallet
            .peek_address(KeychainKind::External, 5)
            .address
            .script_pubkey();

        // Compare legacy TxBuilder::only_witness_utxo() vs PsbtParams (default & only_witness_utxo)
        let tx_builder_psbt = {
            let mut b = wpkh_wallet.build_tx();
            b.add_utxo(wpkh_op)
                .unwrap()
                .manually_selected_only()
                .add_recipient(recipient.clone(), Amount::from_sat(50_000))
                .fee_rate(FeeRate::from_sat_per_vb_u32(2))
                .only_witness_utxo();
            b.finish().unwrap()
        };
        assert!(tx_builder_psbt.inputs[0].witness_utxo.is_some());
        assert!(tx_builder_psbt.inputs[0].non_witness_utxo.is_none());

        let mut params_default = PsbtParams::default();
        params_default
            .add_utxos(&[wpkh_op])
            .manually_selected_only()
            .add_recipients([(recipient.clone(), Amount::from_sat(50_000))])
            .fee_rate(FeeRate::from_sat_per_vb_u32(2));
        let (create_psbt_default, _) = wpkh_wallet.create_psbt(params_default).unwrap();

        let mut params_only_witness = PsbtParams::default();
        params_only_witness
            .add_utxos(&[wpkh_op])
            .manually_selected_only()
            .add_recipients([(recipient.clone(), Amount::from_sat(50_000))])
            .fee_rate(FeeRate::from_sat_per_vb_u32(2))
            .only_witness_utxo();
        let (create_psbt_only_witness, _) = wpkh_wallet.create_psbt(params_only_witness).unwrap();

        println!(
            "[W1 wpkh] TxBuilder(only_witness_utxo).non_witness_utxo.is_some() = {}",
            tx_builder_psbt.inputs[0].non_witness_utxo.is_some()
        );
        println!(
            "[W1 wpkh] create_psbt(default).non_witness_utxo.is_some() = {}",
            create_psbt_default.inputs[0].non_witness_utxo.is_some()
        );
        println!(
            "[W1 wpkh] create_psbt(only_witness_utxo).non_witness_utxo.is_some() = {}",
            create_psbt_only_witness.inputs[0].non_witness_utxo.is_some()
        );
        println!(
            "[W1 wpkh] serialized PSBT bytes (50-output parent): TxBuilder={} vs create_psbt(default)={} vs create_psbt(only_witness_utxo)={}",
            tx_builder_psbt.serialize().len(),
            create_psbt_default.serialize().len(),
            create_psbt_only_witness.serialize().len()
        );

        assert!(create_psbt_only_witness.inputs[0].witness_utxo.is_some());
        assert!(
            create_psbt_only_witness.inputs[0].non_witness_utxo.is_some(),
            "BUG: create_psbt ignores PsbtParams::only_witness_utxo() and embeds full non_witness_utxo"
        );
        assert_eq!(
            create_psbt_default.inputs[0].non_witness_utxo,
            create_psbt_only_witness.inputs[0].non_witness_utxo,
            "BUG: non_witness_utxo is identical with and without only_witness_utxo()"
        );
        assert!(
            create_psbt_only_witness.serialize().len() > tx_builder_psbt.serialize().len() + 2000,
            "BUG: PSBT bloated by >2000 bytes with full parent tx despite only_witness_utxo()"
        );

        // --- Part B: Taproot (tr) wallet with PsbtParams::only_witness_utxo() ---
        let mut tr_wallet = Wallet::create_single(get_test_tr_single_sig())
            .network(Network::Regtest)
            .create_wallet_no_persist()
            .unwrap();
        insert_checkpoint(&mut tr_wallet, blk);
        let tr_op = receive_output_in_latest_block(&mut tr_wallet, Amount::from_sat(100_000));
        let tr_recipient = tr_wallet
            .peek_address(KeychainKind::External, 5)
            .address
            .script_pubkey();

        let tr_builder_psbt = {
            let mut b = tr_wallet.build_tx();
            b.add_utxo(tr_op)
                .unwrap()
                .manually_selected_only()
                .add_recipient(tr_recipient.clone(), Amount::from_sat(50_000))
                .fee_rate(FeeRate::from_sat_per_vb_u32(2));
            b.finish().unwrap()
        };
        assert!(tr_builder_psbt.inputs[0].non_witness_utxo.is_none());

        let mut tr_params = PsbtParams::default();
        tr_params
            .add_utxos(&[tr_op])
            .manually_selected_only()
            .add_recipients([(tr_recipient, Amount::from_sat(50_000))])
            .fee_rate(FeeRate::from_sat_per_vb_u32(2))
            .only_witness_utxo();
        let (tr_create_psbt, _) = tr_wallet.create_psbt(tr_params).unwrap();

        println!(
            "[W1 tr]   TxBuilder.non_witness_utxo.is_some() = {}",
            tr_builder_psbt.inputs[0].non_witness_utxo.is_some()
        );
        println!(
            "[W1 tr]   create_psbt(only_witness_utxo).non_witness_utxo.is_some() = {}",
            tr_create_psbt.inputs[0].non_witness_utxo.is_some()
        );
        assert!(
            tr_create_psbt.inputs[0].non_witness_utxo.is_some(),
            "BUG: create_psbt attaches non_witness_utxo even on Taproot inputs with only_witness_utxo()"
        );

        // --- Part C: replace_by_fee also ignores only_witness_utxo() ---
        let orig_tx = create_psbt_only_witness
            .clone()
            .extract_tx_unchecked_fee_rate();
        insert_tx(&mut wpkh_wallet, orig_tx.clone());
        let mut rbf_base = PsbtParams::default();
        rbf_base
            .add_recipients([(recipient, Amount::from_sat(50_000))])
            .fee_rate(FeeRate::from_sat_per_vb_u32(5))
            .only_witness_utxo();
        let rbf_params = rbf_base.replace_txs([orig_tx]);
        let (rbf_psbt, _) = wpkh_wallet.replace_by_fee(rbf_params).unwrap();

        println!(
            "[W1 rbf]  replace_by_fee(only_witness_utxo).non_witness_utxo.is_some() = {}",
            rbf_psbt.inputs[0].non_witness_utxo.is_some()
        );
        assert!(
            rbf_psbt.inputs[0].non_witness_utxo.is_some(),
            "BUG: replace_by_fee ignores PsbtParams::only_witness_utxo() and embeds full non_witness_utxo"
        );
    }

    /// Witness 2: `Wallet::create_psbt` and `Wallet::replace_by_fee` (`create_psbt_from_selector`
    /// at `src/wallet/mod.rs:3086-3100`) pass `params.version` directly to `bdk_tx` with zero
    /// validation, accepting `Version::ONE` (and `Version(0)`) even when selected inputs require
    /// BIP 68/112 `OP_CHECKSEQUENCEVERIFY` (`older(6)`). `Finalizer` finalizes the PSBT into a
    /// complete transaction with `nVersion = 1` and `nSequence = 6` that Bitcoin consensus
    /// unconditionally rejects (`SCRIPT_ERR_UNSATISFIED_LOCKTIME`).
    #[test]
    fn witness_create_psbt_accepts_version_1_and_0_with_csv_timelock() {
        let csv_desc = concat!(
            "wsh(and_v(v:pk(cVpPVruEDdmutPzisEsYvtST1usBR3ntr8pXSyt6D2YYqXRyPcFW),",
            "older(6)))"
        );
        let mut wallet = Wallet::create_single(csv_desc)
            .network(Network::Regtest)
            .create_wallet_no_persist()
            .unwrap();
        let (_parsed, keymap) = csv_desc
            .into_wallet_descriptor(wallet.secp_ctx(), Network::Regtest.into())
            .unwrap();
        let signer = KeyMapWrapper::from(keymap);

        let block_100 = BlockId {
            height: 100,
            hash: BlockHash::from_byte_array([0x11; 32]),
        };
        let block_110 = BlockId {
            height: 110,
            hash: BlockHash::from_byte_array([0x22; 32]),
        };
        insert_checkpoint(&mut wallet, block_100);
        insert_checkpoint(&mut wallet, block_110);

        let spk = wallet
            .reveal_next_address(KeychainKind::External)
            .script_pubkey();
        let funding_tx = Transaction {
            version: Version::TWO,
            lock_time: absolute::LockTime::ZERO,
            input: vec![],
            output: vec![TxOut {
                value: Amount::from_sat(100_000),
                script_pubkey: spk.clone(),
            }],
        };
        let funding_txid = funding_tx.compute_txid();
        insert_tx(&mut wallet, funding_tx);
        insert_anchor(
            &mut wallet,
            funding_txid,
            ConfirmationBlockTime {
                block_id: block_100,
                confirmation_time: 1_700_000_000,
            },
        );
        let op = OutPoint::new(funding_txid, 0);

        // Legacy TxBuilder rejects Version::ONE with CSV and Version(0):
        let legacy_v1_err = {
            let mut b = wallet.build_tx();
            b.add_utxo(op)
                .unwrap()
                .manually_selected_only()
                .add_recipient(spk.clone(), Amount::from_sat(50_000))
                .version(1);
            b.finish().unwrap_err()
        };
        let legacy_v0_err = {
            let mut b = wallet.build_tx();
            b.add_utxo(op)
                .unwrap()
                .manually_selected_only()
                .add_recipient(spk.clone(), Amount::from_sat(50_000))
                .version(0);
            b.finish().unwrap_err()
        };
        println!("[W2 legacy] build_tx version(1) with older(6) => Err({legacy_v1_err:?})");
        println!("[W2 legacy] build_tx version(0) with older(6) => Err({legacy_v0_err:?})");
        assert!(matches!(
            legacy_v1_err,
            bdk_wallet::error::CreateTxError::Version1Csv
        ));
        assert!(matches!(
            legacy_v0_err,
            bdk_wallet::error::CreateTxError::Version0
        ));

        // BUG PROOF 2a: Wallet::create_psbt accepts Version::ONE with older(6) CSV input
        // and signs + finalizes a BIP 68/112 consensus-invalid transaction!
        let mut params_v1 = PsbtParams::default();
        params_v1
            .add_utxos(&[op])
            .manually_selected_only()
            .add_recipients([(spk.clone(), Amount::from_sat(50_000))])
            .fee_rate(FeeRate::from_sat_per_vb_u32(2))
            .coin_selection(SelectionStrategy::All)
            .version(Version::ONE);
        let (mut psbt_v1, finalizer_v1) = wallet.create_psbt(params_v1).unwrap();
        psbt_v1.sign(&signer, wallet.secp_ctx()).unwrap();
        let fin_res = finalizer_v1.finalize(&mut psbt_v1);
        assert!(fin_res.is_finalized());
        let tx_v1 = psbt_v1.extract_tx().unwrap();

        println!(
            "[W2 create_psbt v1] finalized tx.version={:?}, tx.input[0].sequence={:?} (BIP68 relative_lock_time={:?}), witness_items={}",
            tx_v1.version,
            tx_v1.input[0].sequence,
            tx_v1.input[0].sequence.to_relative_lock_time(),
            tx_v1.input[0].witness.len()
        );
        assert_eq!(tx_v1.version, Version::ONE);
        assert_eq!(tx_v1.input[0].sequence, Sequence::from_height(6));

        // BUG PROOF 2b: Wallet::create_psbt ALSO accepts Version(0)!
        let mut params_v0 = PsbtParams::default();
        params_v0
            .add_utxos(&[op])
            .manually_selected_only()
            .add_recipients([(spk.clone(), Amount::from_sat(50_000))])
            .fee_rate(FeeRate::from_sat_per_vb_u32(2))
            .version(Version(0));
        let (psbt_v0, _) = wallet.create_psbt(params_v0).unwrap();
        println!(
            "[W2 create_psbt v0] created tx.version={:?}, tx.input[0].sequence={:?}",
            psbt_v0.unsigned_tx.version,
            psbt_v0.unsigned_tx.input[0].sequence
        );
        assert_eq!(psbt_v0.unsigned_tx.version, Version(0));
        assert_eq!(
            psbt_v0.unsigned_tx.input[0].sequence,
            Sequence::from_height(6)
        );

        // BUG PROOF 2c: Wallet::replace_by_fee ALSO accepts Version::ONE with older(6) CSV input!
        let mut params_v2 = PsbtParams::default();
        params_v2
            .add_utxos(&[op])
            .manually_selected_only()
            .add_recipients([(spk.clone(), Amount::from_sat(50_000))])
            .fee_rate(FeeRate::from_sat_per_vb_u32(2));
        let (mut psbt_v2, finalizer_v2) = wallet.create_psbt(params_v2).unwrap();
        psbt_v2.sign(&signer, wallet.secp_ctx()).unwrap();
        assert!(finalizer_v2.finalize(&mut psbt_v2).is_finalized());
        let orig_v2_tx = psbt_v2.extract_tx().unwrap();
        insert_tx(&mut wallet, orig_v2_tx.clone());

        let mut rbf_base = PsbtParams::default();
        rbf_base
            .add_recipients([(spk, Amount::from_sat(50_000))])
            .fee_rate(FeeRate::from_sat_per_vb_u32(5))
            .version(Version::ONE);
        let rbf_params = rbf_base.replace_txs([orig_v2_tx]);
        let (mut rbf_psbt, rbf_finalizer) = wallet.replace_by_fee(rbf_params).unwrap();
        rbf_psbt.sign(&signer, wallet.secp_ctx()).unwrap();
        assert!(rbf_finalizer.finalize(&mut rbf_psbt).is_finalized());
        let rbf_tx = rbf_psbt.extract_tx().unwrap();
        println!(
            "[W2 rbf v1] finalized tx.version={:?}, tx.input[0].sequence={:?}",
            rbf_tx.version,
            rbf_tx.input[0].sequence
        );
        assert_eq!(rbf_tx.version, Version::ONE);
        assert_eq!(rbf_tx.input[0].sequence, Sequence::from_height(6));
    }
}
