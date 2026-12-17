//! Fixture of `tests/stubbing.rs` for the `solana-system-interface` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of
//! `solana-system-interface`, so the Lean code builds only if `LusternaLib`
//! defines every `solana_system_interface` item that this crate uses, with
//! the type that Aeneas expects.
//!
//! Note: This needs to be kept in sync with the solana_system_interface stub
//! and the corresponding Lean models in LusternaLib.

pub mod instruction;

use solana_pubkey::Pubkey;
use solana_system_interface::{
    program, MAX_PERMITTED_ACCOUNTS_DATA_ALLOCATIONS_PER_TRANSACTION, MAX_PERMITTED_DATA_LENGTH,
};

pub fn max_data_length() -> u64 {
    MAX_PERMITTED_DATA_LENGTH
}

pub fn max_allocations() -> i64 {
    MAX_PERMITTED_ACCOUNTS_DATA_ALLOCATIONS_PER_TRANSACTION
}

pub fn is_system_program(key: &Pubkey) -> bool {
    program::check_id(key)
}

pub fn system_program_id() -> Pubkey {
    program::id()
}

pub fn system_program_key() -> Pubkey {
    program::ID
}
