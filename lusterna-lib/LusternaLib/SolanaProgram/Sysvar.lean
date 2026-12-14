module
public import LusternaLib.SolanaProgram.ProgramError

/-!
# `solana_program::sysvar::Sysvar`

The trait `Sysvar` of the `solana-program` stub of `lusterna-stubs`, with the
name and the fields Aeneas gives it.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `solana_program::sysvar::Sysvar`. -/
structure solana_program.sysvar.Sysvar (Self : Type _) where
  get : Result (core.result.Result Self solana_program.program_error.ProgramError)
