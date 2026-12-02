module
public import Aeneas

/-!
# `core::cell::RefCell`, `core::cell::Ref` and `core::cell::RefMut`

`RefCell` and the guards that `RefCell::borrow` and `RefCell::borrow_mut`
return, with the names Aeneas gives them. A `RefCell` holds its value, and a
guard holds the borrowed value. The model does not track borrows, so
`borrow` and `borrow_mut` never fail.

Aeneas translates a method that takes `&self` into a function that returns
no new `self`, so a write through a `RefMut` has no path back to the
`RefCell`. `RefMut`'s `deref_mut` here returns the value, and its back
functions drop the new value.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

/-- `core::cell::RefCell<T>`. -/
structure core.cell.RefCell (T : Type) where
  /-- The value. -/
  val : T

/-- `core::cell::Ref<'_, T>`. -/
structure core.cell.Ref (T : Type) where
  /-- The borrowed value. -/
  val : T

/-- `core::cell::RefMut<'_, T>`. -/
structure core.cell.RefMut (T : Type) where
  /-- The borrowed value. -/
  val : T

/-- `RefCell::borrow`. -/
def core.cell.RefCell.borrow {T : Type} (c : core.cell.RefCell T) :
  Result (core.cell.Ref T) := .ok ⟨c.val⟩

/-- `RefCell::borrow_mut`. -/
def core.cell.RefCell.borrow_mut {T : Type} (c : core.cell.RefCell T) :
  Result (core.cell.RefMut T × (core.cell.RefMut T → Unit)) :=
    .ok (⟨c.val⟩, fun _ => ())

@[step] theorem core.cell.RefCell.borrow_spec {T : Type} (c : core.cell.RefCell T) :
    core.cell.RefCell.borrow c ⦃ r => r.val = c.val ⦄ := by
  simp [core.cell.RefCell.borrow]

@[step] theorem core.cell.RefCell.borrow_mut_spec {T : Type} (c : core.cell.RefCell T) :
    core.cell.RefCell.borrow_mut c ⦃ r => r.1.val = c.val ⦄ := by
  simp [core.cell.RefCell.borrow_mut]

/-- `<Ref<'_, T> as Deref>::deref`. -/
def core.cell.Ref.Insts.CoreOpsDerefDeref.deref {T : Type} (r : core.cell.Ref T) :
  Result T := .ok r.val

/-- `<RefMut<'_, T> as Deref>::deref`. -/
def core.cell.RefMut.Insts.CoreOpsDerefDeref.deref {T : Type} (r : core.cell.RefMut T) :
  Result T := .ok r.val

/-- Used by `deref_mut`, so that `#print axioms` lists it for every
declaration that depends on `deref_mut`. -/
axiom LusternaLib.refMutWriteDropped : True

/-- `<RefMut<'_, T> as DerefMut>::deref_mut`. Both back functions return `r`
unchanged, so writes through the result are dropped. -/
def core.cell.RefMut.Insts.CoreOpsDerefDerefMut.deref_mut {T : Type}  (r : core.cell.RefMut T) :
  Result (T × (T → core.cell.RefMut T) × (core.cell.RefMut T → core.cell.RefMut T)) :=
    have _ := LusternaLib.refMutWriteDropped
    .ok (r.val, fun _ => r, fun _ => r)
