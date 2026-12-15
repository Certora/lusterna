module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo

/-!
# `anchor_lang::accounts::system_account::SystemAccount`

`SystemAccount` of the `anchor-lang` stub of `lusterna-stubs`, with the name
Aeneas gives it, as the `AccountInfo` of the account, and its
`AsRef<AccountInfo>`, `Deref` and `Key` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::system_account::SystemAccount`. -/
structure anchor_lang.accounts.system_account.SystemAccount where
  /-- The account. -/
  info : solana_program.account_info.AccountInfo

/-- `<SystemAccount as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.accounts.system_account.SystemAccount.Insts.CoreCloneClone.clone
    (self : anchor_lang.accounts.system_account.SystemAccount) :
    Result anchor_lang.accounts.system_account.SystemAccount :=
  .ok self

/-- `<SystemAccount as AsRef<AccountInfo>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.system_account.SystemAccount.Insts.CoreConvertAsRefAccountInfo.as_ref
    (self : anchor_lang.accounts.system_account.SystemAccount) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<SystemAccount as Deref>::deref`. -/
@[simp, step_simps]
def anchor_lang.accounts.system_account.SystemAccount.Insts.CoreOpsDerefDerefAccountInfo.deref
    (self : anchor_lang.accounts.system_account.SystemAccount) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<SystemAccount as Key>::key`. -/
@[simp, step_simps]
def anchor_lang.accounts.system_account.SystemAccount.Insts.Anchor_langKey.key
    (self : anchor_lang.accounts.system_account.SystemAccount) :
    Result solana_program.pubkey.Pubkey :=
  .ok self.info.key
