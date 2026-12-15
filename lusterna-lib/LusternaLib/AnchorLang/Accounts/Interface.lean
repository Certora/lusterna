module
public import LusternaLib.SolanaProgram.AccountInfo
public import LusternaLib.AnchorLang.Lib

/-!
# `anchor_lang::accounts::interface::Interface`

`Interface` of the `anchor-lang` stub of `lusterna-stubs`, with the name
Aeneas gives it, as the `AccountInfo` of the account, and its
`AsRef<AccountInfo>`, `Deref` and `Key` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::interface::Interface`. -/
structure anchor_lang.accounts.interface.Interface (T : Type _) where
  /-- The account. -/
  info : solana_program.account_info.AccountInfo

/-- `<Interface<T> as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface.Interface.Insts.CoreCloneClone.clone {T : Type _}
    (_corecloneCloneInst : core.clone.Clone T)
    (self : anchor_lang.accounts.interface.Interface T) :
    Result (anchor_lang.accounts.interface.Interface T) :=
  .ok self

/-- `<Interface<T> as Key>::key`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface.Interface.Insts.Anchor_langKey.key {T : Type _}
    (_anchor_langAccountDeserializeInst : anchor_lang.AccountDeserialize T)
    (self : anchor_lang.accounts.interface.Interface T) : Result solana_program.pubkey.Pubkey :=
  .ok self.info.key

/-- `<Interface<T> as AsRef<AccountInfo>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface.Interface.Insts.CoreConvertAsRefAccountInfo.as_ref
    {T : Type _} (self : anchor_lang.accounts.interface.Interface T) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<Interface<T> as Deref>::deref`. -/
@[simp, step_simps]
def anchor_lang.accounts.interface.Interface.Insts.CoreOpsDerefDerefAccountInfo.deref
    {T : Type _} (self : anchor_lang.accounts.interface.Interface T) :
    Result solana_program.account_info.AccountInfo :=
  .ok self.info
