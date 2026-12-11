module
public import Aeneas

/-!
# `solana_program::account_info::{Ref, RefMut}`

The guards that the `try_borrow_*` methods of `AccountInfo` return in the
`solana-program` stub of `lusterna-stubs`, with the names Aeneas gives them.
A guard holds the borrowed value, and a write through `deref_mut` changes the
value in the guard. `try_borrow_mut_lamports` and `try_borrow_mut_data` take
`&self`, so Aeneas gives them no back function, and no write reaches the
`AccountInfo`.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

/-- `solana_program::account_info::Ref<'_, T>`. -/
structure solana_program.account_info.Ref (T : Type) where
  /-- The borrowed value. -/
  val : T

/-- `solana_program::account_info::RefMut<'_, T>`. -/
structure solana_program.account_info.RefMut (T : Type) where
  /-- The borrowed value. -/
  val : T

/-- `<Ref<'_, T> as Deref>::deref`. -/
def solana_program.account_info.Ref.Insts.CoreOpsDerefDeref.deref {T : Type}
    (r : solana_program.account_info.Ref T) : Result T := .ok r.val

/-- `<RefMut<'_, T> as Deref>::deref`. -/
def solana_program.account_info.RefMut.Insts.CoreOpsDerefDeref.deref {T : Type}
    (r : solana_program.account_info.RefMut T) : Result T := .ok r.val

/-- `<RefMut<'_, T> as DerefMut>::deref_mut`. The back function puts the new
value into the guard. -/
def solana_program.account_info.RefMut.Insts.CoreOpsDerefDerefMut.deref_mut {T : Type}
    (r : solana_program.account_info.RefMut T) :
    Result (T × (T → solana_program.account_info.RefMut T)) :=
  .ok (r.val, fun v => ⟨v⟩)

@[step] theorem solana_program.account_info.Ref.Insts.CoreOpsDerefDeref.deref_spec {T : Type}
    (r : solana_program.account_info.Ref T) :
    solana_program.account_info.Ref.Insts.CoreOpsDerefDeref.deref r ⦃ v => v = r.val ⦄ := by
  simp [solana_program.account_info.Ref.Insts.CoreOpsDerefDeref.deref]

@[step] theorem solana_program.account_info.RefMut.Insts.CoreOpsDerefDeref.deref_spec {T : Type}
    (r : solana_program.account_info.RefMut T) :
    solana_program.account_info.RefMut.Insts.CoreOpsDerefDeref.deref r ⦃ v => v = r.val ⦄ := by
  simp [solana_program.account_info.RefMut.Insts.CoreOpsDerefDeref.deref]

@[step] theorem solana_program.account_info.RefMut.Insts.CoreOpsDerefDerefMut.deref_mut_spec
    {T : Type} (r : solana_program.account_info.RefMut T) :
    solana_program.account_info.RefMut.Insts.CoreOpsDerefDerefMut.deref_mut r
    ⦃ p => p.1 = r.val ∧ ∀ v, (p.2 v).val = v ⦄ := by
  simp [solana_program.account_info.RefMut.Insts.CoreOpsDerefDerefMut.deref_mut]
