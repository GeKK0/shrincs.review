//! Proposed tests: an instrumented StateStore that records the calls the signer makes to it, and
//! three tests that hold ShrincsSigner to the order its documentation states. Written against the
//! public API at the commit under review; they pass as the code stands, and two of the three fail
//! if the reservation is moved after the signing call. Intended as tests/shrincs_store_order.rs.

use std::cell::RefCell;
use std::fmt;

use bdk_wallet::bitcoin::secp256k1::Secp256k1;
use bdk_wallet::bitcoin::{Amount, FeeRate, Psbt, ScriptBuf};
use bdk_wallet::shrincs::{
    self, KeyState, MemoryStateStore, PublicKey, ShrincsSigner, SignError, SignatureKind,
    StateStore, Structure,
};
use bdk_wallet::test_utils::*;
use bdk_wallet::Wallet;

const TPRV: &str = "tprv8ZgxMBicQKsPdy6LMhUtFHAgpocR8GC6QmwMSFpZs7h6Eziw3SpThFfczTDh5rW2krkqffa11UpX3XkeTTB2FvzZKWXqPY54Y6Rq4AQ5R8L";

fn seed(tag: u8) -> [u8; 48] {
    core::array::from_fn(|i| (i as u8).wrapping_mul(17) ^ tag)
}

fn recipient() -> ScriptBuf {
    ScriptBuf::from_hex("0014c692ecf13534982a9a2834565cbd37add8027140").unwrap()
}

fn fallback_wallet(pk: &PublicKey) -> Wallet {
    let external = shrincs::fallback_descriptor(format!("{TPRV}/86'/1'/0'/0/*"), pk);
    let internal = shrincs::fallback_descriptor(format!("{TPRV}/86'/1'/0'/1/*"), pk);
    get_funded_wallet(&external, &internal).0
}

fn build(wallet: &mut Wallet, size: Option<usize>, fee_rate: FeeRate) -> Psbt {
    let mut builder = wallet.build_tx();
    builder
        .add_recipient(recipient(), Amount::from_sat(20_000))
        .fee_rate(fee_rate);
    if let Some(size) = size {
        builder.shrincs_signature_size(size);
    }
    builder.finish().unwrap()
}

#[derive(Debug)]
struct StoreDown;

impl fmt::Display for StoreDown {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str("the state store is unavailable")
    }
}

/// A store which records every call made to it and can be told to fail its next reservation.
#[derive(Debug)]
struct RecordingStore {
    inner: MemoryStateStore,
    log: RefCell<Vec<String>>,
    fail_reserve: bool,
}

impl RecordingStore {
    fn new() -> Self {
        Self { inner: MemoryStateStore::new(), log: RefCell::new(Vec::new()), fail_reserve: false }
    }

    /// The signer exposes `store()` but no `store_mut()`, so a store whose reservation fails has
    /// to be built that way before the signer takes it.
    fn failing() -> Self {
        Self { fail_reserve: true, ..Self::new() }
    }
}

impl StateStore for RecordingStore {
    type Error = StoreDown;

    fn register(&mut self, key: &PublicKey) -> Result<(), Self::Error> {
        self.log.borrow_mut().push("register".into());
        self.inner.register(key).map_err(|_| StoreDown)
    }

    fn state(&self, key: &PublicKey) -> Result<Option<KeyState>, Self::Error> {
        // Logged too: a signer that reads the counter here instead of reserving it shows up in the
        // log, which is the only way the trait can see which of the two orders it is being used in.
        self.log.borrow_mut().push("state".into());
        self.inner.state(key).map_err(|_| StoreDown)
    }

    fn reserve(
        &mut self,
        key: &PublicKey,
        structure: Structure,
    ) -> Result<Option<u64>, Self::Error> {
        if self.fail_reserve {
            self.log.borrow_mut().push("reserve -> error".into());
            return Err(StoreDown);
        }
        let counter = self.inner.reserve(key, structure).map_err(|_| StoreDown)?;
        self.log.borrow_mut().push(format!("reserve -> {counter:?}"));
        Ok(counter)
    }

