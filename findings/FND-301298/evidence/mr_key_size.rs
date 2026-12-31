//! Does `MrKey::from_bytes` return `None`, as its documentation says, for a key whose type
//! byte announces a hybrid key but whose length is too short for the fields that type names?
//!
//! The PQC leaf version splits a `0x03` key at byte 48 and a `0x07` key at byte 48 and again
//! at byte 66 of the rest, so the lengths that reach a split past the end of the data are
//! 1..=48 bytes for `0x03` and 1..=114 bytes for `0x07`.
//!
//! The last test isolates the second split of the 0x07 arm. The script tests put the same
//! keys in a leaf script. `MrLeaf::parse_script` decodes with
//! `instructions_minimal`, which refuses a one-byte push of 0x03 or 0x07 as non-minimal
//! before any key is parsed, so that test starts at two bytes.

use miniscript::bitcoin::ScriptBuf;
use miniscript::descriptor::mr::{
    MrKey, MrLeaf, MrLeafVersion, P2MR_KEY_TYPE_HYBRID, P2MR_KEY_TYPE_HYBRID_SECP256K1,
};

/// The longest key of each hybrid type that is still short for the fields its type names.
const SHORT_LIMIT: [(u8, usize); 2] = [
    (P2MR_KEY_TYPE_HYBRID, 48),             // 1 + 48 + 66 is the only valid length
    (P2MR_KEY_TYPE_HYBRID_SECP256K1, 114),  // 1 + 48 + 66 + 32 is the only valid length
];

/// A key of `total` bytes whose first byte is the type byte `ty`.
fn short_key(ty: u8, total: usize) -> Vec<u8> {
    let mut bytes = vec![0u8; total];
    bytes[0] = ty;
    bytes
}

/// `<minimal push of `key`> OP_CHECKSIG`.
fn leaf_script(key: &[u8]) -> ScriptBuf {
    let mut bytes = Vec::with_capacity(key.len() + 3);
    if key.len() <= 75 {
        bytes.push(key.len() as u8);
    } else {
        bytes.push(0x4c); // OP_PUSHDATA1
        bytes.push(key.len() as u8);
    }
    bytes.extend_from_slice(key);
    bytes.push(0xac); // OP_CHECKSIG
    ScriptBuf::from_bytes(bytes)
}

#[test]
fn from_bytes_rejects_a_hybrid_key_too_short_for_its_fields() {
    for &(ty, limit) in SHORT_LIMIT.iter() {
        for total in 1..=limit {
            let key = short_key(ty, total);
            assert!(
                MrKey::from_bytes(&key, MrLeafVersion::Pqc).is_none(),
                "from_bytes accepted or failed on a {total}-byte key of type {ty:#04x}",
            );
        }
    }
}

#[test]
fn parse_script_rejects_a_leaf_script_pushing_a_short_hybrid_key() {
    for &(ty, limit) in SHORT_LIMIT.iter() {
        for total in 2..=limit {
            let key = short_key(ty, total);
            assert!(
                MrLeaf::parse_script(&leaf_script(&key), MrLeafVersion::Pqc).is_none(),
                "parse_script accepted or failed on a leaf script pushing a {total}-byte key of type {ty:#04x}",
            );
        }
    }
}

/// The `0x07` arm splits twice. A key of 49 to 114 bytes passes the split at byte 48 and is
/// short for the one at byte 66 of the rest, so this test reaches the second split where the
/// two above stop at the first.
#[test]
fn from_bytes_rejects_a_0x07_key_short_for_its_second_field() {
    for total in 49..=114 {
        let key = short_key(P2MR_KEY_TYPE_HYBRID_SECP256K1, total);
        assert!(
            MrKey::from_bytes(&key, MrLeafVersion::Pqc).is_none(),
            "from_bytes accepted or failed on a {total}-byte key of type 0x07",
        );
        assert!(
            MrLeaf::parse_script(&leaf_script(&key), MrLeafVersion::Pqc).is_none(),
            "parse_script accepted or failed on a leaf script pushing a {total}-byte key of type 0x07",
        );
    }
}
