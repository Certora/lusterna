module
public import LusternaLib.SplToken2022.Lib

/-!
# `anchor_spl::token_2022`

`Token2022` of the `anchor-spl` stub of `lusterna-stubs`, with the name
Aeneas gives it, and its `Clone` and `Id` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_spl::token_2022::Token2022`. -/
structure anchor_spl.token_2022.Token2022 where

namespace anchor_spl.token_2022.Token2022

/-- `<Token2022 as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : Token2022) : Result Token2022 :=
  .ok self

/-- `<Token2022 as Id>::id`: the id of the Token-2022 program. -/
@[simp, step_simps]
def Insts.Anchor_langId.id : Result solana_pubkey.Pubkey :=
  spl_token_2022.ID

end anchor_spl.token_2022.Token2022
