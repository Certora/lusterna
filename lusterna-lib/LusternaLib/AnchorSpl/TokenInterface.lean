module
public import LusternaLib.SplToken.Lib
public import LusternaLib.SplToken2022.Lib
public import LusternaLib.SplToken2022.State

/-!
# `anchor_spl::token_interface`

`TokenAccount`, `Mint` and `TokenInterface` of the `anchor-spl` stub of
`lusterna-stubs`, with the names Aeneas gives them, and their impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

namespace anchor_spl.token_interface

/-- The ids of the Token program and of the Token-2022 program. Not a Rust
item: the static `IDS` of the real crate, which `owners` and `ids` return. -/
def ids : Result (Slice solana_pubkey.Pubkey) := do
  let token ← spl_token.ID
  let token_2022 ← spl_token_2022.ID
  .ok (Slice.from [token, token_2022] (by scalar_tac))

/-- `anchor_spl::token_interface::TokenAccount`. -/
structure TokenAccount where
  account : spl_token_2022.state.Account
deriving DecidableEq

namespace TokenAccount

/-- `<TokenAccount as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : TokenAccount) : Result TokenAccount :=
  .ok self

/-- `<TokenAccount as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result TokenAccount := do
  let account ← spl_token_2022.state.Account.Insts.CoreDefaultDefault.default
  .ok ⟨account⟩

/-- `<TokenAccount as PartialEq>::eq`. -/
@[simp, step_simps]
def Insts.CoreCmpPartialEqTokenAccount.eq (a b : TokenAccount) : Result Bool :=
  .ok (decide (a = b))

/-- `<TokenAccount as Owners>::owners`: the ids of the Token program and of
the Token-2022 program. -/
@[simp, step_simps]
def Insts.Anchor_langOwners.owners : Result (Slice solana_pubkey.Pubkey) :=
  ids

/-- `<TokenAccount as Deref>::deref`. -/
@[simp, step_simps]
def Insts.CoreOpsDerefDerefAccount.deref (self : TokenAccount) :
    Result spl_token_2022.state.Account :=
  .ok self.account

end TokenAccount

/-- `anchor_spl::token_interface::Mint`. -/
structure Mint where
  mint : spl_token_2022.state.Mint
deriving DecidableEq

namespace Mint

/-- `<Mint as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : Mint) : Result Mint :=
  .ok self

/-- `<Mint as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result Mint := do
  let mint ← spl_token_2022.state.Mint.Insts.CoreDefaultDefault.default
  .ok ⟨mint⟩

/-- `<Mint as PartialEq>::eq`. -/
@[simp, step_simps]
def Insts.CoreCmpPartialEqMint.eq (a b : Mint) : Result Bool :=
  .ok (decide (a = b))

/-- `<Mint as Owners>::owners`: the ids of the Token program and of the
Token-2022 program. -/
@[simp, step_simps]
def Insts.Anchor_langOwners.owners : Result (Slice solana_pubkey.Pubkey) :=
  ids

/-- `<Mint as Deref>::deref`. -/
@[simp, step_simps]
def Insts.CoreOpsDerefDerefMint.deref (self : Mint) : Result spl_token_2022.state.Mint :=
  .ok self.mint

end Mint

/-- `anchor_spl::token_interface::TokenInterface`. -/
structure TokenInterface where

namespace TokenInterface

/-- `<TokenInterface as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : TokenInterface) : Result TokenInterface :=
  .ok self

/-- `<TokenInterface as Ids>::ids`: the ids of the Token program and of the
Token-2022 program. -/
@[simp, step_simps]
def Insts.Anchor_langIds.ids : Result (Slice solana_pubkey.Pubkey) :=
  anchor_spl.token_interface.ids

end TokenInterface

end anchor_spl.token_interface
