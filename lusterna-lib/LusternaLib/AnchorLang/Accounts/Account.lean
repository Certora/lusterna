module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.AnchorLang.Lib

/-!
# `anchor_lang::accounts::account::Account`

`Account` of the `anchor-lang` stub of `lusterna-stubs`, with the name Aeneas
gives it, as the value that the data of the account holds and the
`AccountInfo` of the account, with `into_inner`, `set_inner` and its `Clone`,
`AsRef<AccountInfo>`, `AsRef<T>`, `Deref`, `DerefMut` and `Key` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::account::Account`. -/
structure anchor_lang.accounts.account.Account (T : Type _) where
  /-- The value that the data of the account holds. -/
  account : T
  /-- The account. -/
  info : solana_program.account_info.AccountInfo

/-- `<Account<T> as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.Insts.CoreCloneClone.clone {T : Type _}
    (corecloneCloneInst : core.clone.Clone T)
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst1 : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T) :
    Result (anchor_lang.accounts.account.Account T) := do
  let account ← corecloneCloneInst.clone self.account
  .ok { self with account }

/-- `Account::into_inner`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.into_inner {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T) : Result T :=
  .ok self.account

/-- `Account::set_inner`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.set_inner {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T) (inner : T) :
    Result (anchor_lang.accounts.account.Account T) :=
  .ok { self with account := inner }

/-- `<Account<T> as AsRef<AccountInfo>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.Insts.CoreConvertAsRefAccountInfo.as_ref {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<Account<T> as AsRef<T>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.Insts.CoreConvertAsRef.as_ref {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T) : Result T :=
  .ok self.account

/-- `<Account<T> as Deref>::deref`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.Insts.CoreOpsDerefDeref.deref {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T) : Result T :=
  .ok self.account

/-- `<Account<T> as DerefMut>::deref_mut`. The back function puts the new
value into `self`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.Insts.CoreOpsDerefDerefMut.deref_mut {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T) :
    Result (T × (T → anchor_lang.accounts.account.Account T)) :=
  .ok (self.account, fun account => { self with account })

/-- `<Account<T> as Key>::key`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.Insts.Anchor_langKey.key {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T) : Result solana_program.pubkey.Pubkey :=
  .ok self.info.key
