module
public import Aeneas

/-!
# `solana_program_option`

The items of the `solana-program-option` stub of `lusterna-stubs`, with the
names Aeneas gives them.
-/

@[expose] public section

open Aeneas Aeneas.Std

namespace solana_program_option

/-- `solana_program_option::COption`. -/
inductive COption (T : Type _) where
  | None : COption T
  | Some : T → COption T
deriving DecidableEq

namespace COption

/-- `<COption<T> as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone {T : Type _} (corecloneCloneInst : core.clone.Clone T)
    (self : COption T) : Result (COption T) :=
  match self with
  | .None => .ok .None
  | .Some x => do
    let x1 ← corecloneCloneInst.clone x
    .ok (.Some x1)

/-- `<COption<T> as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default (T : Type _) : Result (COption T) :=
  .ok .None

/-- `<COption<T> as PartialEq>::eq`. -/
@[simp, step_simps]
def Insts.CoreCmpPartialEqCOption.eq {T : Type _}
    (corecmpPartialEqInst : core.cmp.PartialEq T T) (a b : COption T) : Result Bool :=
  match a, b with
  | .None, .None => .ok true
  | .Some x, .Some y => corecmpPartialEqInst.eq x y
  | _, _ => .ok false

/-- `COption::is_some`. -/
@[simp, step_simps]
def is_some {T : Type _} (self : COption T) : Result Bool :=
  match self with
  | .None => .ok false
  | .Some _ => .ok true

/-- `COption::is_none`. -/
@[simp, step_simps]
def is_none {T : Type _} (self : COption T) : Result Bool :=
  match self with
  | .None => .ok true
  | .Some _ => .ok false

/-- `COption::contains`. -/
@[simp, step_simps]
def contains {T : Type _} {U : Type _} (corecmpPartialEqInst : core.cmp.PartialEq U T)
    (self : COption T) (x : U) : Result Bool :=
  match self with
  | .None => .ok false
  | .Some y => corecmpPartialEqInst.eq x y

/-- `COption::expect`. Panics on `COption::None`. -/
@[simp, step_simps]
def expect {T : Type _} (self : COption T) (_msg : Str) : Result T :=
  match self with
  | .None => .fail .panic
  | .Some val => .ok val

/-- `COption::unwrap`. Panics on `COption::None`. -/
@[simp, step_simps]
def unwrap {T : Type _} (self : COption T) : Result T :=
  match self with
  | .None => .fail .panic
  | .Some val => .ok val

/-- `COption::unwrap_or`. -/
@[simp, step_simps]
def unwrap_or {T : Type _} (self : COption T) (default : T) : Result T :=
  match self with
  | .None => .ok default
  | .Some x => .ok x

/-- `COption::unwrap_or_default`. -/
@[simp, step_simps]
def unwrap_or_default {T : Type _} (coredefaultDefaultInst : core.default.Default T)
    (self : COption T) : Result T :=
  match self with
  | .None => coredefaultDefaultInst.default
  | .Some x => .ok x

/-- `COption::ok_or`. -/
@[simp, step_simps]
def ok_or {T : Type _} {E : Type _} (self : COption T) (err : E) :
    Result (core.result.Result T E) :=
  match self with
  | .None => .ok (.Err err)
  | .Some v => .ok (.Ok v)

/-- `COption::and`. -/
@[simp, step_simps]
def and {T : Type _} {U : Type _} (self : COption T) (optb : COption U) :
    Result (COption U) :=
  match self with
  | .None => .ok .None
  | .Some _ => .ok optb

/-- `COption::or`. -/
@[simp, step_simps]
def or {T : Type _} (self : COption T) (optb : COption T) : Result (COption T) :=
  match self with
  | .None => .ok optb
  | .Some _ => .ok self

/-- `COption::xor`. -/
@[simp, step_simps]
def xor {T : Type _} (self : COption T) (optb : COption T) : Result (COption T) :=
  match self, optb with
  | .Some a, .None => .ok (.Some a)
  | .None, .Some b => .ok (.Some b)
  | _, _ => .ok .None

/-- `COption::replace`. Returns the old option and the new value of `self`. -/
@[simp, step_simps]
def replace {T : Type _} (self : COption T) (value : T) :
    Result ((COption T) × (COption T)) :=
  .ok (self, .Some value)

/-- `<COption<T> as From<T>>::from`. -/
@[simp, step_simps]
def Insts.CoreConvertFrom.from {T : Type _} (val : T) : Result (COption T) :=
  .ok (.Some val)

/-- `<COption<T> as From<Option<T>>>::from`. -/
@[simp, step_simps]
def Insts.CoreConvertFromOption.from {T : Type _} (option : Option T) :
    Result (COption T) :=
  match option with
  | none => .ok .None
  | some value => .ok (.Some value)

end COption

/-- `COption::<Result<T, E>>::transpose`. -/
@[simp, step_simps]
def COptionResult.transpose {T : Type _} {E : Type _}
    (self : COption (core.result.Result T E)) :
    Result (core.result.Result (COption T) E) :=
  match self with
  | .None => .ok (.Ok .None)
  | .Some (.Ok x) => .ok (.Ok (.Some x))
  | .Some (.Err e) => .ok (.Err e)

/-- `COption::<COption<T>>::flatten`. -/
@[simp, step_simps]
def COptionCOption.flatten {T : Type _} (self : COption (COption T)) :
    Result (COption T) :=
  match self with
  | .None => .ok .None
  | .Some x => .ok x

end solana_program_option

/-- `<Option<T> as From<COption<T>>>::from`. -/
@[simp, step_simps]
def core.option.Option.Insts.CoreConvertFromCOption.from {T : Type _}
    (coption : solana_program_option.COption T) : Result (Option T) :=
  match coption with
  | .None => .ok none
  | .Some value => .ok (some value)
