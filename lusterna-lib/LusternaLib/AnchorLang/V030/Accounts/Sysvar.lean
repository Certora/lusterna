module
public import LusternaLib.SolanaProgram.Sysvar
public import LusternaLib.AnchorLang.Accounts.Sysvar

/-!
# `anchor_lang::accounts::sysvar::Sysvar` of `anchor-lang` 0.30

The items of `Sysvar` that differ in other versions of `anchor-lang`: its
`Clone`, `AsRef<AccountInfo>`, `Deref`, `DerefMut` and `Key` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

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
