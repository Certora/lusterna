module
public import LusternaLib.AnchorLang.Accounts.Account
public import LusternaLib.AnchorLang.V031.Lib

/-!
# `anchor_lang::accounts::account::Account` of `anchor-lang` 0.31 and 0.32

The items of `Account` that differ in other versions of `anchor-lang`:
`reload`, `try_from` and its `AccountsClose` impl.
-/

@[expose] public section

open Aeneas Aeneas.Std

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
