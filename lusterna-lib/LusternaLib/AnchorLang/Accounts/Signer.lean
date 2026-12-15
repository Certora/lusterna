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

open Aeneas Aeneas.Std WP

/-- `anchor_lang::accounts::signer::Signer`. -/
structure anchor_lang.accounts.signer.Signer where
  /-- The account. -/
  info : solana_program.account_info.AccountInfo

/-- `<Signer as AsRef<AccountInfo>>::as_ref`. -/
def anchor_lang.accounts.signer.Signer.Insts.CoreConvertAsRefAccountInfo.as_ref
    (self : anchor_lang.accounts.signer.Signer) : Result solana_program.account_info.AccountInfo :=
  .ok self.info

@[step] theorem anchor_lang.accounts.signer.Signer.Insts.CoreConvertAsRefAccountInfo.as_ref_spec
    (self : anchor_lang.accounts.signer.Signer) :
    anchor_lang.accounts.signer.Signer.Insts.CoreConvertAsRefAccountInfo.as_ref self
    ⦃ r => r = self.info ⦄ := by
  simp [anchor_lang.accounts.signer.Signer.Insts.CoreConvertAsRefAccountInfo.as_ref]

/-- `<Signer as Deref>::deref`. -/
def anchor_lang.accounts.signer.Signer.Insts.CoreOpsDerefDerefAccountInfo.deref
    (self : anchor_lang.accounts.signer.Signer) : Result solana_program.account_info.AccountInfo :=
  .ok self.info

@[step] theorem anchor_lang.accounts.signer.Signer.Insts.CoreOpsDerefDerefAccountInfo.deref_spec
    (self : anchor_lang.accounts.signer.Signer) :
    anchor_lang.accounts.signer.Signer.Insts.CoreOpsDerefDerefAccountInfo.deref self
    ⦃ r => r = self.info ⦄ := by
  simp [anchor_lang.accounts.signer.Signer.Insts.CoreOpsDerefDerefAccountInfo.deref]

/-- `<Signer as Key>::key`. -/
def anchor_lang.accounts.signer.Signer.Insts.Anchor_langKey.key
    (self : anchor_lang.accounts.signer.Signer) : Result solana_program.pubkey.Pubkey :=
  .ok self.info.key

@[step] theorem anchor_lang.accounts.signer.Signer.Insts.Anchor_langKey.key_spec
    (self : anchor_lang.accounts.signer.Signer) :
    anchor_lang.accounts.signer.Signer.Insts.Anchor_langKey.key self
    ⦃ r => r = self.info.key ⦄ := by
  simp [anchor_lang.accounts.signer.Signer.Insts.Anchor_langKey.key]
