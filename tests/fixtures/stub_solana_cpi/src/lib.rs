//! Fixture of `tests/stubbing.rs` for the `solana-cpi` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stub in place of `solana-cpi`, so
//! the Lean code builds only if `LusternaLib` defines every `solana_cpi` item
//! that this crate uses, with the type that Aeneas expects.
//!
//! Note: This needs to be kept in sync with the solana_cpi stub and the
//! corresponding Lean models in LusternaLib.

use solana_account_info::AccountInfo;
use solana_cpi::{
    invoke, invoke_signed, invoke_signed_unchecked, invoke_unchecked, set_return_data,
    MAX_RETURN_DATA,
};
use solana_instruction::Instruction;
use solana_program_error::ProgramResult;

pub fn call(instruction: &Instruction, accounts: &[AccountInfo]) -> ProgramResult {
    invoke(instruction, accounts)
}

pub fn call_unchecked(instruction: &Instruction, accounts: &[AccountInfo]) -> ProgramResult {
    invoke_unchecked(instruction, accounts)
}

pub fn call_signed(
    instruction: &Instruction,
    accounts: &[AccountInfo],
    seed: &[u8],
    bump: u8,
) -> ProgramResult {
    let bump = [bump];
    let seeds: &[&[u8]] = &[seed, &bump];
    invoke_signed(instruction, accounts, &[seeds])
}

pub fn call_signed_unchecked(
    instruction: &Instruction,
    accounts: &[AccountInfo],
    seed: &[u8],
    bump: u8,
) -> ProgramResult {
    let bump = [bump];
    let seeds: &[&[u8]] = &[seed, &bump];
    invoke_signed_unchecked(instruction, accounts, &[seeds])
}

pub fn return_data(data: &[u8]) {
    if data.len() <= MAX_RETURN_DATA {
        set_return_data(data);
    }
}
