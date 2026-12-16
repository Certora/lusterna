module
public import LusternaLib.SolanaProgram.Rent
public import LusternaLib.SolanaProgram.ProgramError

/-!
# `<Rent as Sysvar>::get`

`get` of the `Sysvar` impl of `solana_program::rent::Rent`, with the name
Aeneas gives it. It returns a hidden `Rent`.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_program.rent.Rent

/-- The `Rent` that `<Rent as Sysvar>::get` returns. The value is hidden, so a
proof knows nothing about a minimum balance, except that every call returns
the same `Rent`. -/
opaque Insts.Solana_programSysvarSysvar.get.value : solana_program.rent.Rent :=
  ⟨fun _ => 0#u64⟩

/-- `<Rent as Sysvar>::get`. -/
@[simp, step_simps]
def Insts.Solana_programSysvarSysvar.get :
    Result (core.result.Result solana_program.rent.Rent
      solana_program.program_error.ProgramError) :=
  .ok (.Ok Insts.Solana_programSysvarSysvar.get.value)

end solana_program.rent.Rent
