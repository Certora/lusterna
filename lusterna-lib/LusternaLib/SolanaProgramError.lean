module
public import Aeneas
public import LusternaLib.SolanaPubkey

/-!
# `solana_program_error::ProgramError`

`ProgramError` of the `solana-program-error` stub of `lusterna-stubs`, with
the name and the constructors Aeneas gives it.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_program_error

/-- `solana_program_error::ProgramError`. -/
inductive ProgramError where
| Custom : Std.U32 → ProgramError
| InvalidArgument : ProgramError
| InvalidInstructionData : ProgramError
| InvalidAccountData : ProgramError
| AccountDataTooSmall : ProgramError
| InsufficientFunds : ProgramError
| IncorrectProgramId : ProgramError
| MissingRequiredSignature : ProgramError
| AccountAlreadyInitialized : ProgramError
| UninitializedAccount : ProgramError
| NotEnoughAccountKeys : ProgramError
| AccountBorrowFailed : ProgramError
| MaxSeedLengthExceeded : ProgramError
| InvalidSeeds : ProgramError
| BorshIoError : String → ProgramError
| AccountNotRentExempt : ProgramError
| UnsupportedSysvar : ProgramError
| IllegalOwner : ProgramError
| MaxAccountsDataAllocationsExceeded : ProgramError
| InvalidRealloc : ProgramError
| MaxInstructionTraceLengthExceeded : ProgramError
| BuiltinProgramsMustConsumeComputeUnits : ProgramError
| InvalidAccountOwner : ProgramError
| ArithmeticOverflow : ProgramError
| Immutable : ProgramError
| IncorrectAuthority : ProgramError
deriving DecidableEq

namespace ProgramError

/-- `<ProgramError as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : ProgramError) : Result ProgramError :=
  .ok self

/-- `<ProgramError as PartialEq>::eq`. -/
def Insts.CoreCmpPartialEqProgramError.eq (a b : ProgramError) : Result Bool :=
  .ok (decide (a = b))

@[step] theorem Insts.CoreCmpPartialEqProgramError.eq_spec (a b : ProgramError) :
    Insts.CoreCmpPartialEqProgramError.eq a b
    ⦃ r => r = true ↔ a = b ⦄ := by
  simp [Insts.CoreCmpPartialEqProgramError.eq]

/-- `<ProgramError as From<PubkeyError>>::from`. -/
@[simp, step_simps]
def Insts.CoreConvertFromPubkeyError.from (error : solana_pubkey.PubkeyError) :
    Result ProgramError :=
  match error with
  | .MaxSeedLengthExceeded => .ok .MaxSeedLengthExceeded
  | .InvalidSeeds => .ok .InvalidSeeds
  | .IllegalOwner => .ok .IllegalOwner

end ProgramError

end solana_program_error
