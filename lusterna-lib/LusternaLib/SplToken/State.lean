module
public import LusternaLib.SplToken2022.State

/-!
# `spl_token::state`

`Mint`, `Account` and `AccountState` of the `spl-token` stub of
`lusterna-stubs`, with the names Aeneas gives them and their trait impls. Each
one is the item of `spl_token_2022::state` in `LusternaLib.SplToken2022.State`
under the name of `spl_token`.
-/

@[expose] public section

namespace spl_token.state

/- `spl_token::state::{Mint, Account, AccountState}`. -/
export spl_token_2022.state (Mint Account AccountState)

namespace AccountState

/- The variants and the trait impls of `spl_token::state::AccountState`. -/
export spl_token_2022.state.AccountState (
  Uninitialized Initialized Frozen
  Insts.CoreCloneClone.clone
  Insts.CoreDefaultDefault.default
  Insts.CoreCmpPartialEqAccountState.eq)

end AccountState

namespace Mint

/- The trait impls of `spl_token::state::Mint`. -/
export spl_token_2022.state.Mint (
  Insts.CoreCloneClone.clone
  Insts.CoreDefaultDefault.default
  Insts.CoreCmpPartialEqMint.eq)

end Mint

namespace Account

/- The functions and trait impls of `spl_token::state::Account`. -/
export spl_token_2022.state.Account (
  Insts.CoreCloneClone.clone
  Insts.CoreDefaultDefault.default
  Insts.CoreCmpPartialEqAccount.eq
  is_frozen
  impl.is_native
  is_owned_by_system_program_or_incinerator)

end Account

end spl_token.state
