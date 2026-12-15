module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo

/-!
# `anchor_lang::accounts::signer::Signer`

`Signer` of the `anchor-lang` stub of `lusterna-stubs`, with the name Aeneas
gives it, as the `AccountInfo` of the account, and its `AsRef<AccountInfo>`,
`Deref` and `Key` impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::signer::Signer`. -/
structure anchor_lang.accounts.signer.Signer where
  /-- The account. -/
  info : solana_program.account_info.AccountInfo

/-- `<Signer as Clone>::clone`. -/
@[simp, step_simps]
def anchor_lang.accounts.signer.Signer.Insts.CoreCloneClone.clone
    (self : anchor_lang.accounts.signer.Signer) : Result anchor_lang.accounts.signer.Signer :=
  .ok self

/-- `<Signer as AsRef<AccountInfo>>::as_ref`. -/
@[simp, step_simps]
def anchor_lang.accounts.signer.Signer.Insts.CoreConvertAsRefAccountInfo.as_ref
    (self : anchor_lang.accounts.signer.Signer) : Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<Signer as Deref>::deref`. -/
@[simp, step_simps]
def anchor_lang.accounts.signer.Signer.Insts.CoreOpsDerefDerefAccountInfo.deref
    (self : anchor_lang.accounts.signer.Signer) : Result solana_program.account_info.AccountInfo :=
  .ok self.info

/-- `<Signer as Key>::key`. -/
@[simp, step_simps]
def anchor_lang.accounts.signer.Signer.Insts.Anchor_langKey.key
    (self : anchor_lang.accounts.signer.Signer) : Result solana_program.pubkey.Pubkey :=
  .ok self.info.key
