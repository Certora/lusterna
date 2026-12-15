module
public import LusternaLib.SolanaProgram.SystemProgram

/-!
# `anchor_lang::system_program`

`System` of the `anchor-lang` stub of `lusterna-stubs`, with the name Aeneas
gives it, and its `Id` impl.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::system_program::System`. -/
structure anchor_lang.system_program.System where

/-- `<System as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.system_program.System.Insts.CoreCloneClone.clone
    (self : anchor_lang.system_program.System) : Result anchor_lang.system_program.System :=
  .ok self

/-- `<System as Id>::id`: the id of the System program. -/
@[simp, step_simps]
def anchor_lang.system_program.System.Insts.Anchor_langId.id :
    Result solana_program.pubkey.Pubkey :=
  solana_program.system_program.ID
