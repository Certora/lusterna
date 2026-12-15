module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.ProgramError

/-!
# `anchor_lang::error`

The error types of the `anchor-lang` stub of `lusterna-stubs`, with the names,
the fields and the constructors Aeneas gives them, and their `From` impls and
the `with_*` methods of `Error`.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

/-- `anchor_lang::error::ERROR_CODE_OFFSET`. -/
def anchor_lang.error.ERROR_CODE_OFFSET : Result Std.U32 := .ok 6000#u32

@[step] theorem anchor_lang.error.ERROR_CODE_OFFSET_spec :
    anchor_lang.error.ERROR_CODE_OFFSET ⦃ r => r = 6000#u32 ⦄ := by
  simp [anchor_lang.error.ERROR_CODE_OFFSET]

/-- `anchor_lang::error::ErrorCode`. -/
@[discriminant isize [100,101,102,103,1000,1001,1002,1500,2000,2001,2002,2003,2004,2005,2006,2007,2008,2009,2010,2011,2012,2013,2014,2015,2016,2017,2018,2019,2020,2021,2022,2023,2500,2501,2502,2503,2504,2505,2506,3000,3001,3002,3003,3004,3005,3006,3007,3008,3009,3010,3011,3012,3013,3014,3015,3016,3017,4100,4101,5000]]
inductive anchor_lang.error.ErrorCode where
| InstructionMissing : anchor_lang.error.ErrorCode
| InstructionFallbackNotFound : anchor_lang.error.ErrorCode
| InstructionDidNotDeserialize : anchor_lang.error.ErrorCode
| InstructionDidNotSerialize : anchor_lang.error.ErrorCode
| IdlInstructionStub : anchor_lang.error.ErrorCode
| IdlInstructionInvalidProgram : anchor_lang.error.ErrorCode
| IdlAccountNotEmpty : anchor_lang.error.ErrorCode
| EventInstructionStub : anchor_lang.error.ErrorCode
| ConstraintMut : anchor_lang.error.ErrorCode
| ConstraintHasOne : anchor_lang.error.ErrorCode
| ConstraintSigner : anchor_lang.error.ErrorCode
| ConstraintRaw : anchor_lang.error.ErrorCode
| ConstraintOwner : anchor_lang.error.ErrorCode
| ConstraintRentExempt : anchor_lang.error.ErrorCode
| ConstraintSeeds : anchor_lang.error.ErrorCode
| ConstraintExecutable : anchor_lang.error.ErrorCode
| ConstraintState : anchor_lang.error.ErrorCode
| ConstraintAssociated : anchor_lang.error.ErrorCode
| ConstraintAssociatedInit : anchor_lang.error.ErrorCode
| ConstraintClose : anchor_lang.error.ErrorCode
| ConstraintAddress : anchor_lang.error.ErrorCode
| ConstraintZero : anchor_lang.error.ErrorCode
| ConstraintTokenMint : anchor_lang.error.ErrorCode
| ConstraintTokenOwner : anchor_lang.error.ErrorCode
| ConstraintMintMintAuthority : anchor_lang.error.ErrorCode
| ConstraintMintFreezeAuthority : anchor_lang.error.ErrorCode
| ConstraintMintDecimals : anchor_lang.error.ErrorCode
| ConstraintSpace : anchor_lang.error.ErrorCode
| ConstraintAccountIsNone : anchor_lang.error.ErrorCode
| ConstraintTokenTokenProgram : anchor_lang.error.ErrorCode
| ConstraintMintTokenProgram : anchor_lang.error.ErrorCode
| ConstraintAssociatedTokenTokenProgram : anchor_lang.error.ErrorCode
| RequireViolated : anchor_lang.error.ErrorCode
| RequireEqViolated : anchor_lang.error.ErrorCode
| RequireKeysEqViolated : anchor_lang.error.ErrorCode
| RequireNeqViolated : anchor_lang.error.ErrorCode
| RequireKeysNeqViolated : anchor_lang.error.ErrorCode
| RequireGtViolated : anchor_lang.error.ErrorCode
| RequireGteViolated : anchor_lang.error.ErrorCode
| AccountDiscriminatorAlreadySet : anchor_lang.error.ErrorCode
| AccountDiscriminatorNotFound : anchor_lang.error.ErrorCode
| AccountDiscriminatorMismatch : anchor_lang.error.ErrorCode
| AccountDidNotDeserialize : anchor_lang.error.ErrorCode
| AccountDidNotSerialize : anchor_lang.error.ErrorCode
| AccountNotEnoughKeys : anchor_lang.error.ErrorCode
| AccountNotMutable : anchor_lang.error.ErrorCode
| AccountOwnedByWrongProgram : anchor_lang.error.ErrorCode
| InvalidProgramId : anchor_lang.error.ErrorCode
| InvalidProgramExecutable : anchor_lang.error.ErrorCode
| AccountNotSigner : anchor_lang.error.ErrorCode
| AccountNotSystemOwned : anchor_lang.error.ErrorCode
| AccountNotInitialized : anchor_lang.error.ErrorCode
| AccountNotProgramData : anchor_lang.error.ErrorCode
| AccountNotAssociatedTokenAccount : anchor_lang.error.ErrorCode
| AccountSysvarMismatch : anchor_lang.error.ErrorCode
| AccountReallocExceedsLimit : anchor_lang.error.ErrorCode
| AccountDuplicateReallocs : anchor_lang.error.ErrorCode
| DeclaredProgramIdMismatch : anchor_lang.error.ErrorCode
| TryingToInitPayerAsProgramAccount : anchor_lang.error.ErrorCode
| Deprecated : anchor_lang.error.ErrorCode

