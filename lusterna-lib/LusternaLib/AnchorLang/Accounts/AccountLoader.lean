module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.AnchorLang.Lib

/-!
# `anchor_lang::accounts::account_loader::AccountLoader`

`AccountLoader` of the `anchor-lang` stub of `lusterna-stubs`, with the name
Aeneas gives it, as the value that the data of the account holds and the
`AccountInfo` of the account, and its `Clone`, `AsRef<AccountInfo>` and `Key`
impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::account_loader::AccountLoader`. -/
structure anchor_lang.accounts.account_loader.AccountLoader (T : Type _) where
  /-- The value that the data of the account holds. -/
  account : T
  /-- The account. -/
  info : solana_program.account_info.AccountInfo

/-- `<AccountLoader<T> as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.Insts.CoreCloneClone.clone {T : Type _}
    (_corecloneCloneInst : core.clone.Clone T)
    (_ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result (anchor_lang.accounts.account_loader.AccountLoader T) :=
  .ok self

/-- `<AccountLoader<T> as AsRef<AccountInfo>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.Insts.CoreConvertAsRefAccountInfo.as_ref
    {T : Type _} (_ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<AccountLoader<T> as Key>::key`. -/
@[simp, step_simps]
def anchor_lang.accounts.account_loader.AccountLoader.Insts.Anchor_langKey.key {T : Type _}
    (_ZeroCopyInst : anchor_lang.ZeroCopy T) (_OwnerInst : anchor_lang.Owner T)
    (self : anchor_lang.accounts.account_loader.AccountLoader T) :
    Result solana_program.pubkey.Pubkey :=
  .ok self.info.key
