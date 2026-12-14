module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.ProgramError

/-!
# `anchor_lang::error`

The error types of the `anchor-lang` stub of `lusterna-stubs`, with the names,
the fields and the constructors Aeneas gives them.
-/

@[expose] public section

open Aeneas Aeneas.Std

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