    fn mark_exhausted(&mut self, key: &PublicKey) -> Result<(), Self::Error> {
        self.log.borrow_mut().push("mark_exhausted".into());
        self.inner.mark_exhausted(key).map_err(|_| StoreDown)
    }
}

/// A store whose reservation fails: the signer must return that error and add no signature.
#[test]
fn a_store_that_cannot_reserve_stops_the_signature() {
    let secp = Secp256k1::new();
    let fee_rate = FeeRate::from_sat_per_vb(5).unwrap();
    let mut signer =
        ShrincsSigner::generate(&seed(3), Structure::unbalanced(8), RecordingStore::failing())
            .unwrap();
    let pk = signer.public_key();
    let mut wallet = fallback_wallet(&pk);
    let mut psbt = build(
        &mut wallet,
        Some(shrincs::STATEFUL_SIGNATURE_SIZE_MIN + 1),
        fee_rate,
    );

    let result = signer.sign_psbt(&mut psbt, &secp);
    let log = signer.store().unwrap().log.borrow().clone();
    match result {
        Err(SignError::State(StoreDown)) => {}
        other => panic!("expected the store error, got {other:?}"),
    }
    assert!(
        psbt.inputs[0].proprietary.is_empty(),
        "no signature may be added when the store cannot reserve"
    );
    assert_eq!(
        log,
        vec!["register".to_string(), "reserve -> error".to_string()],
        "the signer takes its counter from reserve and reads nothing else; a signer that read it \
         with state() in order to sign first leaves a \"state\" entry here"
    );
}

/// The counter in the signature is the counter the store handed out, and only one was taken.
#[test]
fn the_signature_uses_the_counter_the_store_handed_out() {
    let secp = Secp256k1::new();
    let fee_rate = FeeRate::from_sat_per_vb(5).unwrap();
    let mut signer =
        ShrincsSigner::generate(&seed(4), Structure::unbalanced(8), RecordingStore::new()).unwrap();
    let pk = signer.public_key();
    let mut wallet = fallback_wallet(&pk);
    let mut psbt = build(
        &mut wallet,
        Some(shrincs::STATEFUL_SIGNATURE_SIZE_MIN + 1),
        fee_rate,
    );

    let signed = signer.sign_psbt(&mut psbt, &secp).unwrap();
    let log = signer.store().unwrap().log.borrow().clone();
    assert_eq!(signed.len(), 1);
    assert_eq!(
        log,
        vec!["register".to_string(), "reserve -> Some(0)".to_string()],
        "the counter came from reserve, not from a read of state()"
    );
    // The leaf the reserved counter selects: unbalanced(8) at counter 0 is leaf 1 at height 254.
    assert_eq!(
        signed[0].kind,
        SignatureKind::Stateful {
            leaf_height: 254,
            leaf_index: 1
        },
        "the signature is the stateful one for the counter the store handed out"
    );
    assert_eq!(signer.store().unwrap().state(&pk).unwrap(), Some(KeyState::Next(1)));
}

/// A tree too large for the signer's own bound is refused, and no counter is spent on it.
#[test]
fn a_tree_too_large_spends_no_counter() {
    let secp = Secp256k1::new();
    let fee_rate = FeeRate::from_sat_per_vb(5).unwrap();
    let mut signer =
        ShrincsSigner::generate(&seed(5), Structure::unbalanced(8), RecordingStore::new())
            .unwrap()
            .with_max_leaves(1);
    let pk = signer.public_key();
    let mut wallet = fallback_wallet(&pk);
    let mut psbt = build(&mut wallet, Some(shrincs::MAX_SIGNATURE_SIZE + 1), fee_rate);

    let result = signer.sign_psbt(&mut psbt, &secp);
    let log = signer.store().unwrap().log.borrow().clone();
    match result {
        Err(SignError::Shrincs(e)) => assert_eq!(format!("{e:?}"), "TreeTooLarge"),
        other => panic!("expected TreeTooLarge, got {other:?}"),
    }
    assert_eq!(
        signer.store().unwrap().state(&pk).unwrap(),
        Some(KeyState::Next(0)),
        "the refusal must not spend a counter"
    );
    assert_eq!(
        log,
        vec!["register".to_string(), "state".to_string()],
        "the refusal reads the state and then stops, without reserving"
    );
}
