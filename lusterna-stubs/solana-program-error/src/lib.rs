//! Stub of the `solana-program-error` crate, versions 2.1 to 2.2, in the
//! Charon build of a target crate.
//!
//! Charon builds the target crate with this crate in place of
//! `solana-program-error`. The types are written out. The functions have no
//! body, and the Lean model gives them their meaning.
//!
//! # Items
//!
//! The stub has these items of `solana_program_error`:
//!
//! - `ProgramError` with `From<PubkeyError>`
//! - `ProgramResult`
//!
//! # Changes
//!
//! No item differs from `solana_program_error` in more than its body.

use solana_pubkey::PubkeyError;

pub type ProgramResult = std::result::Result<(), ProgramError>;

#[derive(Clone, Debug, Eq, PartialEq)]
pub enum ProgramError {
    Custom(u32),
    InvalidArgument,
    InvalidInstructionData,
    InvalidAccountData,
    AccountDataTooSmall,
    InsufficientFunds,
    IncorrectProgramId,
    MissingRequiredSignature,
    AccountAlreadyInitialized,
    UninitializedAccount,
    NotEnoughAccountKeys,
    AccountBorrowFailed,
    MaxSeedLengthExceeded,
    InvalidSeeds,
    BorshIoError(String),
    AccountNotRentExempt,
    UnsupportedSysvar,
    IllegalOwner,
    MaxAccountsDataAllocationsExceeded,
    InvalidRealloc,
    MaxInstructionTraceLengthExceeded,
    BuiltinProgramsMustConsumeComputeUnits,
    InvalidAccountOwner,
    ArithmeticOverflow,
    Immutable,
    IncorrectAuthority,
}

impl From<PubkeyError> for ProgramError {
    fn from(_error: PubkeyError) -> Self {
        unimplemented!()
    }
}