/-- `anchor_lang::error::ComparedValues`. -/
@[discriminant isize]
inductive anchor_lang.error.ComparedValues where
| Values : Array Str 2#usize → anchor_lang.error.ComparedValues
| Pubkeys :
  Array solana_program.pubkey.Pubkey 2#usize →
  anchor_lang.error.ComparedValues

/-- `anchor_lang::error::Source`. -/
structure anchor_lang.error.Source where
  filename : Str
  line : Std.U32

/-- `anchor_lang::error::ErrorOrigin`. -/
@[discriminant isize]
inductive anchor_lang.error.ErrorOrigin where
| Source : anchor_lang.error.Source → anchor_lang.error.ErrorOrigin
| AccountName : Str → anchor_lang.error.ErrorOrigin

/-- `anchor_lang::error::ProgramErrorWithOrigin`. -/
structure anchor_lang.error.ProgramErrorWithOrigin where
  program_error : solana_program.program_error.ProgramError
  error_origin : Option anchor_lang.error.ErrorOrigin
  compared_values : Option anchor_lang.error.ComparedValues

/-- `anchor_lang::error::AnchorError`. -/
structure anchor_lang.error.AnchorError where
  error_name : Str
  error_code_number : Std.U32
  error_msg : Str
  error_origin : Option anchor_lang.error.ErrorOrigin
  compared_values : Option anchor_lang.error.ComparedValues

/-- `anchor_lang::error::Error`. -/
@[discriminant isize]
inductive anchor_lang.error.Error where
| AnchorError : anchor_lang.error.AnchorError → anchor_lang.error.Error
| ProgramError :
  anchor_lang.error.ProgramErrorWithOrigin →
  anchor_lang.error.Error

/-- `<Error as From<AnchorError>>::from`. -/
def anchor_lang.error.Error.Insts.CoreConvertFromAnchorError.from
    (ae : anchor_lang.error.AnchorError) : Result anchor_lang.error.Error :=
  .ok (.AnchorError ae)

