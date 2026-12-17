module
public import LusternaLib.SolanaProgram.Rent
public import LusternaLib.SolanaProgram.ProgramError

/-!
# `<Rent as Sysvar>::get`

`get` of the `Sysvar` impl of `solana_program::rent::Rent`, with the name
Aeneas gives it. It returns a hidden result.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_program.rent.Rent

/-- The result of `<Rent as Sysvar>::get`. The value is hidden, so a proof
cannot know whether the call succeeds, or a minimum balance, except that every
call returns the same result. -/
opaque Insts.Solana_programSysvarSysvar.get.result :
    core.result.Result solana_program.rent.Rent solana_program.program_error.ProgramError :=
  .Ok ⟨fun _ => 0#u64⟩

/-- `<Rent as Sysvar>::get`. -/
@[simp, step_simps]
def Insts.Solana_programSysvarSysvar.get :
    Result (core.result.Result solana_program.rent.Rent
      solana_program.program_error.ProgramError) :=
  .ok Insts.Solana_programSysvarSysvar.get.result

end solana_program.rent.Rent
