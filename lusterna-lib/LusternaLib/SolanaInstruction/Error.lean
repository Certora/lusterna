module
public import Aeneas

/-!
# `solana_instruction::error::InstructionError`

`InstructionError` of the `solana-instruction` stub of `lusterna-stubs`, with
the name and the constructors Aeneas gives it.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_instruction.error

/-- `solana_instruction::error::InstructionError`. -/
inductive InstructionError where
| GenericError : InstructionError
| InvalidArgument : InstructionError
| InvalidInstructionData : InstructionError
| InvalidAccountData : InstructionError
| AccountDataTooSmall : InstructionError
| InsufficientFunds : InstructionError
| IncorrectProgramId : InstructionError
| MissingRequiredSignature : InstructionError
| AccountAlreadyInitialized : InstructionError
| UninitializedAccount : InstructionError
| UnbalancedInstruction : InstructionError
| ModifiedProgramId : InstructionError
| ExternalAccountLamportSpend : InstructionError
| ExternalAccountDataModified : InstructionError
| ReadonlyLamportChange : InstructionError
| ReadonlyDataModified : InstructionError
| DuplicateAccountIndex : InstructionError
| ExecutableModified : InstructionError
| RentEpochModified : InstructionError
| NotEnoughAccountKeys : InstructionError
| AccountDataSizeChanged : InstructionError
| AccountNotExecutable : InstructionError
| AccountBorrowFailed : InstructionError
| AccountBorrowOutstanding : InstructionError
| DuplicateAccountOutOfSync : InstructionError
| Custom : Std.U32 → InstructionError
| InvalidError : InstructionError
| ExecutableDataModified : InstructionError
| ExecutableLamportChange : InstructionError
| ExecutableAccountNotRentExempt : InstructionError
| UnsupportedProgramId : InstructionError
| CallDepth : InstructionError
| MissingAccount : InstructionError
| ReentrancyNotAllowed : InstructionError
| MaxSeedLengthExceeded : InstructionError
| InvalidSeeds : InstructionError
| InvalidRealloc : InstructionError
| ComputationalBudgetExceeded : InstructionError
| PrivilegeEscalation : InstructionError
| ProgramEnvironmentSetupFailure : InstructionError
| ProgramFailedToComplete : InstructionError
| ProgramFailedToCompile : InstructionError
| Immutable : InstructionError
| IncorrectAuthority : InstructionError
| BorshIoError : String → InstructionError
| AccountNotRentExempt : InstructionError
| InvalidAccountOwner : InstructionError
| ArithmeticOverflow : InstructionError
| UnsupportedSysvar : InstructionError
| IllegalOwner : InstructionError
| MaxAccountsDataAllocationsExceeded : InstructionError
| MaxAccountsExceeded : InstructionError
| MaxInstructionTraceLengthExceeded : InstructionError
| BuiltinProgramsMustConsumeComputeUnits : InstructionError
deriving DecidableEq

namespace InstructionError

/-- `<InstructionError as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : InstructionError) : Result InstructionError :=
  .ok self

/-- `<InstructionError as PartialEq>::eq`. -/
def Insts.CoreCmpPartialEqInstructionError.eq (a b : InstructionError) : Result Bool :=
  .ok (decide (a = b))

@[step] theorem Insts.CoreCmpPartialEqInstructionError.eq_spec (a b : InstructionError) :
    Insts.CoreCmpPartialEqInstructionError.eq a b
    ⦃ r => r = true ↔ a = b ⦄ := by
  simp [Insts.CoreCmpPartialEqInstructionError.eq]

end InstructionError

end solana_instruction.error
