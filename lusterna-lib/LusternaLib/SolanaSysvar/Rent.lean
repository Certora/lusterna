module
public import LusternaLib.SolanaRent
public import LusternaLib.SolanaProgramError

/-!
# `<Rent as Sysvar>::get`

`get` of the `Sysvar` impl of `solana_rent::Rent` in the `solana-sysvar` stub
of `lusterna-stubs`, with the name Aeneas gives it. It returns a hidden
result.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_rent.Rent

/-- The result of `<Rent as Sysvar>::get`. The value is hidden, so a proof
cannot know whether the call succeeds, or a minimum balance, except that every
call returns the same result. -/
opaque Insts.Solana_sysvarSysvar.get.result :
    core.result.Result solana_program.rent.Rent solana_program_error.ProgramError :=
  .Ok ⟨fun _ => 0#u64⟩

/-- `<Rent as Sysvar>::get`. -/
@[simp, step_simps]
def Insts.Solana_sysvarSysvar.get :
    Result (core.result.Result solana_program.rent.Rent
      solana_program_error.ProgramError) :=
  .ok Insts.Solana_sysvarSysvar.get.result

end solana_rent.Rent
