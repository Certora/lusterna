module
public import LusternaLib.SolanaProgram.Pubkey
public import LusternaLib.SolanaProgram.AccountInfo

/-!
# `anchor_lang::accounts::account_info`

The `Key` impl of `solana_program::account_info::AccountInfo` in the
`anchor-lang` stub of `lusterna-stubs`, with the name Aeneas gives it.
-/

@[expose] public section

open Aeneas Aeneas.Std

/-- `<AccountInfo as Key>::key`. -/
@[simp, step_simps]
def solana_program.account_info.AccountInfo.Insts.Anchor_langKey.key
    (self : solana_program.account_info.AccountInfo) : Result solana_program.pubkey.Pubkey :=
  .ok self.key
