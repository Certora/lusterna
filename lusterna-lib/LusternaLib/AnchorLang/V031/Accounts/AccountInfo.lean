module
public import LusternaLib.SolanaAccountInfo
public import LusternaLib.AnchorLang.Accounts.AccountInfo

/-!
# `anchor_lang::accounts::account_info` of `anchor-lang` 0.31 and 0.32

The `Key` impl of `solana_account_info::AccountInfo` in the `anchor-lang` 0.31
and 0.32 stubs of `lusterna-stubs`, with the name Aeneas gives it.
-/

@[expose] public section

namespace solana_account_info.AccountInfo

/- `<AccountInfo as Key>::key`. -/
export solana_program.account_info.AccountInfo (Insts.Anchor_langKey.key)

end solana_account_info.AccountInfo
