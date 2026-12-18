module
public import LusternaLib.SolanaProgramOption
public import LusternaLib.SolanaPubkey
public import LusternaLib.SolanaSdkIds

/-!
# `spl_token_2022::state`

`Mint`, `Account` and `AccountState` of the `spl-token-2022` stub of
`lusterna-stubs`, with the names Aeneas gives them and their trait impls.
-/

@[expose] public section

open Aeneas Aeneas.Std

namespace spl_token_2022.state

/-- `spl_token_2022::state::AccountState`. -/
@[discriminant u8]
inductive AccountState where
  | Uninitialized : AccountState
  | Initialized : AccountState
  | Frozen : AccountState
deriving DecidableEq

/-- `spl_token_2022::state::Mint`. -/
structure Mint where
  mint_authority : solana_program_option.COption solana_pubkey.Pubkey
  supply : Std.U64
  decimals : Std.U8
  is_initialized : Bool
  freeze_authority : solana_program_option.COption solana_pubkey.Pubkey
deriving DecidableEq

/-- `spl_token_2022::state::Account`. -/
structure Account where
  mint : solana_pubkey.Pubkey
  owner : solana_pubkey.Pubkey
  amount : Std.U64
  delegate : solana_program_option.COption solana_pubkey.Pubkey
  state : AccountState
  is_native : solana_program_option.COption Std.U64
  delegated_amount : Std.U64
  close_authority : solana_program_option.COption solana_pubkey.Pubkey
deriving DecidableEq

namespace AccountState

/-- `<AccountState as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : AccountState) : Result AccountState :=
  .ok self

/-- `<AccountState as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result AccountState :=
  .ok .Uninitialized

/-- `<AccountState as PartialEq>::eq`. -/
@[simp, step_simps]
def Insts.CoreCmpPartialEqAccountState.eq (a b : AccountState) : Result Bool :=
  .ok (decide (a = b))

end AccountState

namespace Mint

/-- `<Mint as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : Mint) : Result Mint :=
  .ok self

/-- `<Mint as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result Mint :=
  .ok ⟨.None, 0#u64, 0#u8, false, .None⟩

/-- `<Mint as PartialEq>::eq`. -/
@[simp, step_simps]
def Insts.CoreCmpPartialEqMint.eq (a b : Mint) : Result Bool :=
  .ok (decide (a = b))

end Mint

namespace Account

/-- `<Account as Clone>::clone`. -/
@[simp, step_simps]
def Insts.CoreCloneClone.clone (self : Account) : Result Account :=
  .ok self

/-- `<Account as Default>::default`. -/
@[simp, step_simps]
def Insts.CoreDefaultDefault.default : Result Account :=
  .ok ⟨⟨.zero⟩, ⟨.zero⟩, 0#u64, .None, .Uninitialized, .None, 0#u64, .None⟩

/-- `<Account as PartialEq>::eq`. -/
@[simp, step_simps]
def Insts.CoreCmpPartialEqAccount.eq (a b : Account) : Result Bool :=
  .ok (decide (a = b))

/-- `Account::is_frozen`. -/
@[simp, step_simps]
def is_frozen (self : Account) : Result Bool :=
  .ok (decide (self.state = .Frozen))

/-- `Account::is_native`. -/
@[simp, step_simps]
def impl.is_native (self : Account) : Result Bool :=
  solana_program_option.COption.is_some self.is_native

/-- `Account::is_owned_by_system_program_or_incinerator`. -/
@[simp, step_simps]
def is_owned_by_system_program_or_incinerator (self : Account) : Result Bool := do
  let system ← solana_sdk_ids.system_program.check_id self.owner
  let incinerator ← solana_sdk_ids.incinerator.check_id self.owner
  .ok (system || incinerator)

end Account

end spl_token_2022.state
