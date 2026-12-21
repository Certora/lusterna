//! Fixture of `tests/stubbing.rs` for the `solana-instruction` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stubs in place of
//! `solana-instruction` and `solana-pubkey` and deletes the types of the
//! stubs from `Types.lean`, so the Lean code builds only if `LusternaLib`
//! defines every `solana_instruction` item that this crate uses, with the
//! type that Aeneas expects.
//!
//! The crate also checks that the types in `LusternaLib` match the types of
//! the stub. For that, it builds each struct that is in `transparent` of
//! `lusterna-stubs/stubs.toml` with a struct literal, and matches each enum
//! in it on all variants without a wildcard arm. A field or variant that
//! `LusternaLib` lacks, has in addition or has with another type then fails
//! the Lean build. A new type in `transparent` needs such a function here.
//!
//! `Cargo.toml` turns on the features `bincode` and `serde` of
//! `solana-instruction`, so the stub is built with `new_with_bincode` and
//! its `serde` impls. No function here uses them: the Lean code that Aeneas
//! writes for the traits of `serde` does not build.
//!
//! Note: This needs to be kept in sync with the solana_instruction stub and
//! the corresponding Lean models in LusternaLib.

pub mod account_meta;
pub mod error;

use solana_instruction::{AccountMeta, Instruction};
use solana_pubkey::Pubkey;

/// Builds an `Instruction` from a value for each field.
pub fn instruction(program_id: Pubkey, accounts: Vec<AccountMeta>, data: Vec<u8>) -> Instruction {
    Instruction {
        program_id,
        accounts,
        data,
    }
}

/// Reads every field of an `Instruction`.
pub fn fields(ix: &Instruction) -> (&Pubkey, usize, usize) {
    (&ix.program_id, ix.accounts.len(), ix.data.len())
}
