module
public import LusternaLib.SolanaClock
public import LusternaLib.SolanaProgramError

/-!
# `<Clock as Sysvar>::get`

`get` of the `Sysvar` impl of `solana_clock::Clock` in the `solana-sysvar`
stub of `lusterna-stubs`, with the name Aeneas gives it. It returns a hidden
result.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_clock.Clock

/-- The result of `<Clock as Sysvar>::get`. The value is hidden, so a proof
cannot know whether the call succeeds, or the slot or the time, except that
every call returns the same result. -/
opaque Insts.Solana_sysvarSysvar.get.result :
    core.result.Result solana_program.clock.Clock solana_program_error.ProgramError :=
  .Ok ⟨0#u64, 0#i64, 0#u64, 0#u64, 0#i64⟩

/-- `<Clock as Sysvar>::get`. -/
@[simp, step_simps]
def Insts.Solana_sysvarSysvar.get :
    Result (core.result.Result solana_program.clock.Clock
      solana_program_error.ProgramError) :=
  .ok Insts.Solana_sysvarSysvar.get.result

end solana_clock.Clock
