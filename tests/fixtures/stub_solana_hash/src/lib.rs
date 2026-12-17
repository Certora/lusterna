//! Fixture of `tests/stubbing.rs` for the `solana-hash` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of `solana-hash` and
//! deletes the types of the stub from `Types.lean`, so the Lean code builds
//! only if `LusternaLib` defines every `solana_hash` item that this crate
//! uses, with the type that Aeneas expects.
//!
//! The crate also checks that the types in `LusternaLib` match the types of
//! the stub. For that, it matches each enum that is in `transparent` of
//! `lusterna-stubs/stubs.toml` on all variants. A variant that `LusternaLib`
//! lacks or has in addition then fails the Lean build. A new type in
//! `transparent` needs such a function here.
//!
//! Note: This needs to be kept in sync with the solana_hash stub and the
//! corresponding Lean models in LusternaLib.

#![allow(deprecated)]

use solana_hash::{Hash, ParseHashError, HASH_BYTES, MAX_BASE58_LEN};
use std::str::FromStr;

pub fn hash_bytes() -> usize {
    HASH_BYTES
}

pub fn max_base58_len() -> usize {
    MAX_BASE58_LEN
}

pub fn from_slice(bytes: &[u8]) -> Hash {
    Hash::new(bytes)
}

pub fn from_array(bytes: [u8; 32]) -> Hash {
    Hash::new_from_array(bytes)
}

pub fn into_hash(bytes: [u8; 32]) -> Hash {
    Hash::from(bytes)
}

pub fn bytes(hash: Hash) -> [u8; 32] {
    hash.to_bytes()
}

/// `Hash::as_bytes` is in `solana_hash` from 3.0.0 on.
#[cfg(feature = "lusterna")]
pub fn first_byte(hash: &Hash) -> u8 {
    hash.as_bytes()[0]
}

pub fn as_slice(hash: &Hash) -> &[u8] {
    hash.as_ref()
}

pub fn parse(s: &str) -> Result<Hash, ParseHashError> {
    Hash::from_str(s)
}

pub fn clone_hash(hash: &Hash) -> Hash {
    hash.clone()
}

pub fn same_hash(a: &Hash, b: &Hash) -> bool {
    a == b
}

pub fn default_hash() -> Hash {
    Hash::default()
}

/// Matches every variant of `ParseHashError`.
pub fn parse_error_code(e: &ParseHashError) -> u8 {
    match e {
        ParseHashError::WrongSize => 0,
        ParseHashError::Invalid => 1,
    }
}

pub fn clone_parse_error(e: &ParseHashError) -> ParseHashError {
    e.clone()
}

pub fn same_parse_error(a: &ParseHashError, b: &ParseHashError) -> bool {
    a == b
}
