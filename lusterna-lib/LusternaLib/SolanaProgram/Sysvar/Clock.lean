module
public import LusternaLib.SolanaProgram.Clock
public import LusternaLib.SolanaProgram.ProgramError

/-!
# `<Clock as Sysvar>::get`

`get` of the `Sysvar` impl of `solana_program::clock::Clock`, with the name
Aeneas gives it. It returns a hidden `Clock`.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_program.clock.Clock

/-- The `Clock` that `<Clock as Sysvar>::get` returns. The value is hidden, so
a proof knows nothing about the slot or the time, except that every call
returns the same `Clock`. -/
opaque Insts.Solana_programSysvarSysvar.get.clock : solana_program.clock.Clock :=
  ⟨0#u64, 0#i64, 0#u64, 0#u64, 0#i64⟩

/-- `<Clock as Sysvar>::get`. -/
def Insts.Solana_programSysvarSysvar.get :
    Result (core.result.Result solana_program.clock.Clock
      solana_program.program_error.ProgramError) :=
  .ok (.Ok Insts.Solana_programSysvarSysvar.get.clock)

@[step] theorem Insts.Solana_programSysvarSysvar.get_spec :
    Insts.Solana_programSysvarSysvar.get
    ⦃ r => r = .Ok Insts.Solana_programSysvarSysvar.get.clock ⦄ := by
  simp [Insts.Solana_programSysvarSysvar.get]

end solana_program.clock.Clock
