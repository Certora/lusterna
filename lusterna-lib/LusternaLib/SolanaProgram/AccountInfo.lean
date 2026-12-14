module
public import LusternaLib.Alloc.Rc
public import LusternaLib.Core.Cell
public import LusternaLib.SolanaProgram.Pubkey

/-!
# `solana_program::account_info::{AccountInfo, Lamports, Data, Ref, RefMut}`

`AccountInfo`, `Lamports` and `Data` of the `solana-program` stub of
`lusterna-stubs`, with the names and the fields Aeneas gives them.

`Ref` and `RefMut` are the guards that the `try_borrow_*` methods of
`AccountInfo` return in the stub, with the names Aeneas gives them. A guard holds the borrowed value, and a write through `deref_mut` changes the
value in the guard. `try_borrow_mut_lamports` and `try_borrow_mut_data` take
`&self`, so Aeneas gives them no back function, and no write reaches the
`AccountInfo`.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

/-- `solana_program::account_info::Lamports`. -/
@[reducible]
def solana_program.account_info.Lamports := Std.U64

/-- `solana_program::account_info::Data`. -/
@[reducible]
def solana_program.account_info.Data := alloc.vec.Vec Std.U8

/-- `solana_program::account_info::AccountInfo`. -/
structure solana_program.account_info.AccountInfo where
  key : solana_program.pubkey.Pubkey
  lamports : alloc.rcs.rc.Rc (core.cell.RefCell solana_program.account_info.Lamports)
  data : alloc.rcs.rc.Rc (core.cell.RefCell solana_program.account_info.Data)
  owner : solana_program.pubkey.Pubkey
  rent_epoch : Std.U64
  is_signer : Bool
  is_writable : Bool
  executable : Bool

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
