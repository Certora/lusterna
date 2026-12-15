module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.SolanaProgram.Sysvar

/-!
# `anchor_lang::accounts::sysvar::Sysvar`

`Sysvar` of the `anchor-lang` stub of `lusterna-stubs`, with the name Aeneas
gives it, as the `AccountInfo` of the account and the sysvar that its data
holds, and its `AsRef<AccountInfo>`, `Deref`, `DerefMut` and `Key` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::sysvar::Sysvar`. -/
structure anchor_lang.accounts.sysvar.Sysvar (T : Type _) where
  /-- The account. -/
  info : solana_program.account_info.AccountInfo
  /-- The sysvar that the data of the account holds. -/
  account : T

/-- `<Sysvar<T> as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.accounts.sysvar.Sysvar.Insts.CoreCloneClone.clone {T : Type _}
    (_solana_programsysvarSysvarInst : solana_program.sysvar.Sysvar T)
    (self : anchor_lang.accounts.sysvar.Sysvar T) :
    Result (anchor_lang.accounts.sysvar.Sysvar T) :=
  .ok self

/-- `<Sysvar<T> as AsRef<AccountInfo>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.sysvar.Sysvar.Insts.CoreConvertAsRefAccountInfo.as_ref {T : Type _}
    (_solana_programsysvarSysvarInst : solana_program.sysvar.Sysvar T)
    (self : anchor_lang.accounts.sysvar.Sysvar T) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<Sysvar<T> as Deref>::deref`. -/
@[simp, step_simps]
def anchor_lang.accounts.sysvar.Sysvar.Insts.CoreOpsDerefDeref.deref {T : Type _}
    (_solana_programsysvarSysvarInst : solana_program.sysvar.Sysvar T)
    (self : anchor_lang.accounts.sysvar.Sysvar T) : Result T :=
  .ok self.account

/-- `<Sysvar<T> as DerefMut>::deref_mut`. The back function puts the new
sysvar into `self`. -/
@[simp, step_simps]
def anchor_lang.accounts.sysvar.Sysvar.Insts.CoreOpsDerefDerefMut.deref_mut {T : Type _}
    (_solana_programsysvarSysvarInst : solana_program.sysvar.Sysvar T)
    (self : anchor_lang.accounts.sysvar.Sysvar T) :
    Result (T × (T → anchor_lang.accounts.sysvar.Sysvar T)) :=
  .ok (self.account, fun account => { self with account })

/-- `<Sysvar<T> as Key>::key`. -/
@[simp, step_simps]
def anchor_lang.accounts.sysvar.Sysvar.Insts.Anchor_langKey.key {T : Type _}
    (_solana_programsysvarSysvarInst : solana_program.sysvar.Sysvar T)
    (self : anchor_lang.accounts.sysvar.Sysvar T) : Result solana_program.pubkey.Pubkey :=
  .ok self.info.key
