use anchor_lang::prelude::*;

use crate::context::Initialize;

#[error_code]
pub enum GuardError {
    #[msg("the amount is zero")]
    AmountZero,
    Unauthorized,
}

#[error_code]
pub enum NumberedError {
    First = 10,
    Second,
    Third = 20,
}

/// The `Error` of each variant of `NumberedError`, with the codes 6010, 6011
/// and 6020.
pub fn numbered_errors() -> (Error, Error, Error) {
    (
        NumberedError::First.into(),
        NumberedError::Second.into(),
        NumberedError::Third.into(),
    )
}

/// Fails unless the amount is 1 and the first remaining account is this
/// program.
pub fn guard_handler(ctx: Context<Initialize>, amount: u64) -> Result<()> {
    require!(amount > 0, GuardError::AmountZero);
    require_eq!(amount, 1);
    let first = &ctx.remaining_accounts[0];
    require_keys_eq!(*first.key, crate::ID, GuardError::Unauthorized);
    if first.is_writable {
        return err!(GuardError::Unauthorized);
    }
    Ok(())
}

/// Converts both errors into `Error`, the first with an account name and
/// the second with a source location.
pub fn with_origins(ae: AnchorError, pe: ProgramErrorWithOrigin) -> (Error, Error) {
    let a = Error::from(ae).with_account_name("vault");
    let b = Error::from(pe).with_source(source!());
    (a, b)
}

/// Converts the error into a `ProgramError`.
pub fn program_error(error: Error) -> ProgramError {
    error.into()
}

/// Builds an `AnchorError` from its fields.
#[cfg(feature = "lusterna")]
pub fn anchor_error(
    error_name: &'static str,
    error_code_number: u32,
    error_msg: &'static str,
    error_origin: Option<ErrorOrigin>,
    compared_values: Option<ComparedValues>,
) -> AnchorError {
    AnchorError {
        error_name,
        error_code_number,
        error_msg,
        error_origin,
        compared_values,
    }
}

/// Builds a `ProgramErrorWithOrigin` from its fields.
pub fn program_error_with_origin(
    program_error: ProgramError,
    error_origin: Option<ErrorOrigin>,
    compared_values: Option<ComparedValues>,
) -> ProgramErrorWithOrigin {
    ProgramErrorWithOrigin {
        program_error,
        error_origin,
        compared_values,
    }
}

/// Builds a `Source` from its fields.
pub fn source(filename: &'static str, line: u32) -> Source {
    Source { filename, line }
}

/// Builds each variant of `Error`.
pub fn errors(ae: AnchorError, pe: ProgramErrorWithOrigin) -> (Error, Error) {
    (
        Error::AnchorError(Box::new(ae)),
        Error::ProgramError(Box::new(pe)),
    )
}

/// Builds each variant of `ErrorOrigin`.
#[cfg(feature = "lusterna")]
pub fn error_origins(source: Source, account_name: &'static str) -> (ErrorOrigin, ErrorOrigin) {
    (
        ErrorOrigin::Source(source),
        ErrorOrigin::AccountName(account_name),
    )
}

