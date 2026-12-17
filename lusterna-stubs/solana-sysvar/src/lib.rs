//! Stub of the `solana-sysvar` crate, versions 2.2 to 2.3, in the Charon
//! build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-sysvar`. The functions have no body, and the Lean model gives
//! them their meaning.
//!
//! # Items
//!
//! The stub has these items of `solana_sysvar`:
//!
//! - `Sysvar`, implemented for `Clock` and `Rent`
//! - `clock::Clock`
//! - `rent::Rent`
//!
//! # Changes
//!
//! These items differ from `solana_sysvar` in more than their bodies:
//!
//! - `Sysvar` has no supertraits and no methods other than `get`, and `get`
//!   has no default.
//! - `Sysvar` and its impls exist without the feature `bincode`.

use solana_program_error::ProgramError;

pub mod clock;
pub mod rent;

pub trait Sysvar: Sized {
    fn get() -> Result<Self, ProgramError>;
}
