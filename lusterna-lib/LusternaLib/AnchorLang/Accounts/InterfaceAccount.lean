module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.AnchorLang.Lib
public import LusternaLib.AnchorLang.Accounts.Account

/-!
# `anchor_lang::accounts::interface_account::InterfaceAccount`

`InterfaceAccount` of the `anchor-lang` stub of `lusterna-stubs`, with the
name Aeneas gives it, as an `Account` and the owner of the account, with
`into_inner`, `set_inner` and its `Clone`, `AsRef<AccountInfo>`, `AsRef<T>`,
`Deref`, `DerefMut` and `Key` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::interface_account::InterfaceAccount`. -/
structure anchor_lang.accounts.interface_account.InterfaceAccount (T : Type _) where
  /-- The account and the value that its data holds. -/
  account : anchor_lang.accounts.account.Account T
  /-- The owner of the account. -/
  owner : solana_program.pubkey.Pubkey

/-- `<InterfaceAccount<T> as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface_account.InterfaceAccount.Insts.CoreCloneClone.clone
    {T : Type _} (corecloneCloneInst : core.clone.Clone T)
    (AccountSerializeInst : anchor_lang.AccountSerialize T)
    (AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (corecloneCloneInst1 : core.clone.Clone T)
    (self : anchor_lang.accounts.interface_account.InterfaceAccount T) :
    Result (anchor_lang.accounts.interface_account.InterfaceAccount T) := do
  let account ← anchor_lang.accounts.account.Account.Insts.CoreCloneClone.clone
    corecloneCloneInst AccountSerializeInst AccountDeserializeInst corecloneCloneInst1
    self.account
  .ok { self with account }

/-- `InterfaceAccount::into_inner`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface_account.InterfaceAccount.into_inner {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.interface_account.InterfaceAccount T) : Result T :=
  .ok self.account.account

/-- `InterfaceAccount::set_inner`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface_account.InterfaceAccount.set_inner {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.interface_account.InterfaceAccount T) (inner : T) :
    Result (anchor_lang.accounts.interface_account.InterfaceAccount T) :=
  .ok { self with account := { self.account with account := inner } }

/-- `<InterfaceAccount<T> as AsRef<AccountInfo>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface_account.InterfaceAccount.Insts.CoreConvertAsRefAccountInfo.as_ref
    {T : Type _} (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.interface_account.InterfaceAccount T) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.account.info

/-- `<InterfaceAccount<T> as AsRef<T>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface_account.InterfaceAccount.Insts.CoreConvertAsRef.as_ref
    {T : Type _} (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.interface_account.InterfaceAccount T) : Result T :=
  .ok self.account.account

/-- `<InterfaceAccount<T> as Deref>::deref`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface_account.InterfaceAccount.Insts.CoreOpsDerefDeref.deref
    {T : Type _} (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.interface_account.InterfaceAccount T) : Result T :=
  .ok self.account.account

/-- `<InterfaceAccount<T> as DerefMut>::deref_mut`. The back function puts the
new value into `self`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface_account.InterfaceAccount.Insts.CoreOpsDerefDerefMut.deref_mut
    {T : Type _} (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.interface_account.InterfaceAccount T) :
    Result (T × (T → anchor_lang.accounts.interface_account.InterfaceAccount T)) :=
  .ok (self.account.account,
    fun account => { self with account := { self.account with account } })

/-- `<InterfaceAccount<T> as AccountsClose>::close`. The lamports that it moves
and the data that it clears are dropped. -/
@[step_simps]
def anchor_lang.accounts.interface_account.InterfaceAccount.Insts.Anchor_langAccountsClose.close
    {T : Type _} (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.interface_account.InterfaceAccount T)
    (sol_destination : solana_program.account_info.AccountInfo) :
    Result (core.result.Result Unit anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (anchor_lang.AccountsClose.close.result self sol_destination)

/-- `<InterfaceAccount<T> as Key>::key`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface_account.InterfaceAccount.Insts.Anchor_langKey.key
    {T : Type _} (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.interface_account.InterfaceAccount T) :
    Result solana_program.pubkey.Pubkey :=
  .ok self.account.info.key
