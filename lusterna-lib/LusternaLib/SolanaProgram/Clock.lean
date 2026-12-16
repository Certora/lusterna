module
public import Aeneas

/-!
# `solana_program::clock::Clock`

`Clock` of the `solana-program` stub of `lusterna-stubs`, with the name and
the fields Aeneas gives it.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `solana_program::clock::Clock`. -/
structure solana_program.clock.Clock where
  slot : Std.U64
  epoch_start_timestamp : Std.I64
  epoch : Std.U64
  leader_schedule_epoch : Std.U64
  unix_timestamp : Std.I64
deriving DecidableEq

namespace solana_program.clock.Clock

/-- `<Clock as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : solana_program.clock.Clock) :
    Result solana_program.clock.Clock :=
  .ok self

/-- `<Clock as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result solana_program.clock.Clock :=
  .ok ⟨0#u64, 0#i64, 0#u64, 0#u64, 0#i64⟩

/-- `<Clock as PartialEq>::eq`. -/
@[simp, step_simps]
def Insts.CoreCmpPartialEqClock.eq (a b : solana_program.clock.Clock) : Result Bool :=
  .ok (decide (a = b))

end solana_program.clock.Clock
