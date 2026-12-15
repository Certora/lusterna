module
public import LusternaLib.SolanaProgram.AccountInfo

/-!
# `anchor_lang::accounts::program::Program`

`Program` of the `anchor-lang` stub of `lusterna-stubs`, with the name Aeneas
gives it, as the `AccountInfo` of the account, and its `AsRef<AccountInfo>`
and `Deref` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::program::Program`. -/
structure anchor_lang.accounts.program.Program (T : Type _) where
  /-- The account. -/
  info : solana_program.account_info.AccountInfo

/-- `<Program<T> as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.accounts.program.Program.Insts.CoreCloneClone.clone {T : Type _}
    (_corecloneCloneInst : core.clone.Clone T) (self : anchor_lang.accounts.program.Program T) :
    Result (anchor_lang.accounts.program.Program T) :=
  .ok self

/-- `<Program<T> as AsRef<AccountInfo>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.program.Program.Insts.CoreConvertAsRefAccountInfo.as_ref {T : Type _}
    (self : anchor_lang.accounts.program.Program T) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<Program<T> as Deref>::deref`. -/
@[simp, step_simps]
def anchor_lang.accounts.program.Program.Insts.CoreOpsDerefDerefAccountInfo.deref {T : Type _}
    (self : anchor_lang.accounts.program.Program T) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info
