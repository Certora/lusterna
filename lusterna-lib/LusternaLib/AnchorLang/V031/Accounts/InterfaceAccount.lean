module
public import LusternaLib.AnchorLang.Accounts.InterfaceAccount
public import LusternaLib.AnchorLang.V031.Lib

/-!
# `anchor_lang::accounts::interface_account::InterfaceAccount` of `anchor-lang` 0.31 and 0.32

The items of `InterfaceAccount` that differ in other versions of
`anchor-lang`: its `AccountsClose` impl.
-/

@[expose] public section

open Aeneas Aeneas.Std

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
