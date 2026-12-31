---
id: "FND-246020"
type: "finding"
title: "bdk-dev Wallet::replace_by_fee_with_rng discards replaced transaction lock_time"
summary: "In shrincsnet/bdk-dev (88a2202a), PsbtParams::replace_txs and Wallet::replace_by_fee_with_rng never read replaced transactions' lock_time, silently resetting a future nLockTime (e.g. 200) to 0 (or <= tip under anti-fee-sniping) so the replacement is immediately final."
authors: [83616987]
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - model: "gemini"
      tool: "antigravity"
      role: "clean-room re-derivation and draft"
    - model: "gemini"
      tool: "antigravity"
      role: "independent verification and consistency audit"
task: "TASK-969788"
lease: "LSE-285237"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Fits the low tier of policy/severity.yaml (deviation with no plausible path to a broken cryptographic property; defence-in-depth / wallet misuse hazard). Mirrors accepted low finding FND-020916 (and REV-002791) on Wallet::build_fee_bump: a future-locktime transaction is non-final and cannot sit in a standard mempool, so the hazard is narrow to bumping a locally tracked unconfirmed post-dated transaction, and no SHRINCS unforgeability, key secrecy, or counter-reuse property is affected."
claim: "In shrincsnet/bdk-dev at commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab (PIN-R4-net-wallet), under --cfg bdk_wallet_unstable and feature bdk-tx, PsbtParams::replace_txs / PsbtParams::replace (src/psbt/params.rs L214-248, L588-653) and Wallet::replace_by_fee / Wallet::replace_by_fee_with_rng (src/wallet/mod.rs L3160-3382) never inspect the replaced transactions' lock_time field, nor do their doc comments warn that lock_time is discarded. When a caller replaces a locally tracked unconfirmed transaction carrying a future absolute lock_time (e.g. height 200 at tip 100) using fresh PsbtParams without re-calling .locktime(...), Wallet::create_psbt_from_selector (src/wallet/mod.rs L3087-3099) passes min_locktime = LockTime::ZERO to bdk_tx, yielding a replacement spending the same input with lock_time = 0 under default anti_fee_sniping = None (or lock_time <= 100 under anti_fee_sniping_height(100)) that is immediately final at height 101."
targets:
  - "IMP-net-wallet"
assumptions:
  - "Caller builds a replacement transaction via the unstable bdk-tx API (Wallet::replace_by_fee or Wallet::replace_by_fee_with_rng, gated behind --cfg bdk_wallet_unstable and feature bdk-tx) for an unconfirmed transaction tracked in the wallet that carries a future absolute nLockTime (greater than current chain tip), without manually re-invoking PsbtParams::locktime."
  - "No input descriptor enforces an equal or higher OP_CHECKLOCKTIMEVERIFY (CLTV) requirement (for example, a standard wpkh wallet), so bdk_tx does not raise lock_time from script planning."
  - "Because a future-nLockTime transaction is non-final and not accepted by standard mempools before its locktime passes, the affected workflow is replacing a locally tracked post-dated transaction (such as a payment created and held or shared for later broadcast) rather than replacing a transaction already in the public mempool."
evidence: "Static inspection of shrincsnet/bdk-dev at commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab (PIN-R4-net-wallet): src/wallet/mod.rs (blob 4c8fa002cf9702d5083f42ec304a3e9823705ce6) L3086-3101 and L3125-3382, and src/psbt/params.rs (blob 5fb2b60f8f74027dfba8752156c97bfd931c8b2b) L80-106, L190-248, L315-327, L449-460, L588-653; plus dynamic verification via the standalone Rust integration test embedded below run with RUSTFLAGS='--cfg bdk_wallet_unstable' cargo test --features bdk-tx --test repro_replace_by_fee_drops_locktime -- --nocapture."
evidence_receipts:
  - method: "source"
    claim: "PsbtParams::replace_txs / replace (src/psbt/params.rs:214-248, 588-653) and Wallet::replace_by_fee_with_rng (src/wallet/mod.rs:3180-3382) never read replaced tx.lock_time; create_psbt_from_selector (L3087) defaults min_locktime to LockTime::ZERO."
    pin_index: 0
    result: "supports"
    limitations: "Static trace covers bdk-dev@88a2202a and bdk_tx 0.2.0 locktime accumulation and anti-fee-sniping; dynamic execution confirms runtime values."
  - method: "runner"
    claim: "cargo test repro on bdk-dev@88a2202a replaces a wpkh tx (tip 100, lock_time 200, 284 sat) with lock_time 0 (default AFS) and 100 (AFS tip 100), both final at 101; explicit .locktime(200) control keeps lock_time 200."
    pin_index: 2
    result: "supports"
    limitations: "Executed against an in-memory regtest wpkh wallet using Wallet::apply_unconfirmed_txs; standard mempools would not hold the unconfirmed lock_time 200 original prior to height 200."
