//! Fixture of `tests/stubbing.rs` for the `solana-program-error` stub in
//! `lusterna-stubs`.
//!
//! The test runs translate setup on this crate, runs `lusterna/extract.sh`
//! and builds the Lean code.  This is the exact same workflow Lusterna uses in
//! a run, but without spawning any agent.
//!
//! `extract.sh` builds the crate with the stubs in place of
//! `solana-program-error` and `solana-pubkey` and deletes the types of the
//! stubs from `Types.lean`, so the Lean code builds only if `LusternaLib`
//! defines every `solana_program_error` item that this crate uses, with the
//! type that Aeneas expects.
//!
//! The crate also checks that the types in `LusternaLib` match the types of
//! the stub. For that, it matches each enum that is in `transparent` of
//! `lusterna-stubs/stubs.toml` on all variants without a wildcard arm. A
//! variant that `LusternaLib` lacks, has in addition or has with another type
//! then fails the Lean build. A new type in `transparent` needs such a
//! function here.
//!
//! Note: This needs to be kept in sync with the solana_program_error stub and
//! the corresponding Lean models in LusternaLib.

use solana_program_error::{ProgramError, ProgramResult};
use solana_pubkey::Pubkey;

pub fn custom_code(error: &ProgramError) -> Option<u32> {
    match error {
        ProgramError::Custom(code) => Some(*code),
        _ => None,
    }
}

/// Matches every variant of `ProgramError`.
pub fn variant_index(error: &ProgramError) -> u32 {
    match error {
        ProgramError::Custom(_) => 0,
        ProgramError::InvalidArgument => 1,
        ProgramError::InvalidInstructionData => 2,
        ProgramError::InvalidAccountData => 3,
        ProgramError::AccountDataTooSmall => 4,
        ProgramError::InsufficientFunds => 5,
        ProgramError::IncorrectProgramId => 6,
        ProgramError::MissingRequiredSignature => 7,
        ProgramError::AccountAlreadyInitialized => 8,
        ProgramError::UninitializedAccount => 9,
        ProgramError::NotEnoughAccountKeys => 10,
        ProgramError::AccountBorrowFailed => 11,
        ProgramError::MaxSeedLengthExceeded => 12,
        ProgramError::InvalidSeeds => 13,
        ProgramError::BorshIoError(_) => 14,
        ProgramError::AccountNotRentExempt => 15,
        ProgramError::UnsupportedSysvar => 16,
        ProgramError::IllegalOwner => 17,
        ProgramError::MaxAccountsDataAllocationsExceeded => 18,
        ProgramError::InvalidRealloc => 19,
        ProgramError::MaxInstructionTraceLengthExceeded => 20,
        ProgramError::BuiltinProgramsMustConsumeComputeUnits => 21,
        ProgramError::InvalidAccountOwner => 22,
        ProgramError::ArithmeticOverflow => 23,
        ProgramError::Immutable => 24,
        ProgramError::IncorrectAuthority => 25,
    }
}

/// The `?` converts the `PubkeyError` into a `ProgramError`.
pub fn vault_address_with_bump(
    owner: &Pubkey,
    bump: u8,
    program_id: &Pubkey,
) -> Result<Pubkey, ProgramError> {
    Ok(Pubkey::create_program_address(
        &[b"vault", owner.as_ref(), &[bump]],
        program_id,
    )?)
}

pub fn is_insufficient_funds(error: &ProgramError) -> bool {
    *error == ProgramError::InsufficientFunds
}

pub fn copy_error(error: &ProgramError) -> ProgramError {
    error.clone()
}

pub fn require_funds(lamports: u64, amount: u64) -> ProgramResult {
    if lamports < amount {
        return Err(ProgramError::InsufficientFunds);
    }
    Ok(())
}