/// Builds each variant of `ComparedValues`.
#[cfg(feature = "lusterna")]
pub fn compared_values(
    values: [&'static str; 2],
    pubkeys: [Pubkey; 2],
) -> (ComparedValues, ComparedValues) {
    (
        ComparedValues::Values(values),
        ComparedValues::Pubkeys(pubkeys),
    )
}

/// Matches every variant of `Error`.
pub fn error_index(error: &Error) -> u32 {
    match error {
        Error::AnchorError(_) => 0,
        Error::ProgramError(_) => 1,
    }
}

/// Matches every variant of `ErrorOrigin`.
pub fn error_origin_index(origin: &ErrorOrigin) -> u32 {
    match origin {
        ErrorOrigin::Source(_) => 0,
        ErrorOrigin::AccountName(_) => 1,
    }
}

/// Matches every variant of `ComparedValues`.
pub fn compared_values_index(values: &ComparedValues) -> u32 {
    match values {
        ComparedValues::Values(_) => 0,
        ComparedValues::Pubkeys(_) => 1,
    }
}

/// Converts the number, with the `TryFromIntError` converted into an `Error`.
pub fn to_u32(n: u64) -> Result<u32> {
    Ok(u32::try_from(n)?)
}

/// Matches every variant of `ErrorCode`.
pub fn error_code_index(code: ErrorCode) -> u32 {
    match code {
        ErrorCode::InstructionMissing => 0,
        ErrorCode::InstructionFallbackNotFound => 1,
        ErrorCode::InstructionDidNotDeserialize => 2,
        ErrorCode::InstructionDidNotSerialize => 3,
        ErrorCode::IdlInstructionStub => 4,
        ErrorCode::IdlInstructionInvalidProgram => 5,
        ErrorCode::IdlAccountNotEmpty => 6,
        ErrorCode::EventInstructionStub => 7,
        ErrorCode::ConstraintMut => 8,
        ErrorCode::ConstraintHasOne => 9,
        ErrorCode::ConstraintSigner => 10,
        ErrorCode::ConstraintRaw => 11,
        ErrorCode::ConstraintOwner => 12,
        ErrorCode::ConstraintRentExempt => 13,
        ErrorCode::ConstraintSeeds => 14,
        ErrorCode::ConstraintExecutable => 15,
        ErrorCode::ConstraintState => 16,
        ErrorCode::ConstraintAssociated => 17,
        ErrorCode::ConstraintAssociatedInit => 18,
        ErrorCode::ConstraintClose => 19,
        ErrorCode::ConstraintAddress => 20,
        ErrorCode::ConstraintZero => 21,
        ErrorCode::ConstraintTokenMint => 22,
        ErrorCode::ConstraintTokenOwner => 23,
        ErrorCode::ConstraintMintMintAuthority => 24,
        ErrorCode::ConstraintMintFreezeAuthority => 25,
        ErrorCode::ConstraintMintDecimals => 26,
        ErrorCode::ConstraintSpace => 27,
        ErrorCode::ConstraintAccountIsNone => 28,
        ErrorCode::ConstraintTokenTokenProgram => 29,
        ErrorCode::ConstraintMintTokenProgram => 30,
        ErrorCode::ConstraintAssociatedTokenTokenProgram => 31,
        ErrorCode::ConstraintMintGroupPointerExtension => 32,
        ErrorCode::ConstraintMintGroupPointerExtensionAuthority => 33,
        ErrorCode::ConstraintMintGroupPointerExtensionGroupAddress => 34,
        ErrorCode::ConstraintMintGroupMemberPointerExtension => 35,
        ErrorCode::ConstraintMintGroupMemberPointerExtensionAuthority => 36,
        ErrorCode::ConstraintMintGroupMemberPointerExtensionMemberAddress => 37,
        ErrorCode::ConstraintMintMetadataPointerExtension => 38,
        ErrorCode::ConstraintMintMetadataPointerExtensionAuthority => 39,
        ErrorCode::ConstraintMintMetadataPointerExtensionMetadataAddress => 40,
        ErrorCode::ConstraintMintCloseAuthorityExtension => 41,
        ErrorCode::ConstraintMintCloseAuthorityExtensionAuthority => 42,
        ErrorCode::ConstraintMintPermanentDelegateExtension => 43,
        ErrorCode::ConstraintMintPermanentDelegateExtensionDelegate => 44,
        ErrorCode::ConstraintMintTransferHookExtension => 45,
        ErrorCode::ConstraintMintTransferHookExtensionAuthority => 46,
        ErrorCode::ConstraintMintTransferHookExtensionProgramId => 47,
        ErrorCode::RequireViolated => 48,
        ErrorCode::RequireEqViolated => 49,
        ErrorCode::RequireKeysEqViolated => 50,
        ErrorCode::RequireNeqViolated => 51,
        ErrorCode::RequireKeysNeqViolated => 52,
        ErrorCode::RequireGtViolated => 53,
        ErrorCode::RequireGteViolated => 54,
        ErrorCode::AccountDiscriminatorAlreadySet => 55,
        ErrorCode::AccountDiscriminatorNotFound => 56,
        ErrorCode::AccountDiscriminatorMismatch => 57,
        ErrorCode::AccountDidNotDeserialize => 58,
        ErrorCode::AccountDidNotSerialize => 59,
        ErrorCode::AccountNotEnoughKeys => 60,
        ErrorCode::AccountNotMutable => 61,
        ErrorCode::AccountOwnedByWrongProgram => 62,
        ErrorCode::InvalidProgramId => 63,
        ErrorCode::InvalidProgramExecutable => 64,
        ErrorCode::AccountNotSigner => 65,
        ErrorCode::AccountNotSystemOwned => 66,
        ErrorCode::AccountNotInitialized => 67,
        ErrorCode::AccountNotProgramData => 68,
        ErrorCode::AccountNotAssociatedTokenAccount => 69,
        ErrorCode::AccountSysvarMismatch => 70,
        ErrorCode::AccountReallocExceedsLimit => 71,
        ErrorCode::AccountDuplicateReallocs => 72,
        ErrorCode::DeclaredProgramIdMismatch => 73,
        ErrorCode::TryingToInitPayerAsProgramAccount => 74,
        ErrorCode::InvalidNumericConversion => 75,
        ErrorCode::Deprecated => 76,
    }
}
