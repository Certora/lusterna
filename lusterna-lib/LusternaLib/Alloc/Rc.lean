module
public import Aeneas

/-!
# `alloc::rc::Rc`

`Rc` with the name Aeneas gives it. An `Rc` holds its value.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

/-- `alloc::rc::Rc<T>`. -/
structure alloc.rcs.rc.Rc (T : Type) where
  /-- The value. -/
  val : T

/-- `<Rc<T, A> as Deref>::deref`. -/
def alloc.rcs.rc.Rc.Insts.CoreOpsDerefDeref.deref {T : Type} (_A : Type)
    (r : alloc.rcs.rc.Rc T) : Result T := .ok r.val

@[step] theorem alloc.rcs.rc.Rc.Insts.CoreOpsDerefDeref.deref_spec {T : Type} (A : Type)
    (r : alloc.rcs.rc.Rc T) :
    alloc.rcs.rc.Rc.Insts.CoreOpsDerefDeref.deref A r ⦃ v => v = r.val ⦄ := by
  simp [alloc.rcs.rc.Rc.Insts.CoreOpsDerefDeref.deref]
