use solana_instruction::error::InstructionError;

/// Matches every variant of `InstructionError`.
pub fn variant_index(error: &InstructionError) -> u32 {
    match error {
        InstructionError::GenericError => 0,
        InstructionError::InvalidArgument => 1,
        InstructionError::InvalidInstructionData => 2,
        InstructionError::InvalidAccountData => 3,
        InstructionError::AccountDataTooSmall => 4,
        InstructionError::InsufficientFunds => 5,
        InstructionError::IncorrectProgramId => 6,
        InstructionError::MissingRequiredSignature => 7,
        InstructionError::AccountAlreadyInitialized => 8,
        InstructionError::UninitializedAccount => 9,
        InstructionError::UnbalancedInstruction => 10,
        InstructionError::ModifiedProgramId => 11,
        InstructionError::ExternalAccountLamportSpend => 12,
        InstructionError::ExternalAccountDataModified => 13,
        InstructionError::ReadonlyLamportChange => 14,
        InstructionError::ReadonlyDataModified => 15,
        InstructionError::DuplicateAccountIndex => 16,
        InstructionError::ExecutableModified => 17,
        InstructionError::RentEpochModified => 18,
        InstructionError::NotEnoughAccountKeys => 19,
        InstructionError::AccountDataSizeChanged => 20,
        InstructionError::AccountNotExecutable => 21,
        InstructionError::AccountBorrowFailed => 22,
        InstructionError::AccountBorrowOutstanding => 23,
        InstructionError::DuplicateAccountOutOfSync => 24,
        InstructionError::Custom(_) => 25,
        InstructionError::InvalidError => 26,
        InstructionError::ExecutableDataModified => 27,
        InstructionError::ExecutableLamportChange => 28,
        InstructionError::ExecutableAccountNotRentExempt => 29,
        InstructionError::UnsupportedProgramId => 30,
        InstructionError::CallDepth => 31,
        InstructionError::MissingAccount => 32,
        InstructionError::ReentrancyNotAllowed => 33,
        InstructionError::MaxSeedLengthExceeded => 34,
        InstructionError::InvalidSeeds => 35,
        InstructionError::InvalidRealloc => 36,
        InstructionError::ComputationalBudgetExceeded => 37,
        InstructionError::PrivilegeEscalation => 38,
        InstructionError::ProgramEnvironmentSetupFailure => 39,
        InstructionError::ProgramFailedToComplete => 40,
        InstructionError::ProgramFailedToCompile => 41,
        InstructionError::Immutable => 42,
        InstructionError::IncorrectAuthority => 43,
        InstructionError::BorshIoError(_) => 44,
        InstructionError::AccountNotRentExempt => 45,
        InstructionError::InvalidAccountOwner => 46,
        InstructionError::ArithmeticOverflow => 47,
        InstructionError::UnsupportedSysvar => 48,
        InstructionError::IllegalOwner => 49,
        InstructionError::MaxAccountsDataAllocationsExceeded => 50,
        InstructionError::MaxAccountsExceeded => 51,
        InstructionError::MaxInstructionTraceLengthExceeded => 52,
        InstructionError::BuiltinProgramsMustConsumeComputeUnits => 53,
    }
}

/// The error of a program that returned the custom code `code`.
pub fn custom(code: u32) -> InstructionError {
    InstructionError::Custom(code)
}

pub fn copy_error(error: &InstructionError) -> InstructionError {
    error.clone()
}

pub fn same_error(a: &InstructionError, b: &InstructionError) -> bool {
    a == b
}
