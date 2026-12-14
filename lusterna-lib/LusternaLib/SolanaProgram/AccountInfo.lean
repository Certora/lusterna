module
public import LusternaLib.Alloc.Rc
public import LusternaLib.Core.Cell
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.ProgramError

/-!
# `solana_program::account_info::{AccountInfo, Lamports, Data, Ref, RefMut}`

`AccountInfo`, `Lamports` and `Data` of the `solana-program` stub of
`lusterna-stubs`, with the names and the fields Aeneas gives them, and the
methods of `AccountInfo`. `AccountInfo` holds its lamports and data in an
`Rc<RefCell<_>>`. The model does not track borrows, so the `try_borrow_*`
methods never fail.

`Ref` and `RefMut` are the guards that the `try_borrow_*` methods of
`AccountInfo` return in the stub, with the names Aeneas gives them. A guard
holds the borrowed value, and a write through `deref_mut` changes the value in
the guard.

The methods of `AccountInfo` take `&self`, so Aeneas gives them no back
function, and they return no new `AccountInfo`. The model therefore drops
these writes:

* a write through the guard of `try_borrow_mut_lamports` or
  `try_borrow_mut_data` does not reach the `AccountInfo`;
* `assign` does not change `owner`;
* `realloc` does not change the length of `data`.

Each of these four methods uses `LusternaLib.refMutWriteDropped`, so
`#print axioms` lists it for every declaration that depends on one of them.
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

namespace solana_program.account_info.AccountInfo

/-- `AccountInfo::lamports`. -/
def impl.lamports (a : solana_program.account_info.AccountInfo) : Result U64 :=
  .ok a.lamports.val.val

/-- `AccountInfo::data_len`. -/
def data_len (a : solana_program.account_info.AccountInfo) : Result Usize :=
  .ok (alloc.vec.Vec.len a.data.val.val)

/-- `AccountInfo::data_is_empty`. -/
def data_is_empty (a : solana_program.account_info.AccountInfo) : Result Bool :=
  alloc.vec.Vec.is_empty a.data.val.val

/-- `AccountInfo::try_borrow_lamports`. -/
def try_borrow_lamports (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.Ref solana_program.account_info.Lamports)
      solana_program.program_error.ProgramError) :=
  .ok (.Ok ⟨a.lamports.val.val⟩)

/-- `AccountInfo::try_borrow_mut_lamports`. -/
def try_borrow_mut_lamports (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.RefMut solana_program.account_info.Lamports)
      solana_program.program_error.ProgramError) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (.Ok ⟨a.lamports.val.val⟩)

/-- `AccountInfo::try_borrow_data`. -/
def try_borrow_data (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.Ref solana_program.account_info.Data)
      solana_program.program_error.ProgramError) :=
  .ok (.Ok ⟨a.data.val.val⟩)

/-- `AccountInfo::try_borrow_mut_data`. -/
def try_borrow_mut_data (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.RefMut solana_program.account_info.Data)
      solana_program.program_error.ProgramError) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (.Ok ⟨a.data.val.val⟩)

/-- `AccountInfo::assign`. The new owner is dropped. -/
def assign (_a : solana_program.account_info.AccountInfo)
    (_new_owner : solana_program.pubkey.Pubkey) : Result Unit :=
  have _ := LusternaLib.refMutWriteDropped
  .ok ()

/-- `AccountInfo::realloc`. It never fails, and the new length is dropped. -/
def realloc (_a : solana_program.account_info.AccountInfo) (_new_len : Usize)
    (_zero_init : Bool) :
    Result (core.result.Result Unit solana_program.program_error.ProgramError) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (.Ok ())

@[step] theorem impl.lamports_spec (a : solana_program.account_info.AccountInfo) :
    impl.lamports a ⦃ v => v = a.lamports.val.val ⦄ := by
  simp [impl.lamports]

@[step] theorem data_len_spec (a : solana_program.account_info.AccountInfo) :
    data_len a ⦃ n => n.val = a.data.val.val.length ⦄ := by
  simp [data_len]

@[step] theorem data_is_empty_spec (a : solana_program.account_info.AccountInfo) :
    data_is_empty a ⦃ b => b = (a.data.val.val.length = 0) ⦄ := by
  simp [data_is_empty, alloc.vec.Vec.is_empty]

@[step] theorem try_borrow_lamports_spec (a : solana_program.account_info.AccountInfo) :
    try_borrow_lamports a ⦃ r => r = .Ok ⟨a.lamports.val.val⟩ ⦄ := by
  simp [try_borrow_lamports]

@[step] theorem try_borrow_mut_lamports_spec (a : solana_program.account_info.AccountInfo) :
    try_borrow_mut_lamports a ⦃ r => r = .Ok ⟨a.lamports.val.val⟩ ⦄ := by
  simp [try_borrow_mut_lamports]

@[step] theorem try_borrow_data_spec (a : solana_program.account_info.AccountInfo) :
    try_borrow_data a ⦃ r => r = .Ok ⟨a.data.val.val⟩ ⦄ := by
  simp [try_borrow_data]

@[step] theorem try_borrow_mut_data_spec (a : solana_program.account_info.AccountInfo) :
    try_borrow_mut_data a ⦃ r => r = .Ok ⟨a.data.val.val⟩ ⦄ := by
  simp [try_borrow_mut_data]

@[step] theorem assign_spec (a : solana_program.account_info.AccountInfo)
    (new_owner : solana_program.pubkey.Pubkey) :
    assign a new_owner ⦃ _ => True ⦄ := by
  simp [assign]