@[step] theorem anchor_lang.error.Error.Insts.CoreConvertFromAnchorError.from_spec
    (ae : anchor_lang.error.AnchorError) :
    anchor_lang.error.Error.Insts.CoreConvertFromAnchorError.from ae
    ⦃ r => r = .AnchorError ae ⦄ := by
  simp [anchor_lang.error.Error.Insts.CoreConvertFromAnchorError.from]

/-- `<ProgramErrorWithOrigin as From<ProgramError>>::from`. -/
def anchor_lang.error.ProgramErrorWithOrigin.Insts.CoreConvertFromProgramError.from
    (program_error : solana_program.program_error.ProgramError) :
    Result anchor_lang.error.ProgramErrorWithOrigin :=
  .ok { program_error, error_origin := none, compared_values := none }

@[step] theorem anchor_lang.error.ProgramErrorWithOrigin.Insts.CoreConvertFromProgramError.from_spec
    (program_error : solana_program.program_error.ProgramError) :
    anchor_lang.error.ProgramErrorWithOrigin.Insts.CoreConvertFromProgramError.from program_error
    ⦃ r => r = { program_error, error_origin := none, compared_values := none } ⦄ := by
  simp [anchor_lang.error.ProgramErrorWithOrigin.Insts.CoreConvertFromProgramError.from]

/-- `<Error as From<ProgramError>>::from`. -/
def anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from
    (e : solana_program.program_error.ProgramError) : Result anchor_lang.error.Error :=
  .ok (.ProgramError { program_error := e, error_origin := none, compared_values := none })

@[step] theorem anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from_spec
    (e : solana_program.program_error.ProgramError) :
    anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from e
    ⦃ r => r = .ProgramError
      { program_error := e, error_origin := none, compared_values := none } ⦄ := by
  simp [anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from]

/-- `<Error as From<ProgramErrorWithOrigin>>::from`. -/
def anchor_lang.error.Error.Insts.CoreConvertFromProgramErrorWithOrigin.from
    (pe : anchor_lang.error.ProgramErrorWithOrigin) : Result anchor_lang.error.Error :=
  .ok (.ProgramError pe)

@[step] theorem anchor_lang.error.Error.Insts.CoreConvertFromProgramErrorWithOrigin.from_spec
    (pe : anchor_lang.error.ProgramErrorWithOrigin) :
    anchor_lang.error.Error.Insts.CoreConvertFromProgramErrorWithOrigin.from pe
    ⦃ r => r = .ProgramError pe ⦄ := by
  simp [anchor_lang.error.Error.Insts.CoreConvertFromProgramErrorWithOrigin.from]

/-- `<u32 as From<ErrorCode>>::from`: the code of `e`. -/
def U32.Insts.CoreConvertFromErrorCode.from (e : anchor_lang.error.ErrorCode) : Result Std.U32 :=
  .ok (IScalar.hcast .U32 (Discriminant.read_discriminant e))

@[step] theorem U32.Insts.CoreConvertFromErrorCode.from_spec (e : anchor_lang.error.ErrorCode) :
    U32.Insts.CoreConvertFromErrorCode.from e
    ⦃ r => r = IScalar.hcast .U32 (Discriminant.read_discriminant e) ⦄ := by
  simp [U32.Insts.CoreConvertFromErrorCode.from]

/-- `<Error as From<ErrorCode>>::from`. The error name and message are empty. -/
def anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from
    (e : anchor_lang.error.ErrorCode) : Result anchor_lang.error.Error :=
  .ok (.AnchorError {
    error_name := toStr "",
    error_code_number := IScalar.hcast .U32 (Discriminant.read_discriminant e),
    error_msg := toStr "",
    error_origin := none,
    compared_values := none })

@[step] theorem anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from_spec
    (e : anchor_lang.error.ErrorCode) :
    anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from e
    ⦃ r => r = .AnchorError {
      error_name := toStr "",
      error_code_number := IScalar.hcast .U32 (Discriminant.read_discriminant e),
      error_msg := toStr "",
      error_origin := none,
      compared_values := none } ⦄ := by
  simp [anchor_lang.error.Error.Insts.CoreConvertFromErrorCode.from]

