module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo

/-!
# `anchor_lang::accounts::sysvar::Sysvar`

`Sysvar` of the `anchor-lang` stub of `lusterna-stubs`, with the name Aeneas
gives it, as the `AccountInfo` of the account and the sysvar that its data
holds.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `anchor_lang::accounts::sysvar::Sysvar`. -/
structure anchor_lang.accounts.sysvar.Sysvar (T : Type _) where
  /-- The account. -/
  info : solana_program.account_info.AccountInfo
  /-- The sysvar that the data of the account holds. -/
  account : T