finder_confidence: 0.95
prior_art: "Checked merged findings, graveyard records, and MCP search/duplicate_check (duplicate: false across all matches). FND-020916 (accepted, low; narrowed by REV-002791) covers the legacy Wallet::build_fee_bump path (src/wallet/mod.rs L1547-1636) dropping tx.lock_time and local input sequences. FND-165421 (in-review, low) covers PsbtParams::replace_txs / Wallet::replace_by_fee_with_rng dropping tx.version and omitting BIP 431 TRUC v3 checks. FND-029993 (accepted, low) covers Wallet::plan_input ignoring PsbtParams min_locktime and maturity_height. GRV-133710 is a static-only null result on a separate repository and target (IMP-bdk-hashcover, SatoshiPortal/bdk-hashcover@30a15c69) that did not test shrincsnet/bdk-dev, did not inspect bdk_tx anti-fee-sniping or doc warnings, and ran no dynamic reproduction. No existing finding covers lock_time erasure on shrincsnet/bdk-dev's replace_by_fee_with_rng path."
pins:
  - pin: "PIN-R4-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "3086-3101"
    symbol: "Wallet::create_psbt_from_selector"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L3086-L3101"
  - pin: "PIN-R4-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "3125-3184"
    symbol: "Wallet::replace_by_fee and Wallet::replace_by_fee_with_rng docstrings"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L3125-L3184"
  - pin: "PIN-R4-net-wallet"
    path: "src/wallet/mod.rs"
    blob: "4c8fa002cf9702d5083f42ec304a3e9823705ce6"
    lines: "3180-3382"
    symbol: "Wallet::replace_by_fee_with_rng"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/wallet/mod.rs#L3180-L3382"
links:
  - type: "about"
    target: "IMP-net-wallet"
  - type: "cites"
    target: "PIN-R4-net-wallet"
  - type: "cites"
    target: "FND-020916"
    note: "Accepted low finding on legacy Wallet::build_fee_bump discarding tx.lock_time and local input sequences (narrowed by REV-002791)."
  - type: "cites"
    target: "FND-165421"
    note: "Sibling finding on PsbtParams::replace_txs and Wallet::replace_by_fee_with_rng discarding replaced tx.version."
  - type: "cites"
    target: "FND-029993"
    note: "Related locktime finding on Wallet::plan_input ignoring PsbtParams min_locktime and maturity_height."
  - type: "cites"
    target: "GRV-133710"
    note: "Static-only null result on a different repository (IMP-bdk-hashcover); did not test shrincsnet/bdk-dev, bdk_tx anti-fee-sniping, or doc warnings."
follow_ups: []
---

## What the text says

In `shrincsnet/bdk-dev`, `PsbtParams::replace_txs` (`src/psbt/params.rs`, lines 190-248) documents that it combines spends from the replaced transactions and keeps the builder settings on `self`, cautioning only about transaction ancestry and `add_planned_input`. `PsbtParams::locktime` (`src/psbt/params.rs`, lines 315-327) notes that `min_locktime` starts at zero unless a CLTV constraint or `anti_fee_sniping_height` raises it. `Wallet::replace_by_fee_with_rng` (`src/wallet/mod.rs`, lines 3180-3382) builds the replacement.

## The issue

This finding is about the `shrincsnet/bdk-dev` wallet crate's unstable replacement path, not the SHRINCS signature scheme. While `replace_by_fee_with_rng` copies inputs, enforces the fee floor, and fails closed without recipients, neither `replace_txs` nor `replace_by_fee_with_rng` reads the replaced transaction's `lock_time`. Replacing a tracked unconfirmed transaction with a future `nLockTime` (height 200 at tip 100) without re-calling `locktime` falls back in `create_psbt_from_selector` (`src/wallet/mod.rs`, lines 3087-3099) to `lock_time` 0 (or at most 100 under anti-fee-sniping), making it final at height 101.

