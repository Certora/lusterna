module
public import LusternaLib.AnchorLang.Lib

/-!
# `anchor_lang` of `anchor-lang` 0.29

The items of the root module of `anchor_lang` that differ in other versions of
`anchor-lang`: the default `add_lamports` and `sub_lamports` of `Lamports`.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- The default `Lamports::add_lamports`. Fails if the sum overflows. The new
amount is dropped. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.add_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  do
  let info ← LamportsInst.coreconvertAsRefSelfAccountInfoInst.as_ref self
  let lamports ← solana_program.account_info.AccountInfo.impl.lamports info
  let _ ← lamports + amount
  .ok (.Ok self)

/-- The default `Lamports::sub_lamports`. Fails if the difference underflows.
The new amount is dropped. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.sub_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  do
  let info ← LamportsInst.coreconvertAsRefSelfAccountInfoInst.as_ref self
  let lamports ← solana_program.account_info.AccountInfo.impl.lamports info
  let _ ← lamports - amount
  .ok (.Ok self)
