//! Stub of the `solana-invoke` crate, version 0.4.0, in the Charon build of a
//! target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-invoke`. The functions have no body, and the Lean model gives them
//! their meaning.
//!
//! # Items
//!
//! The stub has these items of `solana_invoke`:
//!
//! - `invoke`, `invoke_unchecked`, `invoke_signed` and
//!   `invoke_signed_unchecked`
//!
//! # Changes
//!
//! No item differs from `solana_invoke` in more than its body.

use {
    solana_account_info::AccountInfo, solana_instruction::Instruction,
    solana_program_entrypoint::ProgramResult,
};

pub fn invoke(_instruction: &Instruction, _account_infos: &[AccountInfo]) -> ProgramResult {
    unimplemented!()
}

pub fn invoke_unchecked(
    _instruction: &Instruction,
    _account_infos: &[AccountInfo],
) -> ProgramResult {
    unimplemented!()
}

pub fn invoke_signed(
    _instruction: &Instruction,
    _account_infos: &[AccountInfo],
    _signers_seeds: &[&[&[u8]]],
) -> ProgramResult {
    unimplemented!()
}

pub fn invoke_signed_unchecked(
    _instruction: &Instruction,
    _account_infos: &[AccountInfo],
    _signers_seeds: &[&[&[u8]]],
) -> ProgramResult {
    unimplemented!()
}
