//! Fixture of `tests/stubbing.rs` for the `solana-sha256-hasher` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of
//! `solana-sha256-hasher`, so the Lean code builds only if `LusternaLib`
//! defines every `solana_sha256_hasher` item that this crate uses, with the
//! type that Aeneas expects.
//!
//! Note: This needs to be kept in sync with the solana_sha256_hasher stub and
//! the corresponding Lean models in LusternaLib.

#![allow(deprecated)]

use solana_hash::Hash;
use solana_sha256_hasher::{extend_and_hash, hash, hashv, Hasher};

pub fn hash_one(val: &[u8]) -> Hash {
    hash(val)
}

pub fn hash_two(a: &[u8], b: &[u8]) -> Hash {
    hashv(&[a, b])
}

pub fn extend(id: &Hash, val: &[u8]) -> Hash {
    extend_and_hash(id, val)
}

pub fn hasher_one(val: &[u8]) -> Hash {
    let mut hasher = Hasher::default();
    hasher.hash(val);
    hasher.result()
}

pub fn hasher_two(a: &[u8], b: &[u8]) -> Hash {
    let mut hasher = Hasher::default();
    hasher.hashv(&[a, b]);
    hasher.result()
}

pub fn clone_hasher(hasher: &Hasher) -> Hasher {
    hasher.clone()
}