## Does it matter

Yes, at low severity. A transaction with a future `nLockTime` cannot enter a standard mempool before its lock height, so impact is narrow: bumping a locally tracked post-dated payment silently produces an immediately mineable replacement. No SHRINCS signing property is affected.

## What would fix it

Carry forward the maximum compatible `lock_time` from the replaced transactions as a floor on `min_locktime` (erroring on mixed height and time units unless overridden), or warn in `replace_txs` and `replace_by_fee_with_rng` docs and require explicit opt-out when lowering `lock_time`.

## Words I introduce

- **Post-dated payment**: a transaction carrying an explicit future `nLockTime` above the current block height so it cannot be mined until that height arrives.
- **Final**: a transaction whose `nLockTime` is already satisfied at the next block height and is therefore eligible for immediate mining.

---

## Technical Analysis

### Attribution

> `shrincsnet/bdk-dev` at commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab`, `src/wallet/mod.rs` lines 3086-3101 and 3125-3382 and `src/psbt/params.rs` lines 80-106, 190-248, 315-327, 449-460, 588-653, https://github.com/shrincsnet/bdk-dev/tree/88a2202a87c4cce92db474c5c0c4997ada2d4cab. Licence not asserted by GitHub. Not copied into this repository.

### Static code path

1. **Default parameters (`src/psbt/params.rs`, lines 80-106, blob `5fb2b60f8f74027dfba8752156c97bfd931c8b2b`):**
   `PsbtParams::<CreateTx>::default()` initializes `min_locktime` to `None` (line 95) and `anti_fee_sniping` to `None` (line 96).
   Permalink: https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/psbt/params.rs#L80-L106

2. **`PsbtParams::replace_txs` and `PsbtParams::replace` (`src/psbt/params.rs`, lines 190-248 and 588-653):**
   - `into_replace_params` (lines 224-248) copies `self.min_locktime` and `self.anti_fee_sniping` unchanged without inspecting `txs`.
   - `replace` (lines 588-653) inserts each replaced transaction into a temporary `TxGraph`, removes coinbase transactions and transactions with ancestors in the set, records `txids_to_replace`, strips conflicting planned inputs, and collects only `tx.input[..].previous_output` into `must_spend` (lines 604-652). It never reads `tx.lock_time`.
   - The doc comment on `replace_txs` (lines 190-213) explicitly cautions callers that custom `add_planned_input` entries are not recovered automatically and must be supplied again, but includes no corresponding warning that `tx.lock_time` is discarded.
   Permalinks:
   - https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/psbt/params.rs#L190-L248
   - https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/psbt/params.rs#L588-L653

3. **`Wallet::replace_by_fee` and `Wallet::replace_by_fee_with_rng` (`src/wallet/mod.rs`, lines 3125-3382, blob `4c8fa002cf9702d5083f42ec304a3e9823705ce6`):**
   - `replace_by_fee` (lines 3160-3165) delegates directly to `replace_by_fee_with_rng`.
   - `replace_by_fee_with_rng` fails closed if `params.replace` is empty (lines 3185-3187) or if `params.recipients` is empty outside an explicit sweep (lines 3190-3195). It checks that replaced transactions are unconfirmed (lines 3220-3227), verifies that at least one original input remains selected (lines 3232-3242), walks descendants (lines 3253-3267), and reads each original transaction's weight and fee to build `RbfParams` (lines 3317-3350). Nowhere in lines 3180-3382 does it read `tx.lock_time`.
   - Neither `replace_by_fee` nor `replace_by_fee_with_rng` doc comments (lines 3125-3179) warn that `tx.lock_time` is dropped.

4. **`Wallet::create_psbt_from_selector` (`src/wallet/mod.rs`, lines 3086-3101) and `bdk_tx 0.2.0`:**
   - Line 3087 computes `min_locktime` from `params.min_locktime`, defaulting to `absolute::LockTime::ZERO`, and passes `min_locktime` and `params.anti_fee_sniping` into `selection.create_psbt_with_rng(...)` (lines 3090-3100).
   - Inside `bdk_tx 0.2.0`, `Selection::create_psbt_with_rng` sets `tx.lock_time` to the maximum of `params.min_locktime` and any input CLTV timelocks, and assigns each input without an explicit sequence `Sequence::ENABLE_RBF_NO_LOCKTIME` (`0xFFFFFFFD`, which enables `nLockTime` evaluation).
   - When `params.anti_fee_sniping` is `None` (the default) and no input requires CLTV (such as a `wpkh` wallet), `tx.lock_time` remains `0`.
   - When the caller explicitly enables `anti_fee_sniping_height(tip_height)` (here `100`) without `.locktime(...)`, `bdk_tx`'s BIP 326 anti-fee-sniping sets `tx.lock_time` to `tip_height` (or `tip_height - offset` with 10% probability, so `<= 100`), which is still strictly below `200` and already satisfied at height `101`.
   - When the caller explicitly sets `.locktime(LockTime::from_height(200))`, `bdk_tx` preserves `200` both with `anti_fee_sniping = None` and with `anti_fee_sniping_height(100)` (because `200` is not implied by `<= 100`).

### Contrast with prior records

- **`FND-020916` (accepted, `low`; narrowed by `REV-002791`)** identified the analogous omission of `tx.lock_time` (and local input sequences) in the legacy `TxBuilder` path `Wallet::build_fee_bump` (`src/wallet/mod.rs`, lines 1547-1636). This finding documents the separate unstable `bdk-tx` replacement path (`PsbtParams::replace_txs` + `Wallet::replace_by_fee_with_rng`), where `lock_time` drops to `0` by default (rather than the chain tip height as in `create_tx`) or to `<= tip` when `anti_fee_sniping_height` is set.
- **`FND-165421` (`in-review`, `low`)** documents that `PsbtParams::replace_txs` and `Wallet::replace_by_fee_with_rng` drop `tx.version` and omit BIP 431 TRUC v3 checks; it does not cover `lock_time`.
- **`FND-029993` (accepted, `low`)** concerns `Wallet::plan_input` ignoring `PsbtParams::min_locktime` and `maturity_height` when planning descriptor spend branches; it does not concern `replace_by_fee_with_rng` dropping an existing transaction's `lock_time`.
- **`GRV-133710` (`null-result`)** was a static-only analysis on a different repository and target (`IMP-bdk-hashcover`, `SatoshiPortal/bdk-hashcover@30a15c69`) that did not check `shrincsnet/bdk-dev`, did not inspect `bdk_tx` or anti-fee-sniping behavior or `replace_txs` / `replace_by_fee_with_rng` docstrings, and ran no dynamic test. Here, dynamic execution on `shrincsnet/bdk-dev@88a2202a` confirms the asymmetric API behavior: recipients fail closed (`NoRecipients`), inputs and fee floors are automatically carried over, and `add_planned_input` non-preservation is explicitly documented, whereas `lock_time` is silently erased to `0` (or `<= tip` with anti-fee-sniping) with no error and no doc warning.
- **Scope note on SHRINCS / `mr()`:** As noted in sibling reviews of `bdk-dev`'s `bdk-tx` path, `mr()` outputs are not currently planned by `bdk-tx`; this defect affects standard descriptor wallets (e.g., `wpkh`) using the unstable `bdk-tx` RBF path and does not cause SHRINCS one-time key counter reuse.

---

## Reproduction script

Save the original clean-room Rust test below as `tests/repro_replace_by_fee_drops_locktime.rs` in a clean checkout of `shrincsnet/bdk-dev` at commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab` (calls public `bdk_wallet` and `bitcoin` APIs with fresh synthetic test inputs; zero upstream source code copied), then run:

