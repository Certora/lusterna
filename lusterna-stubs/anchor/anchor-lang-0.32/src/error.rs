use crate::solana_program::{program_error::ProgramError, pubkey::Pubkey};

/// The first code of a user `#[error_code]` enum.
pub const ERROR_CODE_OFFSET: u32 = 6000;

/// The error codes of `anchor_lang`, with the codes of the real crate.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ErrorCode {
    InstructionMissing = 100,
    InstructionFallbackNotFound,
    InstructionDidNotDeserialize,
    InstructionDidNotSerialize,
    IdlInstructionStub = 1000,
    IdlInstructionInvalidProgram,
    IdlAccountNotEmpty,
    EventInstructionStub = 1500,
    ConstraintMut = 2000,
    ConstraintHasOne,
    ConstraintSigner,
    ConstraintRaw,
    ConstraintOwner,
    ConstraintRentExempt,
    ConstraintSeeds,
    ConstraintExecutable,
    ConstraintState,
    ConstraintAssociated,
    ConstraintAssociatedInit,
    ConstraintClose,
    ConstraintAddress,
    ConstraintZero,
    ConstraintTokenMint,
    ConstraintTokenOwner,
    ConstraintMintMintAuthority,
    ConstraintMintFreezeAuthority,
    ConstraintMintDecimals,
    ConstraintSpace,
    ConstraintAccountIsNone,
    ConstraintTokenTokenProgram,
    ConstraintMintTokenProgram,
    ConstraintAssociatedTokenTokenProgram,
    ConstraintMintGroupPointerExtension,
    ConstraintMintGroupPointerExtensionAuthority,
    ConstraintMintGroupPointerExtensionGroupAddress,
    ConstraintMintGroupMemberPointerExtension,
    ConstraintMintGroupMemberPointerExtensionAuthority,
    ConstraintMintGroupMemberPointerExtensionMemberAddress,
    ConstraintMintMetadataPointerExtension,
    ConstraintMintMetadataPointerExtensionAuthority,
    ConstraintMintMetadataPointerExtensionMetadataAddress,
    ConstraintMintCloseAuthorityExtension,
    ConstraintMintCloseAuthorityExtensionAuthority,
    ConstraintMintPermanentDelegateExtension,
    ConstraintMintPermanentDelegateExtensionDelegate,
    ConstraintMintTransferHookExtension,
    ConstraintMintTransferHookExtensionAuthority,
    ConstraintMintTransferHookExtensionProgramId,
    RequireViolated = 2500,
    RequireEqViolated,
    RequireKeysEqViolated,
    RequireNeqViolated,
    RequireKeysNeqViolated,
    RequireGtViolated,
    RequireGteViolated,
    AccountDiscriminatorAlreadySet = 3000,
    AccountDiscriminatorNotFound,
    AccountDiscriminatorMismatch,
    AccountDidNotDeserialize,
    AccountDidNotSerialize,
    AccountNotEnoughKeys,
    AccountNotMutable,
    AccountOwnedByWrongProgram,
    InvalidProgramId,
    InvalidProgramExecutable,
    AccountNotSigner,
    AccountNotSystemOwned,
    AccountNotInitialized,
    AccountNotProgramData,
    AccountNotAssociatedTokenAccount,
    AccountSysvarMismatch,
    AccountReallocExceedsLimit,
    AccountDuplicateReallocs,
    DeclaredProgramIdMismatch = 4100,
    TryingToInitPayerAsProgramAccount = 4101,
    InvalidNumericConversion = 4102,
    Deprecated = 5000,
}

/// The Anchor error.
#[derive(Debug, PartialEq, Eq)]
pub enum Error {
    AnchorError(Box<AnchorError>),
    ProgramError(Box<ProgramErrorWithOrigin>),
}

#[derive(Debug, PartialEq, Eq, Clone)]
pub struct AnchorError {
    pub error_name: &'static str,
    pub error_code_number: u32,
    pub error_msg: &'static str,
    pub error_origin: Option<ErrorOrigin>,
    pub compared_values: Option<ComparedValues>,
}

#[derive(Debug, PartialEq, Eq, Clone)]
pub struct ProgramErrorWithOrigin {
    pub program_error: ProgramError,
    pub error_origin: Option<ErrorOrigin>,
    pub compared_values: Option<ComparedValues>,
}

#[derive(Debug, PartialEq, Eq, Clone)]
pub enum ErrorOrigin {
    Source(Source),
    AccountName(&'static str),
}

/// The source location of an error.
#[derive(Debug, PartialEq, Eq, Clone)]
pub struct Source {
    pub filename: &'static str,
    pub line: u32,
}

/// The values whose comparison failed.
#[derive(Debug, PartialEq, Eq, Clone)]
pub enum ComparedValues {
    Values([&'static str; 2]),
    Pubkeys([Pubkey; 2]),
}

impl From<AnchorError> for Error {
    fn from(_ae: AnchorError) -> Self {
        unimplemented!()
    }
}

impl From<ProgramError> for Error {
    fn from(_e: ProgramError) -> Self {
        unimplemented!()
    }
}

impl From<ProgramErrorWithOrigin> for Error {
    fn from(_pe: ProgramErrorWithOrigin) -> Self {
        unimplemented!()
    }
}

impl From<borsh::maybestd::io::Error> for Error {
    fn from(_error: borsh::maybestd::io::Error) -> Self {
        unimplemented!()
    }
}

impl From<std::num::TryFromIntError> for Error {
    fn from(_e: std::num::TryFromIntError) -> Self {
        unimplemented!()
    }
}

impl From<ErrorCode> for Error {
    fn from(_e: ErrorCode) -> Self {
        unimplemented!()
    }
}

impl From<ErrorCode> for u32 {
    fn from(_e: ErrorCode) -> u32 {
        unimplemented!()
    }
}

impl From<Error> for ProgramError {
    fn from(_e: Error) -> ProgramError {
        unimplemented!()
    }
}

impl From<ProgramError> for ProgramErrorWithOrigin {
    fn from(_program_error: ProgramError) -> Self {
        unimplemented!()
    }
}

impl Error {
    pub fn with_account_name(self, _account_name: impl Sized) -> Self {
        unimplemented!()
    }

    pub fn with_source(self, _source: Source) -> Self {
        unimplemented!()
    }

    pub fn with_pubkeys(self, _pubkeys: (Pubkey, Pubkey)) -> Self {
        unimplemented!()
    }

    pub fn with_values(self, _values: (impl Sized, impl Sized)) -> Self {
        unimplemented!()
    }
}
