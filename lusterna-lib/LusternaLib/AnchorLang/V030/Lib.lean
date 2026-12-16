module
public import LusternaLib.AnchorLang.Lib

/-!
# `anchor_lang` of `anchor-lang` 0.30

The items of the root module of `anchor_lang` that differ in other versions of
`anchor-lang`: `Lamports`, whose default `add_lamports` and `sub_lamports`
differ.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- The body of the default `Lamports::add_lamports`, with the `get_lamports`
of the instance. Returns `ArithmeticOverflow` if the sum overflows. The new
amount is dropped. Not a Rust item: the default of the field `add_lamports`
and `add_lamports.default` are defined from it. -/
@[step_simps]
def anchor_lang.Lamports.addLamportsDefault {Self : Type _}
    (get_lamports : Self → Result Std.U64) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  do
  let lamports ← get_lamports self
  if lamports.val + amount.val ≤ U64.max then .ok (.Ok self)
  else do
    let e ← anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from .ArithmeticOverflow
    .ok (.Err e)

/-- The body of the default `Lamports::sub_lamports`, with the `get_lamports`
of the instance. Returns `ArithmeticOverflow` if the difference underflows.
The new amount is dropped. Not a Rust item: the default of the field
`sub_lamports` and `sub_lamports.default` are defined from it. -/
@[step_simps]
def anchor_lang.Lamports.subLamportsDefault {Self : Type _}
    (get_lamports : Self → Result Std.U64) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  do
  let lamports ← get_lamports self
  if amount.val ≤ lamports.val then .ok (.Ok self)
  else do
    let e ← anchor_lang.error.Error.Insts.CoreConvertFromProgramError.from .ArithmeticOverflow
    .ok (.Err e)

/-- `anchor_lang::Lamports`. An instance that does not set a method has the
default method. -/
structure anchor_lang.Lamports (Self : Type _) where
  coreconvertAsRefSelfAccountInfoInst : core.convert.AsRef Self
    solana_program.account_info.AccountInfo
  get_lamports : Self → Result Std.U64 :=
    anchor_lang.Lamports.getLamportsDefault coreconvertAsRefSelfAccountInfoInst
  add_lamports : Self → Std.U64 → Result (core.result.Result Self anchor_lang.error.Error) :=
    anchor_lang.Lamports.addLamportsDefault get_lamports
  sub_lamports : Self → Std.U64 → Result (core.result.Result Self anchor_lang.error.Error) :=
    anchor_lang.Lamports.subLamportsDefault get_lamports

/-- The default `Lamports::get_lamports`. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.get_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) : Result Std.U64 :=
  anchor_lang.Lamports.getLamportsDefault LamportsInst.coreconvertAsRefSelfAccountInfoInst self

/-- The default `Lamports::add_lamports`. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.add_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  anchor_lang.Lamports.addLamportsDefault LamportsInst.get_lamports self amount

/-- The default `Lamports::sub_lamports`. -/
@[step_simps, trait_default]
def anchor_lang.Lamports.sub_lamports.default {Self : Type _}
    (LamportsInst : anchor_lang.Lamports Self) (self : Self) (amount : Std.U64) :
    Result (core.result.Result Self anchor_lang.error.Error) :=
  anchor_lang.Lamports.subLamportsDefault LamportsInst.get_lamports self amount