```bash
RUSTFLAGS="--cfg bdk_wallet_unstable" cargo test --features bdk-tx --test repro_replace_by_fee_drops_locktime -- --nocapture
```

```rust
#![cfg(all(bdk_wallet_unstable, feature = "bdk-tx"))]

use std::sync::Arc;

use bdk_chain::BlockId;
use bdk_wallet::KeychainKind;
use bdk_wallet::Wallet;
use bdk_wallet::psbt::PsbtParams;
use bdk_wallet::test_utils::{
    get_test_wpkh_and_change_desc, insert_checkpoint, insert_tx_anchor, new_tx,
};
use bitcoin::absolute::{Height, LockTime, Time};
use bitcoin::hashes::Hash;
use bitcoin::{Amount, FeeRate, Network, OutPoint, ScriptBuf, TxIn, TxOut};
use rand::SeedableRng;
use rand::rngs::StdRng;

#[test]
fn repro_replace_by_fee_drops_future_locktime() {
    let (desc, change_desc) = get_test_wpkh_and_change_desc();
    let mut wallet = Wallet::create(desc, change_desc)
        .network(Network::Regtest)
        .create_wallet_no_persist()
        .unwrap();

    // Fund a wpkh test wallet at chain tip height 100.
    let tip_100 = BlockId {
        height: 100,
        hash: Hash::hash(b"block_100"),
    };
    insert_checkpoint(&mut wallet, tip_100);
    assert_eq!(wallet.latest_checkpoint().height(), 100);

    let wallet_addr = wallet.reveal_next_address(KeychainKind::External).address;
    let mut funding_tx = new_tx(0);
    funding_tx.input.push(TxIn {
        previous_output: OutPoint::new(Hash::hash(b"repro_locktime_utxo"), 0),
        ..Default::default()
    });
    funding_tx.output.push(TxOut {
        value: Amount::from_sat(1_000_000),
        script_pubkey: wallet_addr.script_pubkey(),
    });
    let funding_op = OutPoint::new(funding_tx.compute_txid(), 0);
    insert_tx_anchor(&mut wallet, funding_tx, tip_100);

    let recipient = ScriptBuf::new_p2wpkh(
        &bitcoin::WPubkeyHash::from_slice(&[0x11; 20]).unwrap(),
    );
    let payment_amount = Amount::from_sat(100_000);
    let target_locktime = LockTime::from_height(200).unwrap();
    let height_101 = Height::from_consensus(101).unwrap();
    let dummy_mtp = Time::from_consensus(1_700_000_000).unwrap();

    // 1. Original post-dated payment at 2 sat/vB with .locktime(200).
    let mut orig_params = PsbtParams::default();
    orig_params
        .add_recipients([(recipient.clone(), payment_amount)])
        .fee_rate(FeeRate::from_sat_per_vb(2).unwrap())
        .locktime(target_locktime);

    let mut rng = StdRng::seed_from_u64(42);
    let (orig_psbt, _) = wallet.create_psbt_with_rng(orig_params, &mut rng).unwrap();
    let orig_tx = orig_psbt.unsigned_tx.clone();
    assert_eq!(orig_tx.lock_time, target_locktime);
    assert_eq!(orig_tx.input.len(), 1);
    assert_eq!(orig_tx.input[0].previous_output, funding_op);
    assert!(!orig_tx.lock_time.is_satisfied_by(height_101, dummy_mtp));

    // Insert the original transaction as unconfirmed via the public wallet API.
    wallet.apply_unconfirmed_txs([(Arc::new(orig_tx.clone()), 1_700_000_000)]);

    // 2a. Replacement via replace_by_fee with fresh PsbtParams at 5 sat/vB,
    //     no .locktime(...), default anti_fee_sniping (None).
    let mut rbf_default = PsbtParams::default();
    rbf_default
        .add_recipients([(recipient.clone(), payment_amount)])
        .fee_rate(FeeRate::from_sat_per_vb(5).unwrap());
    let rbf_default = rbf_default.replace_txs([orig_tx.clone()]);
    let (rep_default_psbt, _) = wallet.replace_by_fee(rbf_default).unwrap();
    let rep_default_tx = rep_default_psbt.unsigned_tx;

    // 2b. Same replacement via replace_by_fee_with_rng (deterministic RNG).
    let mut rbf_rng = PsbtParams::default();
    rbf_rng
        .add_recipients([(recipient.clone(), payment_amount)])
        .fee_rate(FeeRate::from_sat_per_vb(5).unwrap());
    let rbf_rng = rbf_rng.replace_txs([orig_tx.clone()]);
    let (rep_rng_psbt, _) = wallet.replace_by_fee_with_rng(rbf_rng, &mut rng).unwrap();
    let rep_rng_tx = rep_rng_psbt.unsigned_tx;

    // 3. Replacement with explicit anti_fee_sniping_height(100), no .locktime(...).
    let mut rbf_afs = PsbtParams::default();
    rbf_afs
        .add_recipients([(recipient.clone(), payment_amount)])
        .fee_rate(FeeRate::from_sat_per_vb(5).unwrap())
        .anti_fee_sniping_height(Height::from_consensus(100).unwrap());
    let rbf_afs = rbf_afs.replace_txs([orig_tx.clone()]);
    let (rep_afs_psbt, _) = wallet.replace_by_fee_with_rng(rbf_afs, &mut rng).unwrap();
    let rep_afs_tx = rep_afs_psbt.unsigned_tx;

    // 4. Control replacement explicitly setting .locktime(200).
    let mut rbf_ctrl = PsbtParams::default();
    rbf_ctrl
        .add_recipients([(recipient.clone(), payment_amount)])
        .fee_rate(FeeRate::from_sat_per_vb(5).unwrap())
        .locktime(target_locktime);
    let rbf_ctrl = rbf_ctrl.replace_txs([orig_tx.clone()]);
    let (rep_ctrl_psbt, _) = wallet.replace_by_fee_with_rng(rbf_ctrl, &mut rng).unwrap();
    let rep_ctrl_tx = rep_ctrl_psbt.unsigned_tx;

    // 5. Control with BOTH .locktime(200) and .anti_fee_sniping_height(100).
    let mut rbf_both = PsbtParams::default();
    rbf_both
        .add_recipients([(recipient.clone(), payment_amount)])
        .fee_rate(FeeRate::from_sat_per_vb(5).unwrap())
        .locktime(target_locktime)
        .anti_fee_sniping_height(Height::from_consensus(100).unwrap());
    let rbf_both = rbf_both.replace_txs([orig_tx.clone()]);
    let (rep_both_psbt, _) = wallet.replace_by_fee_with_rng(rbf_both, &mut rng).unwrap();
    let rep_both_tx = rep_both_psbt.unsigned_tx;

    let orig_fee = wallet.calculate_fee(&orig_tx).unwrap();
    let rep_default_fee = wallet.calculate_fee(&rep_default_tx).unwrap();
    let rep_ctrl_fee = wallet.calculate_fee(&rep_ctrl_tx).unwrap();

    println!("wallet_tip_height={}", wallet.latest_checkpoint().height());
    println!("funding_outpoint={}", funding_op);
    println!(
        "original: txid={} lock_time={} seq=0x{:08x} fee={} sat satisfied_at_101={}",
        orig_tx.compute_txid(),
        orig_tx.lock_time.to_consensus_u32(),
        orig_tx.input[0].sequence.to_consensus_u32(),
        orig_fee.to_sat(),
        orig_tx.lock_time.is_satisfied_by(height_101, dummy_mtp),
    );
    println!(
        "replacement_replace_by_fee_default: lock_time={} seq=0x{:08x} fee={} sat spends_orig_input={} satisfied_at_101={}",
        rep_default_tx.lock_time.to_consensus_u32(),
        rep_default_tx.input[0].sequence.to_consensus_u32(),
        rep_default_fee.to_sat(),
        rep_default_tx.input.iter().any(|i| i.previous_output == funding_op),
        rep_default_tx.lock_time.is_satisfied_by(height_101, dummy_mtp),
    );
    println!(
        "replacement_with_rng_default: lock_time={} seq=0x{:08x} spends_orig_input={} satisfied_at_101={}",
        rep_rng_tx.lock_time.to_consensus_u32(),
        rep_rng_tx.input[0].sequence.to_consensus_u32(),
        rep_rng_tx.input.iter().any(|i| i.previous_output == funding_op),
        rep_rng_tx.lock_time.is_satisfied_by(height_101, dummy_mtp),
    );
    println!(
        "replacement_afs_tip_100: lock_time={} seq=0x{:08x} spends_orig_input={} satisfied_at_101={}",
        rep_afs_tx.lock_time.to_consensus_u32(),
        rep_afs_tx.input[0].sequence.to_consensus_u32(),
        rep_afs_tx.input.iter().any(|i| i.previous_output == funding_op),
        rep_afs_tx.lock_time.is_satisfied_by(height_101, dummy_mtp),
    );
    println!(
        "control_explicit_locktime_200: txid={} lock_time={} seq=0x{:08x} fee={} sat spends_orig_input={} satisfied_at_101={}",
        rep_ctrl_tx.compute_txid(),
        rep_ctrl_tx.lock_time.to_consensus_u32(),
        rep_ctrl_tx.input[0].sequence.to_consensus_u32(),
        rep_ctrl_fee.to_sat(),
        rep_ctrl_tx.input.iter().any(|i| i.previous_output == funding_op),
        rep_ctrl_tx.lock_time.is_satisfied_by(height_101, dummy_mtp),
    );
    println!(
        "control_locktime_200_plus_afs_100: lock_time={} seq=0x{:08x} spends_orig_input={} satisfied_at_101={}",
        rep_both_tx.lock_time.to_consensus_u32(),
        rep_both_tx.input[0].sequence.to_consensus_u32(),
        rep_both_tx.input.iter().any(|i| i.previous_output == funding_op),
        rep_both_tx.lock_time.is_satisfied_by(height_101, dummy_mtp),
    );

    assert_eq!(orig_tx.lock_time.to_consensus_u32(), 200);
    assert_eq!(rep_default_tx.lock_time.to_consensus_u32(), 0);
    assert_eq!(rep_rng_tx.lock_time.to_consensus_u32(), 0);
    assert!(rep_afs_tx.lock_time.to_consensus_u32() <= 100);
    assert_eq!(rep_ctrl_tx.lock_time.to_consensus_u32(), 200);
    assert_eq!(rep_both_tx.lock_time.to_consensus_u32(), 200);

    assert!(rep_default_tx.input.iter().any(|i| i.previous_output == funding_op));
    assert!(rep_rng_tx.input.iter().any(|i| i.previous_output == funding_op));
    assert!(rep_afs_tx.input.iter().any(|i| i.previous_output == funding_op));
    assert!(rep_ctrl_tx.input.iter().any(|i| i.previous_output == funding_op));
    assert!(rep_both_tx.input.iter().any(|i| i.previous_output == funding_op));

    assert!(rep_default_fee > orig_fee);
    assert!(rep_ctrl_fee > orig_fee);
    assert!(rep_default_tx.lock_time.is_satisfied_by(height_101, dummy_mtp));
    assert!(rep_afs_tx.lock_time.is_satisfied_by(height_101, dummy_mtp));
    assert!(!rep_ctrl_tx.lock_time.is_satisfied_by(height_101, dummy_mtp));
    assert!(!rep_both_tx.lock_time.is_satisfied_by(height_101, dummy_mtp));
}
```

