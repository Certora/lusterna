module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo

/-!
# `anchor_lang::accounts::unchecked_account::UncheckedAccount`

`UncheckedAccount` of the `anchor-lang` stub of `lusterna-stubs`, with the
name Aeneas gives it, as the `AccountInfo` of the account, and its
`AsRef<AccountInfo>`, `Deref` and `Key` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::unchecked_account::UncheckedAccount`. -/
structure anchor_lang.accounts.unchecked_account.UncheckedAccount where
  /-- The account. -/
  info : solana_program.account_info.AccountInfo

/-- `<UncheckedAccount as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.accounts.unchecked_account.UncheckedAccount.Insts.CoreCloneClone.clone
    (self : anchor_lang.accounts.unchecked_account.UncheckedAccount) :
    Result anchor_lang.accounts.unchecked_account.UncheckedAccount :=
  .ok self

/-- `<UncheckedAccount as AsRef<AccountInfo>>::as_ref`. -/
@[simp, step_simps]
def
    anchor_lang.accounts.unchecked_account.UncheckedAccount.Insts.CoreConvertAsRefAccountInfo.as_ref
    (self : anchor_lang.accounts.unchecked_account.UncheckedAccount) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<UncheckedAccount as Deref>::deref`. -/
@[simp, step_simps]
def
    anchor_lang.accounts.unchecked_account.UncheckedAccount.Insts.CoreOpsDerefDerefAccountInfo.deref
    (self : anchor_lang.accounts.unchecked_account.UncheckedAccount) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<UncheckedAccount as Key>::key`. -/
@[simp, step_simps]
def anchor_lang.accounts.unchecked_account.UncheckedAccount.Insts.Anchor_langKey.key
    (self : anchor_lang.accounts.unchecked_account.UncheckedAccount) :
    Result solana_program.pubkey.Pubkey :=
  .ok self.info.key
