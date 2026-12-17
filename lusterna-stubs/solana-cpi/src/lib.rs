//! Stub of the `solana-cpi` crate, versions 2.1 to 2.2, in the Charon build
//! of a target crate.
//!
//! Charon builds the target crate with this crate in place of `solana-cpi`.
//! The functions have no body, and the Lean model gives them their meaning.
//!
//! # Items
//!
//! The stub has these items of `solana_cpi`:
//!
//! - `invoke`, `invoke_unchecked`, `invoke_signed` and
//!   `invoke_signed_unchecked`
//! - `MAX_RETURN_DATA`, `set_return_data` and `get_return_data`
//!
//! # Changes
//!
//! No item differs from `solana_cpi` in more than its body.

use {
    solana_account_info::AccountInfo, solana_instruction::Instruction,
    solana_program_error::ProgramResult, solana_pubkey::Pubkey,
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

pub const MAX_RETURN_DATA: usize = 1024;

pub fn set_return_data(_data: &[u8]) {
    unimplemented!()
}

pub fn get_return_data() -> Option<(Pubkey, Vec<u8>)> {
    unimplemented!()
}
