use solana_program::{program_error::ProgramError, pubkey::Pubkey};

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
