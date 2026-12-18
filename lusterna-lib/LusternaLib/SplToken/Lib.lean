module
public import LusternaLib.SolanaPubkey

/-!
# `spl_token`

`ID`, `id` and `check_id` of the `spl-token` stub of `lusterna-stubs`, with
the names Aeneas gives them.
-/

@[expose] public section

open Aeneas Aeneas.Std

namespace spl_token

/-- `spl_token::ID`, the key `TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA`. -/
@[simp, step_simps]
def ID : Result solana_pubkey.Pubkey :=
  .ok ⟨.ofNat 0x06ddf6e1d765a193d9cbe146ceeb79ac1cb485ed5f5b37913a8cf5857eff00a9⟩

/-- `spl_token::id`. -/
@[simp, step_simps]
def id : Result solana_pubkey.Pubkey := ID

/-- `spl_token::check_id`. -/
@[simp, step_simps]
def check_id (p : solana_pubkey.Pubkey) : Result Bool := do
  let id ← ID
  .ok (decide (p = id))

end spl_token
