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

end COption

end solana_program_option