/-- `self` with `error_origin` set to `origin`. Not a Rust item:
`with_account_name` and `with_source` are defined from it. -/
def anchor_lang.error.Error.withOrigin (self : anchor_lang.error.Error)
    (origin : anchor_lang.error.ErrorOrigin) : anchor_lang.error.Error :=
  match self with
  | .AnchorError ae => .AnchorError { ae with error_origin := some origin }
  | .ProgramError pe => .ProgramError { pe with error_origin := some origin }

/-- `self` with `compared_values` set to `values`. Not a Rust item:
`with_pubkeys` and `with_values` are defined from it. -/
def anchor_lang.error.Error.withCompared (self : anchor_lang.error.Error)
    (values : anchor_lang.error.ComparedValues) : anchor_lang.error.Error :=
  match self with
  | .AnchorError ae => .AnchorError { ae with compared_values := some values }
  | .ProgramError pe => .ProgramError { pe with compared_values := some values }

/-- `Error::with_account_name`. The stored account name is empty. -/
def anchor_lang.error.Error.with_account_name {T0 : Type _}
    (self : anchor_lang.error.Error) (_account_name : T0) : Result anchor_lang.error.Error :=
  .ok (self.withOrigin (.AccountName (toStr "")))

@[step] theorem anchor_lang.error.Error.with_account_name_spec {T0 : Type _}
    (self : anchor_lang.error.Error) (account_name : T0) :
    anchor_lang.error.Error.with_account_name self account_name
    ⦃ r => r = self.withOrigin (.AccountName (toStr "")) ⦄ := by
  simp [anchor_lang.error.Error.with_account_name]

/-- `Error::with_source`. -/
def anchor_lang.error.Error.with_source (self : anchor_lang.error.Error)
    (source : anchor_lang.error.Source) : Result anchor_lang.error.Error :=
  .ok (self.withOrigin (.Source source))

@[step] theorem anchor_lang.error.Error.with_source_spec (self : anchor_lang.error.Error)
    (source : anchor_lang.error.Source) :
    anchor_lang.error.Error.with_source self source
    ⦃ r => r = self.withOrigin (.Source source) ⦄ := by
  simp [anchor_lang.error.Error.with_source]

/-- `Error::with_pubkeys`. -/
def anchor_lang.error.Error.with_pubkeys (self : anchor_lang.error.Error)
    (pubkeys : solana_program.pubkey.Pubkey × solana_program.pubkey.Pubkey) :
    Result anchor_lang.error.Error :=
  .ok (self.withCompared (.Pubkeys (Array.make 2#usize [pubkeys.1, pubkeys.2])))

@[step] theorem anchor_lang.error.Error.with_pubkeys_spec (self : anchor_lang.error.Error)
    (pubkeys : solana_program.pubkey.Pubkey × solana_program.pubkey.Pubkey) :
    anchor_lang.error.Error.with_pubkeys self pubkeys
    ⦃ r => r = self.withCompared (.Pubkeys (Array.make 2#usize [pubkeys.1, pubkeys.2])) ⦄ := by
  simp [anchor_lang.error.Error.with_pubkeys]

/-- `Error::with_values`. The stored values are empty. -/
def anchor_lang.error.Error.with_values {T0 : Type _} {T1 : Type _}
    (self : anchor_lang.error.Error) (_values : T0 × T1) : Result anchor_lang.error.Error :=
  .ok (self.withCompared (.Values (Array.make 2#usize [toStr "", toStr ""])))

@[step] theorem anchor_lang.error.Error.with_values_spec {T0 : Type _} {T1 : Type _}
    (self : anchor_lang.error.Error) (values : T0 × T1) :
    anchor_lang.error.Error.with_values self values
    ⦃ r => r = self.withCompared (.Values (Array.make 2#usize [toStr "", toStr ""])) ⦄ := by
  simp [anchor_lang.error.Error.with_values]
