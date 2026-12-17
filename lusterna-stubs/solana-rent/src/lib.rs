//! Stub of the `solana-rent` crate, versions 2.1 to 3.1, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-rent`. The functions have no body, and the Lean model gives them
//! their meaning.
//!
//! # Items
//!
//! The stub has these items of `solana_rent`:
//!
//! - `Rent` with `minimum_balance`, `Clone`, `Debug`, `Default` and
//!   `PartialEq`
//!
//! # Changes
//!
//! These items differ from `solana_rent` in more than their bodies:
//!
//! - `Rent` has no public fields.
//! - The feature `sysvar` exists in every version, where the real crate has
//!   it from 2.1.1 on.

#[derive(PartialEq, Clone, Debug)]
pub struct Rent(());

impl Default for Rent {
    fn default() -> Self {
        unimplemented!()
    }
}

impl Rent {
    pub fn minimum_balance(&self, _data_len: usize) -> u64 {
        unimplemented!()
    }
}
