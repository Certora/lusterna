use solana_program::{program_error::ProgramError, pubkey::Pubkey};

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
    fn from(ae: AnchorError) -> Self {
        Error::AnchorError(Box::new(ae))
    }
}

impl From<ProgramError> for Error {
    fn from(e: ProgramError) -> Self {
        Error::ProgramError(Box::new(e.into()))
    }
}

impl From<ProgramErrorWithOrigin> for Error {
    fn from(pe: ProgramErrorWithOrigin) -> Self {
        Error::ProgramError(Box::new(pe))
    }
}

impl From<ErrorCode> for Error {
    fn from(e: ErrorCode) -> Self {
        Error::AnchorError(Box::new(AnchorError {
            error_name: "",
            error_code_number: e.into(),
            error_msg: "",
            error_origin: None,
            compared_values: None,
        }))
    }
}

impl From<ErrorCode> for u32 {
    fn from(e: ErrorCode) -> u32 {
        e as u32
    }
}

impl From<ProgramError> for ProgramErrorWithOrigin {
    fn from(program_error: ProgramError) -> Self {
        ProgramErrorWithOrigin {
            program_error,
            error_origin: None,
            compared_values: None,
        }
    }
}

impl Error {
    pub fn with_account_name(mut self, _account_name: impl Sized) -> Self {
        let origin = Some(ErrorOrigin::AccountName(""));
        match &mut self {
            Error::AnchorError(ae) => ae.error_origin = origin,
            Error::ProgramError(pe) => pe.error_origin = origin,
        }
        self
    }

    pub fn with_source(mut self, source: Source) -> Self {
        let origin = Some(ErrorOrigin::Source(source));
        match &mut self {
            Error::AnchorError(ae) => ae.error_origin = origin,
            Error::ProgramError(pe) => pe.error_origin = origin,
        }
        self
    }

    pub fn with_pubkeys(mut self, pubkeys: (Pubkey, Pubkey)) -> Self {
        let values = Some(ComparedValues::Pubkeys([pubkeys.0, pubkeys.1]));
        match &mut self {
            Error::AnchorError(ae) => ae.compared_values = values,
            Error::ProgramError(pe) => pe.compared_values = values,
        }
        self
    }

    pub fn with_values(mut self, _values: (impl Sized, impl Sized)) -> Self {
        let values = Some(ComparedValues::Values(["", ""]));
        match &mut self {
            Error::AnchorError(ae) => ae.compared_values = values,
            Error::ProgramError(pe) => pe.compared_values = values,
        }
        self
    }
}
