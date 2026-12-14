module
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.SolanaProgram.Instruction

/-!
# `solana_program::program::{invoke, invoke_signed}`

`invoke` and `invoke_signed` with the names Aeneas gives them. The model does
not run the CPI. Each one returns a hidden result that depends only on its
arguments.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_program.program

/-- The result of the CPI of `invoke`. The value is hidden, so a proof cannot
know whether the CPI succeeds, except that calls with the same arguments
return the same result. -/
opaque invoke.result : solana_program.instruction.Instruction →
    Slice solana_program.account_info.AccountInfo →
    core.result.Result Unit solana_program.program_error.ProgramError :=
  fun _ _ => .Ok ()

/-- `solana_program::program::invoke`. -/
def invoke (instruction : solana_program.instruction.Instruction)
    (account_infos : Slice solana_program.account_info.AccountInfo) :
    Result (core.result.Result Unit solana_program.program_error.ProgramError) :=
  .ok (invoke.result instruction account_infos)

/-- The result of the CPI of `invoke_signed`. The value is hidden, so a proof
cannot know whether the CPI succeeds, except that calls with the same
arguments return the same result. -/
opaque invoke_signed.result : solana_program.instruction.Instruction →
    Slice solana_program.account_info.AccountInfo → Slice (Slice (Slice U8)) →
    core.result.Result Unit solana_program.program_error.ProgramError :=
  fun _ _ _ => .Ok ()

/-- `solana_program::program::invoke_signed`. -/
def invoke_signed (instruction : solana_program.instruction.Instruction)
    (account_infos : Slice solana_program.account_info.AccountInfo)
    (signers_seeds : Slice (Slice (Slice U8))) :
    Result (core.result.Result Unit solana_program.program_error.ProgramError) :=
  .ok (invoke_signed.result instruction account_infos signers_seeds)

@[step] theorem invoke_spec (instruction : solana_program.instruction.Instruction)
    (account_infos : Slice solana_program.account_info.AccountInfo) :
    invoke instruction account_infos ⦃ r => r = invoke.result instruction account_infos ⦄ := by
  simp [invoke]

@[step] theorem invoke_signed_spec (instruction : solana_program.instruction.Instruction)
    (account_infos : Slice solana_program.account_info.AccountInfo)
    (signers_seeds : Slice (Slice (Slice U8))) :
    invoke_signed instruction account_infos signers_seeds
    ⦃ r => r = invoke_signed.result instruction account_infos signers_seeds ⦄ := by
  simp [invoke_signed]

end solana_program.program