@[step] theorem realloc_spec (a : solana_program.account_info.AccountInfo) (new_len : Usize)
    (zero_init : Bool) :
    realloc a new_len zero_init ⦃ r => r = .Ok () ⦄ := by
  simp [realloc]

/-- `<AccountInfo as AsRef<AccountInfo>>::as_ref`. -/
def Insts.CoreConvertAsRefAccountInfo.as_ref (a : solana_program.account_info.AccountInfo) :
    Result solana_program.account_info.AccountInfo :=
  .ok a

@[step] theorem Insts.CoreConvertAsRefAccountInfo.as_ref_spec
    (a : solana_program.account_info.AccountInfo) :
    Insts.CoreConvertAsRefAccountInfo.as_ref a ⦃ r => r = a ⦄ := by
  simp [Insts.CoreConvertAsRefAccountInfo.as_ref]

end solana_program.account_info.AccountInfo

/-- `<Lamports as Deref>::deref`. -/
def solana_program.account_info.Lamports.Insts.CoreOpsDerefDerefU64.deref
    (l : solana_program.account_info.Lamports) : Result U64 :=
  .ok l

/-- `<Lamports as DerefMut>::deref_mut`. The back function returns the new
value. -/
def solana_program.account_info.Lamports.Insts.CoreOpsDerefDerefMutU64.deref_mut
    (l : solana_program.account_info.Lamports) :
    Result (U64 × (U64 → solana_program.account_info.Lamports)) :=
  .ok (l, fun v => v)

/-- `<Data as Deref>::deref`. -/
def solana_program.account_info.Data.Insts.CoreOpsDerefDerefSliceU8.deref
    (d : solana_program.account_info.Data) : Result (Slice U8) :=
  .ok (alloc.vec.Vec.deref d)

/-- `<Data as DerefMut>::deref_mut`. -/
def solana_program.account_info.Data.Insts.CoreOpsDerefDerefMutSliceU8.deref_mut
    (d : solana_program.account_info.Data) :
    Result (Slice U8 × (Slice U8 → solana_program.account_info.Data)) :=
  .ok (alloc.vec.Vec.deref_mut d)

/-- `solana_program::account_info::next_account_info`. -/
def solana_program.account_info.next_account_info {I : Type _}
    (inst : core.iter.traits.iterator.Iterator I solana_program.account_info.AccountInfo)
    (iter : I) :
    Result ((core.result.Result solana_program.account_info.AccountInfo
      solana_program.program_error.ProgramError) × I) := do
  let (o, iter1) ← inst.next iter
  let r ← core.option.Option.ok_or o solana_program.program_error.ProgramError.NotEnoughAccountKeys
  .ok (r, iter1)

@[step] theorem solana_program.account_info.Lamports.Insts.CoreOpsDerefDerefU64.deref_spec
    (l : solana_program.account_info.Lamports) :
    solana_program.account_info.Lamports.Insts.CoreOpsDerefDerefU64.deref l ⦃ v => v = l ⦄ := by
  simp [solana_program.account_info.Lamports.Insts.CoreOpsDerefDerefU64.deref]

@[step] theorem solana_program.account_info.Lamports.Insts.CoreOpsDerefDerefMutU64.deref_mut_spec
    (l : solana_program.account_info.Lamports) :
    solana_program.account_info.Lamports.Insts.CoreOpsDerefDerefMutU64.deref_mut l
    ⦃ p => p.1 = l ∧ ∀ v, p.2 v = v ⦄ := by
  simp [solana_program.account_info.Lamports.Insts.CoreOpsDerefDerefMutU64.deref_mut]

@[step] theorem solana_program.account_info.Data.Insts.CoreOpsDerefDerefSliceU8.deref_spec
    (d : solana_program.account_info.Data) :
    solana_program.account_info.Data.Insts.CoreOpsDerefDerefSliceU8.deref d
    ⦃ s => s.val = d.val ⦄ := by
  simp [solana_program.account_info.Data.Insts.CoreOpsDerefDerefSliceU8.deref,
    alloc.vec.Vec.deref]

@[step] theorem solana_program.account_info.Data.Insts.CoreOpsDerefDerefMutSliceU8.deref_mut_spec
    (d : solana_program.account_info.Data) :
    solana_program.account_info.Data.Insts.CoreOpsDerefDerefMutSliceU8.deref_mut d
    ⦃ p => p.1.val = d.val ∧ ∀ s, (p.2 s).val = s.val ⦄ := by
  simp only [solana_program.account_info.Data.Insts.CoreOpsDerefDerefMutSliceU8.deref_mut,
    alloc.vec.Vec.deref_mut, WP.spec_ok]
  exact ⟨rfl, fun _ => rfl⟩

/-- `next_account_info` on the iterator of a slice. -/
@[step] theorem solana_program.account_info.next_account_info_spec
    (it : core.slice.iter.Iter solana_program.account_info.AccountInfo) :
    solana_program.account_info.next_account_info
      (core.iter.traits.iterator.IteratorSliceIter solana_program.account_info.AccountInfo) it
    ⦃ p => if h : it.i < it.slice.len then
        p = (.Ok it.slice[it.i], { it with i := it.i + 1 })
      else p = (.Err .NotEnoughAccountKeys, it) ⦄ := by
  simp only [solana_program.account_info.next_account_info,
    core.slice.iter.IteratorSliceIter.next]
  split <;> simp [core.option.Option.ok_or, *]
