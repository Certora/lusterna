//! Stub of the `solana-hash` crate, versions 2.1 to 3.0, in the Charon build
//! of a target crate.
//!
//! Charon builds the target crate with this crate in place of `solana-hash`.
//! The types are written out. The functions have no body, and the Lean model
//! gives them their meaning. The exceptions are `Hash::new_from_array`,
//! `Hash::to_bytes` and `Hash::as_bytes`, which rustc runs in the constants
//! that call them.
//!
//! # Items
//!
//! The stub has these items of `solana_hash`:
//!
//! - `HASH_BYTES` and `MAX_BASE58_LEN`
//! - `Hash` with `new`, `new_from_array`, `new_unique`, `to_bytes`,
//!   `as_bytes`, `From<[u8; 32]>`, `FromStr`, `AsRef<[u8]>`, `Debug` and
//!   `Display`
//! - `ParseHashError` with `Display`
//!
//! # Changes
//!
//! These items differ from `solana_hash` in more than their bodies:
//!
//! - `Hash::new` and `Hash::as_bytes` exist in every version, where the real
//!   crate has `new` up to 2.3 and `as_bytes` from 3.0.0 on.
//! - `Hash::new` is not deprecated, where the real crate deprecates it from
//!   2.2.0 on.
//! - `Hash` does not implement `solana_sanitize::Sanitize`. A program that
//!   calls `sanitize` on a `Hash` does not compile against the stub.

use std::fmt;

pub const HASH_BYTES: usize = 32;
pub const MAX_BASE58_LEN: usize = 44;

#[derive(Clone, Copy, Default, Eq, PartialEq, Ord, PartialOrd, Hash)]
pub struct Hash(pub(crate) [u8; HASH_BYTES]);

impl From<[u8; HASH_BYTES]> for Hash {
    fn from(_from: [u8; 32]) -> Self {
        unimplemented!()
    }
}

impl AsRef<[u8]> for Hash {
    fn as_ref(&self) -> &[u8] {
        unimplemented!()
    }
}

impl fmt::Debug for Hash {
    fn fmt(&self, _f: &mut fmt::Formatter) -> fmt::Result {
        unimplemented!()
    }
}

impl fmt::Display for Hash {
    fn fmt(&self, _f: &mut fmt::Formatter) -> fmt::Result {
        unimplemented!()
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ParseHashError {
    WrongSize,
    Invalid,
}

impl std::error::Error for ParseHashError {}

impl fmt::Display for ParseHashError {
    fn fmt(&self, _f: &mut fmt::Formatter) -> fmt::Result {
        unimplemented!()
    }
}

impl std::str::FromStr for Hash {
    type Err = ParseHashError;
    fn from_str(_s: &str) -> Result<Self, Self::Err> {
        unimplemented!()
    }
}

impl Hash {
    pub fn new(_hash_slice: &[u8]) -> Self {
        unimplemented!()
    }

    pub const fn new_from_array(hash_array: [u8; HASH_BYTES]) -> Self {
        Self(hash_array)
    }

    pub fn new_unique() -> Self {
        unimplemented!()
    }

    pub const fn to_bytes(self) -> [u8; HASH_BYTES] {
        self.0
    }

    pub const fn as_bytes(&self) -> &[u8; HASH_BYTES] {
        &self.0
    }
}
