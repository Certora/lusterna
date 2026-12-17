module
public import LusternaLib.SolanaAccountInfo
public import LusternaLib.SolanaInstruction
public import LusternaLib.SolanaProgramError

/-!
# `solana_cpi`

The items of the `solana-cpi` stub of `lusterna-stubs`, with the names Aeneas
gives them, except `get_return_data`: its result depends on the CPIs before
the call, which a Lean function without arguments cannot do. The models do
not run the CPI. Each one returns a hidden result that depends only on its
arguments.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_cpi

/-- The result of the CPI of `invoke`. The value is hidden, so a proof cannot
know whether the CPI succeeds, except that calls with the same arguments
return the same result. -/
opaque invoke.result : solana_instruction.Instruction →
    Slice solana_account_info.AccountInfo →
    core.result.Result Unit solana_program_error.ProgramError :=
  fun _ _ => .Ok ()

/-- `solana_cpi::invoke`. -/
@[simp, step_simps]
def invoke (instruction : solana_instruction.Instruction)
    (account_infos : Slice solana_account_info.AccountInfo) :
    Result (core.result.Result Unit solana_program_error.ProgramError) :=
  .ok (invoke.result instruction account_infos)

/-- The result of the CPI of `invoke_unchecked`. The value is hidden, so a proof cannot
know whether the CPI succeeds, except that calls with the same arguments
return the same result. -/
opaque invoke_unchecked.result : solana_instruction.Instruction →
    Slice solana_account_info.AccountInfo →
    core.result.Result Unit solana_program_error.ProgramError :=
  fun _ _ => .Ok ()

/-- `solana_cpi::invoke_unchecked`. -/
@[simp, step_simps]
def invoke_unchecked (instruction : solana_instruction.Instruction)
    (account_infos : Slice solana_account_info.AccountInfo) :
    Result (core.result.Result Unit solana_program_error.ProgramError) :=
  .ok (invoke_unchecked.result instruction account_infos)

/-- The result of the CPI of `invoke_signed`. The value is hidden, so a proof cannot
know whether the CPI succeeds, except that calls with the same arguments
return the same result. -/
opaque invoke_signed.result : solana_instruction.Instruction →
    Slice solana_account_info.AccountInfo → Slice (Slice (Slice U8)) →
    core.result.Result Unit solana_program_error.ProgramError :=
  fun _ _ _ => .Ok ()

/-- `solana_cpi::invoke_signed`. -/
@[simp, step_simps]
def invoke_signed (instruction : solana_instruction.Instruction)
    (account_infos : Slice solana_account_info.AccountInfo)
    (signers_seeds : Slice (Slice (Slice U8))) :
    Result (core.result.Result Unit solana_program_error.ProgramError) :=
  .ok (invoke_signed.result instruction account_infos signers_seeds)

/-- The result of the CPI of `invoke_signed_unchecked`. The value is hidden, so a proof cannot
know whether the CPI succeeds, except that calls with the same arguments
return the same result. -/
opaque invoke_signed_unchecked.result : solana_instruction.Instruction →
    Slice solana_account_info.AccountInfo → Slice (Slice (Slice U8)) →
    core.result.Result Unit solana_program_error.ProgramError :=
  fun _ _ _ => .Ok ()

/-- `solana_cpi::invoke_signed_unchecked`. -/
@[simp, step_simps]
def invoke_signed_unchecked (instruction : solana_instruction.Instruction)
    (account_infos : Slice solana_account_info.AccountInfo)
    (signers_seeds : Slice (Slice (Slice U8))) :
    Result (core.result.Result Unit solana_program_error.ProgramError) :=
  .ok (invoke_signed_unchecked.result instruction account_infos signers_seeds)

/-- `solana_cpi::MAX_RETURN_DATA`. -/
@[simp, step_simps]
def MAX_RETURN_DATA : Result Usize := .ok 1024#usize

/-- `solana_cpi::set_return_data`. The result is hidden, so a proof cannot
know whether the call returns or panics, except that calls with the same data
do the same. -/
opaque set_return_data : Slice U8 → Result Unit

end solana_cpi
