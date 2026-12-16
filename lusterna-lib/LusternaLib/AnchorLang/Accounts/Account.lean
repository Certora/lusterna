module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.AnchorLang.Lib

/-!
# `anchor_lang::accounts::account::Account`

`Account` of the `anchor-lang` stub of `lusterna-stubs`, with the name Aeneas
gives it, as the value that the data of the account holds and the
`AccountInfo` of the account, with `reload`, `try_from`, `into_inner`,
`set_inner` and its `Clone`,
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

/-- The result of `Account::reload` and the account after it. The value is
hidden, so a proof cannot know the data that `reload` reads, except that calls
on the same account return the same result. -/
opaque anchor_lang.accounts.account.Account.reload.result {T : Type _}
    (self : anchor_lang.accounts.account.Account T) :
    core.result.Result Unit anchor_lang.error.Error × anchor_lang.accounts.account.Account T :=
  (.Ok (), self)

/-- `Account::reload`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.reload {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T) :
    Result (core.result.Result Unit anchor_lang.error.Error ×
      anchor_lang.accounts.account.Account T) :=
  .ok (anchor_lang.accounts.account.Account.reload.result self)

/-- The result of `Account::try_from`. The value is hidden, so a proof cannot
know whether the account has the owner and the data of a `T`, except that
calls on the same `AccountInfo` return the same result. -/
opaque anchor_lang.accounts.account.Account.try_from.result {T : Type _}
    (info : solana_program.account_info.AccountInfo) :
    core.result.Result (anchor_lang.accounts.account.Account T) anchor_lang.error.Error :=
  .Err (.ProgramError
    { program_error := .InvalidAccountData, error_origin := none, compared_values := none })

/-- `Account::try_from`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.try_from {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_OwnerInst : anchor_lang.Owner T)
    (_corecloneCloneInst : core.clone.Clone T)
    (info : solana_program.account_info.AccountInfo) :
    Result (core.result.Result (anchor_lang.accounts.account.Account T)
      anchor_lang.error.Error) :=
  .ok (anchor_lang.accounts.account.Account.try_from.result info)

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

/-- `<Account<T> as AccountsClose>::close`. The lamports that it moves and the
data that it clears are dropped. -/
@[step_simps]
def anchor_lang.accounts.account.Account.Insts.Anchor_langAccountsClose.close {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T)
    (sol_destination : solana_program.account_info.AccountInfo) :
    Result (core.result.Result Unit anchor_lang.error.Error) :=
  have _ := LusternaLib.refMutWriteDropped
  .ok (anchor_lang.AccountsClose.close.result self sol_destination)

/-- `<Account<T> as Key>::key`. -/
@[simp, step_simps]
def anchor_lang.accounts.account.Account.Insts.Anchor_langKey.key {T : Type _}
    (_AccountSerializeInst : anchor_lang.AccountSerialize T)
    (_AccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.account.Account T) : Result solana_program.pubkey.Pubkey :=
  .ok self.info.key
