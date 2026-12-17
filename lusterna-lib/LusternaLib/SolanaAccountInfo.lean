module
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.SolanaPubkey
public import LusternaLib.SolanaProgramError

/-!
# `solana_account_info::{AccountInfo, Lamports, Data, Ref, RefMut}`

The items of the `solana-account-info` stub of `lusterna-stubs` with the names
Aeneas gives them. The types, and the functions without a `ProgramError` in
their type, are those of `solana_program::account_info` in
`LusternaLib.SolanaProgram.AccountInfo` under the name of
`solana_account_info`. The functions with a `ProgramError` in their type are
defined here, because they return `solana_program_error::ProgramError`.

The model drops the same writes as `LusternaLib.SolanaProgram.AccountInfo`:
those through the guard of `try_borrow_mut_lamports` or `try_borrow_mut_data`,
the new owner of `assign`, and the new length of `realloc` and `resize`.

The model does not track borrows, so the `try_borrow_*` methods never fail.
The result of `realloc` and of `resize` is hidden.
-/

@[expose] public section

open Aeneas Aeneas.Std WP

namespace solana_account_info

/- `solana_account_info::{AccountInfo, Lamports, Data, Ref, RefMut}`. -/
export solana_program.account_info (AccountInfo Lamports Data Ref RefMut)

namespace Ref

/- `<Ref<'_, T> as Deref>::deref`. -/
export solana_program.account_info.Ref (Insts.CoreOpsDerefDeref.deref)

end Ref

namespace RefMut

/- `<RefMut<'_, T> as Deref>::deref` and `<RefMut<'_, T> as DerefMut>::deref_mut`. -/
export solana_program.account_info.RefMut (
  Insts.CoreOpsDerefDeref.deref
  Insts.CoreOpsDerefDerefMut.deref_mut)

end RefMut

namespace Lamports

/- `<Lamports as Deref>::deref` and `<Lamports as DerefMut>::deref_mut`. -/
export solana_program.account_info.Lamports (
  Insts.CoreOpsDerefDerefU64.deref
  Insts.CoreOpsDerefDerefMutU64.deref_mut)

end Lamports

namespace Data

/- `<Data as Deref>::deref` and `<Data as DerefMut>::deref_mut`. -/
export solana_program.account_info.Data (
  Insts.CoreOpsDerefDerefSliceU8.deref
  Insts.CoreOpsDerefDerefMutSliceU8.deref_mut)

end Data

namespace AccountInfo

/- The functions and trait impls of `solana_account_info::AccountInfo` without
a `ProgramError` in their type. -/
export solana_program.account_info.AccountInfo (
  Insts.CoreCloneClone.clone
  Insts.CoreConvertAsRefAccountInfo.as_ref
  impl.lamports
  data_len
  data_is_empty
  assign)

/-- `AccountInfo::try_borrow_lamports`. -/
@[simp, step_simps]
def try_borrow_lamports (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.Ref solana_program.account_info.Lamports)
      solana_program_error.ProgramError) :=
  .ok (.Ok ⟨a.lamports.val.val⟩)

/-- `AccountInfo::try_borrow_mut_lamports`. -/
def try_borrow_mut_lamports (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.RefMut solana_program.account_info.Lamports)
      solana_program_error.ProgramError) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (.Ok ⟨a.lamports.val.val⟩)

/-- `AccountInfo::try_borrow_data`. -/
@[simp, step_simps]
def try_borrow_data (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.Ref solana_program.account_info.Data)
      solana_program_error.ProgramError) :=
  .ok (.Ok ⟨a.data.val.val⟩)

/-- `AccountInfo::try_borrow_mut_data`. -/
def try_borrow_mut_data (a : solana_program.account_info.AccountInfo) :
    Result (core.result.Result
      (solana_program.account_info.RefMut solana_program.account_info.Data)
      solana_program_error.ProgramError) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (.Ok ⟨a.data.val.val⟩)

/-- The result of `AccountInfo::realloc`. The value is hidden, so a proof
cannot know whether the call succeeds, except that calls with the same
arguments return the same result. -/
opaque realloc.result : solana_program.account_info.AccountInfo → Usize → Bool →
    core.result.Result Unit solana_program_error.ProgramError :=
  fun _ _ _ => .Ok ()

/-- `AccountInfo::realloc`. The new length is dropped. -/
def realloc (a : solana_program.account_info.AccountInfo) (new_len : Usize)
    (zero_init : Bool) :
    Result (core.result.Result Unit solana_program_error.ProgramError) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (realloc.result a new_len zero_init)

/-- The result of `AccountInfo::resize`. The value is hidden, so a proof cannot
know whether the call succeeds, except that calls with the same arguments
return the same result. -/
opaque resize.result : solana_program.account_info.AccountInfo → Usize →
    core.result.Result Unit solana_program_error.ProgramError :=
  fun _ _ => .Ok ()

/-- `AccountInfo::resize`. The new length is dropped. -/
def resize (a : solana_program.account_info.AccountInfo) (new_len : Usize) :
    Result (core.result.Result Unit solana_program_error.ProgramError) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (resize.result a new_len)

@[step] theorem try_borrow_mut_lamports_spec (a : solana_program.account_info.AccountInfo) :
    try_borrow_mut_lamports a ⦃ r => r = .Ok ⟨a.lamports.val.val⟩ ⦄ := by
  simp [try_borrow_mut_lamports]

@[step] theorem try_borrow_mut_data_spec (a : solana_program.account_info.AccountInfo) :
    try_borrow_mut_data a ⦃ r => r = .Ok ⟨a.data.val.val⟩ ⦄ := by
  simp [try_borrow_mut_data]

@[step] theorem realloc_spec (a : solana_program.account_info.AccountInfo) (new_len : Usize)
    (zero_init : Bool) :
    realloc a new_len zero_init ⦃ r => r = realloc.result a new_len zero_init ⦄ := by
  simp [realloc]

@[step] theorem resize_spec (a : solana_program.account_info.AccountInfo) (new_len : Usize) :
    resize a new_len ⦃ r => r = resize.result a new_len ⦄ := by
  simp [resize]

end AccountInfo

/-- `solana_account_info::next_account_info`. -/
def next_account_info {I : Type _}
    (inst : core.iter.traits.iterator.Iterator I solana_program.account_info.AccountInfo)
    (iter : I) :
    Result ((core.result.Result solana_program.account_info.AccountInfo
      solana_program_error.ProgramError) × I) := do
  let (o, iter1) ← inst.next iter
  let r ← core.option.Option.ok_or o solana_program_error.ProgramError.NotEnoughAccountKeys
  .ok (r, iter1)

/-- `next_account_info` on the iterator of a slice. -/
@[step] theorem next_account_info_spec
    (it : core.slice.iter.Iter solana_program.account_info.AccountInfo) :
    next_account_info
      (core.iter.traits.iterator.IteratorSliceIter solana_program.account_info.AccountInfo) it
    ⦃ p => if h : it.i < it.slice.len then
        p = (.Ok it.slice[it.i], { it with i := it.i + 1 })
      else p = (.Err .NotEnoughAccountKeys, it) ⦄ := by
  simp only [next_account_info, core.slice.iter.IteratorSliceIter.next]
  split <;> simp [core.option.Option.ok_or, *]

end solana_account_info
