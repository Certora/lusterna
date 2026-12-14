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
