module
public import LusternaLib.SolanaProgramError

/-!
# `solana_sysvar::Sysvar`

The trait `Sysvar` of the `solana-sysvar` stub of `lusterna-stubs`, with the
name and the fields Aeneas gives it.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `solana_sysvar::Sysvar`. -/
structure solana_sysvar.Sysvar (Self : Type _) where
  get : Result (core.result.Result Self solana_program_error.ProgramError)
