module
public import LusternaLib.AnchorLang.Lib

/-!
# `anchor_lang` of `anchor-lang` 0.30

The items of the root module of `anchor_lang` that differ in other versions of
`anchor-lang`: the default `add_lamports` and `sub_lamports` of `Lamports`.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- The default `Lamports::add_lamports`. Returns `ArithmeticOverflow` if the
sum overflows. The new amount is dropped. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.add_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  do
  let lamports ← LamportsInst.get_lamports self
  if lamports.val + amount.val ≤ U64.max then .ok (.Ok self)
  else do
    let e ← anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from .ArithmeticOverflow
    .ok (.Err e)

/-- The default `Lamports::sub_lamports`. Returns `ArithmeticOverflow` if the
difference underflows. The new amount is dropped. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.sub_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  do
  let lamports ← LamportsInst.get_lamports self
  if amount.val ≤ lamports.val then .ok (.Ok self)
  else do
    let e ← anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from .ArithmeticOverflow
    .ok (.Err e)
