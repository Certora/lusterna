//! Stub of the `solana-sha256-hasher` crate, versions 2.1 to 3.0, in the
//! Charon build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-sha256-hasher`. The functions have no body, and the Lean model
//! gives them their meaning.
//!
//! # Items
//!
//! The stub has these items of `solana_sha256_hasher`:
//!
//! - `hashv`, `hash` and `extend_and_hash`
//! - `Hasher` with `hash`, `hashv`, `result`, `Clone` and `Default`
//!
//! # Changes
//!
//! These items differ from `solana_sha256_hasher` in more than their bodies:
//!
//! - `extend_and_hash` exists in every version and is not deprecated, where
//!   the real crate deprecates it in 2.3 and does not have it from 3.0.0 on.
//! - `Hasher` exists without the feature `sha2`, which the real crate needs
//!   for it from 3.0.0 on.

use solana_hash::Hash;

#[derive(Clone, Default)]
pub struct Hasher(());

impl Hasher {
    pub fn hash(&mut self, _val: &[u8]) {
        unimplemented!()
    }
    pub fn hashv(&mut self, _vals: &[&[u8]]) {
        unimplemented!()
    }
    pub fn result(self) -> Hash {
        unimplemented!()
    }
}

pub fn hashv(_vals: &[&[u8]]) -> Hash {
    unimplemented!()
}

pub fn hash(_val: &[u8]) -> Hash {
    unimplemented!()
}

pub fn extend_and_hash(_id: &Hash, _val: &[u8]) -> Hash {
    unimplemented!()
}
