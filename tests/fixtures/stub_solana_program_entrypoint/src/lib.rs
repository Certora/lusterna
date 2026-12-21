//! Fixture of `tests/stubbing.rs` for the `solana-program-entrypoint` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stubs in place of
//! `solana-program-entrypoint`, `solana-account-info`, `solana-program-error`
//! and `solana-pubkey`, so the Lean code builds only if a program with
//! `entrypoint!` translates with no `solana_program_entrypoint` item in it.
//!
//! Note: This needs to be kept in sync with the solana_program_entrypoint
//! stub.

use solana_account_info::AccountInfo;
use solana_program_entrypoint::{entrypoint, ProgramResult, HEAP_LENGTH, HEAP_START_ADDRESS};
use solana_program_error::ProgramError;
use solana_pubkey::Pubkey;

entrypoint!(process_instruction);

pub fn process_instruction(
    _program_id: &Pubkey,
    _accounts: &[AccountInfo],
    instruction_data: &[u8],
) -> ProgramResult {
    require(instruction_data.len() == 1)
}

/// The first address after the default heap.
pub fn heap_end() -> u64 {
    HEAP_START_ADDRESS + HEAP_LENGTH as u64
}

pub fn require(condition: bool) -> ProgramResult {
    if condition {
        Ok(())
    } else {
        Err(ProgramError::InvalidArgument)
    }
}
