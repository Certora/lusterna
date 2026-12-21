module
public import LusternaLib.SplToken.Lib
public import LusternaLib.SplToken.State

/-!
# `anchor_spl::token`

`TokenAccount`, `Mint` and `Token` of the `anchor-spl` stub of
`lusterna-stubs`, with the names Aeneas gives them, and their impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

namespace anchor_spl.token

/-- `anchor_spl::token::TokenAccount`. -/
structure TokenAccount where
  account : spl_token.state.Account
deriving DecidableEq

namespace TokenAccount

/-- `TokenAccount::LEN`. -/
@[simp, step_simps]
def LEN : Result Usize := .ok 165#usize

/-- `<TokenAccount as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : TokenAccount) : Result TokenAccount :=
  .ok self

/-- `<TokenAccount as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result TokenAccount := do
  let account ← spl_token.state.Account.Insts.CoreDefaultDefault.default
  .ok ⟨account⟩

/-- `<TokenAccount as PartialEq>::eq`. -/
@[simp, step_simps]
def Insts.CoreCmpPartialEqTokenAccount.eq (a b : TokenAccount) : Result Bool :=
  .ok (decide (a = b))

/-- `<TokenAccount as Owner>::owner`: the id of the Token program. -/
@[simp, step_simps]
def Insts.Anchor_langOwner.owner : Result solana_pubkey.Pubkey :=
  spl_token.ID

/-- `<TokenAccount as Deref>::deref`. -/
@[simp, step_simps]
def Insts.CoreOpsDerefDerefAccount.deref (self : TokenAccount) :
    Result spl_token.state.Account :=
  .ok self.account

end TokenAccount

/-- `anchor_spl::token::Mint`. -/
structure Mint where
  mint : spl_token.state.Mint
deriving DecidableEq

namespace Mint

/-- `Mint::LEN`. -/
@[simp, step_simps]
def LEN : Result Usize := .ok 82#usize

/-- `<Mint as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : Mint) : Result Mint :=
  .ok self

/-- `<Mint as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result Mint := do
  let mint ← spl_token.state.Mint.Insts.CoreDefaultDefault.default
  .ok ⟨mint⟩

/-- `<Mint as PartialEq>::eq`. -/
@[simp, step_simps]
def Insts.CoreCmpPartialEqMint.eq (a b : Mint) : Result Bool :=
  .ok (decide (a = b))

/-- `<Mint as Owner>::owner`: the id of the Token program. -/
@[simp, step_simps]
def Insts.Anchor_langOwner.owner : Result solana_pubkey.Pubkey :=
  spl_token.ID

/-- `<Mint as Deref>::deref`. -/
@[simp, step_simps]
def Insts.CoreOpsDerefDerefMint.deref (self : Mint) : Result spl_token.state.Mint :=
  .ok self.mint

end Mint

/-- `anchor_spl::token::Token`. -/
structure Token where

namespace Token

/-- `<Token as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : Token) : Result Token :=
  .ok self

/-- `<Token as Id>::id`: the id of the Token program. -/
@[simp, step_simps]
def Insts.Anchor_langId.id : Result solana_pubkey.Pubkey :=
  spl_token.ID

end Token

end anchor_spl.token