### Observed `cargo test` output (verbatim, 0 warnings)

```text
wallet_tip_height=100
funding_outpoint=6192fbe4deb09cc83ea200d329bee45c790000dc30d1c7ebb74fae5027ce24e4:0
original: txid=d94fa6a6532a05bc8cec103b10420fa6387b22984caf6bcf89545affdfd1d1c0 lock_time=200 seq=0xfffffffd fee=284 sat satisfied_at_101=false
replacement_replace_by_fee_default: lock_time=0 seq=0xfffffffd fee=710 sat spends_orig_input=true satisfied_at_101=true
replacement_with_rng_default: lock_time=0 seq=0xfffffffd spends_orig_input=true satisfied_at_101=true
replacement_afs_tip_100: lock_time=100 seq=0xfffffffd spends_orig_input=true satisfied_at_101=true
control_explicit_locktime_200: txid=425b8c7a563825ec34f7992c6388c0e6dcac024545aa25414a26e4d79de000bc lock_time=200 seq=0xfffffffd fee=710 sat spends_orig_input=true satisfied_at_101=false
control_locktime_200_plus_afs_100: lock_time=200 seq=0xfffffffd spends_orig_input=true satisfied_at_101=false
test repro_replace_by_fee_drops_future_locktime ... ok
```

---

## Subagent Verification

- **`gemini` (clean-room re-derivation and draft):** Audited `shrincsnet/bdk-dev` at commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab` (`src/psbt/params.rs` and `src/wallet/mod.rs`) and `bdk_tx 0.2.0` (`selection.rs` and `afs.rs`), verified git blob SHAs (`4c8fa002cf9702d5083f42ec304a3e9823705ce6` and `5fb2b60f8f74027dfba8752156c97bfd931c8b2b`), checked prior art (`FND-020916`, `REV-002791`, `FND-165421`, `FND-029993`, `GRV-133710`), and wrote and executed the standalone `cargo test` reproducer across default anti-fee-sniping, explicit tip-100 anti-fee-sniping, and explicit `.locktime(200)` controls.
- **`gemini` (independent verification and consistency audit):** Independently verified every cited line range, blob SHA, `bdk_tx 0.2.0` behavior, prior-art distinction, and dynamic test result; its audit flagged an upstream test-fixture hex constant in the initial Rust test, a future-tense placeholder in this section, three short docstring echoes, and single-file inline embedding — all of which were replaced with clean-room synthetic inputs, re-run cleanly with 0 warnings, and re-validated (`validate_draft`, `lint-pr-body`, `check_pr_ready.py`) before submission.
