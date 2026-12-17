//! Stub of the `solana-native-token` crate, versions 2.1 to 3, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-native-token`. The functions have no body, and the Lean model
//! gives them their meaning.
//!
//! # Items
//!
//! The stub has these items of `solana_native_token`:
//!
//! - `LAMPORTS_PER_SOL`
//! - `lamports_to_sol` and `sol_to_lamports`
//! - `sol_str_to_lamports`
//! - `Sol` with `Display` and `Debug`
//!
//! # Changes
//!
//! These items differ from `solana_native_token` in more than their bodies:
//!
//! - `lamports_to_sol`, `sol_to_lamports` and `sol_str_to_lamports` exist in
//!   every version, where the real crate has the first two up to 2.3 and the
//!   third from 2.3.0 on.
//! - `lamports_to_sol` and `sol_to_lamports` are not deprecated, where the
//!   real crate deprecates them in 2.3.

use std::fmt::{Debug, Display, Formatter, Result};

pub const LAMPORTS_PER_SOL: u64 = 1_000_000_000;

pub fn lamports_to_sol(_lamports: u64) -> f64 {
    unimplemented!()
}

pub fn sol_to_lamports(_sol: f64) -> u64 {
    unimplemented!()
}

pub fn sol_str_to_lamports(_sol_str: &str) -> Option<u64> {
    unimplemented!()
}

pub struct Sol(pub u64);

impl Display for Sol {
    fn fmt(&self, _f: &mut Formatter) -> Result {
        unimplemented!()
    }
}

impl Debug for Sol {
    fn fmt(&self, _f: &mut Formatter) -> Result {
        unimplemented!()
    }
}
