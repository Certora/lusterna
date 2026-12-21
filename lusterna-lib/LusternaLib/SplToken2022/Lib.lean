module
public import LusternaLib.SolanaPubkey

/-!
# `spl_token_2022`

`ID`, `id` and `check_id` of the `spl-token-2022` stub of `lusterna-stubs`,
with the names Aeneas gives them.
-/

@[expose] public section

open Aeneas Aeneas.Std

namespace spl_token_2022

/-- `spl_token_2022::ID`, the key `TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb`. -/
@[simp, step_simps]
def ID : Result solana_pubkey.Pubkey :=
  .ok ⟨.ofNat 0x06ddf6e1ee758fde18425dbce46ccddab61afc4d83b90d27febdf928d8a18bfc⟩

/-- `spl_token_2022::id`. -/
@[simp, step_simps]
def id : Result solana_pubkey.Pubkey := ID

/-- `spl_token_2022::check_id`. -/
@[simp, step_simps]
def check_id (p : solana_pubkey.Pubkey) : Result Bool := do
  let id ← ID
  .ok (decide (p = id))

end spl_token_2022
