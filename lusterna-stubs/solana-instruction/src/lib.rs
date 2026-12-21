//! Stub of the `solana-instruction` crate, versions 2.1 to 2.3, in the
//! Charon build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-instruction`. The types are written out. The functions have no
//! body, and the Lean model gives them their meaning.
//!
//! # Items
//!
//! The stub has these items of `solana_instruction`:
//!
//! - `Instruction`
//! - `account_meta::AccountMeta` with `new` and `new_readonly`
//! - `error::InstructionError`
//!
//! # Changes
//!
//! These items differ from `solana_instruction` in more than their bodies:
//!
//! - `Instruction` and the re-export of `AccountMeta` exist without the
//!   feature `std`.
//! - The feature `syscalls` exists in every version, where the real crate
//!   has it from 2.3 on.

use solana_pubkey::Pubkey;

pub mod account_meta;
pub use account_meta::AccountMeta;
pub mod error;

#[derive(Debug, PartialEq, Eq, Clone)]
pub struct Instruction {
    pub program_id: Pubkey,
    pub accounts: Vec<AccountMeta>,
    pub data: Vec<u8>,
}
