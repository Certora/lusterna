module
public import Aeneas
public import LusternaLib.SolanaProgram.Pubkey

/-!
# `solana_program::program_error::ProgramError`

`ProgramError` of the `solana-program` stub of `lusterna-stubs`, with the name
and the constructors Aeneas gives it.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

/-- `solana_program::program_error::ProgramError`. -/
@[discriminant isize]
inductive solana_program.program_error.ProgramError where
| Custom : Std.U32 → solana_program.program_error.ProgramError
| InvalidArgument : solana_program.program_error.ProgramError
| InvalidInstructionData : solana_program.program_error.ProgramError
| InvalidAccountData : solana_program.program_error.ProgramError
| AccountDataTooSmall : solana_program.program_error.ProgramError
| InsufficientFunds : solana_program.program_error.ProgramError
| IncorrectProgramId : solana_program.program_error.ProgramError
| MissingRequiredSignature : solana_program.program_error.ProgramError
| AccountAlreadyInitialized : solana_program.program_error.ProgramError
| UninitializedAccount : solana_program.program_error.ProgramError
| NotEnoughAccountKeys : solana_program.program_error.ProgramError
| AccountBorrowFailed : solana_program.program_error.ProgramError
| MaxSeedLengthExceeded : solana_program.program_error.ProgramError
| InvalidSeeds : solana_program.program_error.ProgramError
| BorshIoError : String → solana_program.program_error.ProgramError
| AccountNotRentExempt : solana_program.program_error.ProgramError
| UnsupportedSysvar : solana_program.program_error.ProgramError
| IllegalOwner : solana_program.program_error.ProgramError
| MaxAccountsDataAllocationsExceeded : solana_program.program_error.ProgramError
| InvalidRealloc : solana_program.program_error.ProgramError
| MaxInstructionTraceLengthExceeded : solana_program.program_error.ProgramError
| BuiltinProgramsMustConsumeComputeUnits : solana_program.program_error.ProgramError
| InvalidAccountOwner : solana_program.program_error.ProgramError
| ArithmeticOverflow : solana_program.program_error.ProgramError
deriving DecidableEq

/-- `<ProgramError as PartialEq>::eq`. -/
def solana_program.program_error.ProgramError.Insts.CoreCmpPartialEqProgramError.eq
    (a b : solana_program.program_error.ProgramError) : Result Bool :=
  .ok (decide (a = b))

@[step] theorem solana_program.program_error.ProgramError.Insts.CoreCmpPartialEqProgramError.eq_spec
    (a b : solana_program.program_error.ProgramError) :
    solana_program.program_error.ProgramError.Insts.CoreCmpPartialEqProgramError.eq a b
    ⦃ r => r = true ↔ a = b ⦄ := by
  simp [solana_program.program_error.ProgramError.Insts.CoreCmpPartialEqProgramError.eq]

/-- `<ProgramError as From<PubkeyError>>::from`. -/
@[simp, step_simps]
def solana_program.program_error.ProgramError.Insts.CoreConvertFromPubkeyError.from
    (error : solana_program.pubkey.PubkeyError) :
    Result solana_program.program_error.ProgramError :=
  match error with
  | .MaxSeedLengthExceeded => .ok .MaxSeedLengthExceeded
  | .InvalidSeeds => .ok .InvalidSeeds
  | .IllegalOwner => .ok .IllegalOwner
