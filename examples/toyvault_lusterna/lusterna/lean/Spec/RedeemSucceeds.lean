import Extraction.Funs
import LusternaSpec
import Spec.VaultSolvent

/-!
# Shares can always be redeemed (property 3)

On a solvent vault, `redeem(shares)` succeeds for every amount up to the
shares of the vault. Uses `Solvent` from `Spec/VaultSolvent.lean`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.VaultSolvent

namespace Spec.RedeemSucceeds

@[lusterna 3 "Shares can always be redeemed"]
theorem redeem_succeeds
    -- Inputs
    (v : state.Vault) (shares : U64)
    -- Preconditions
    (h_solvent : Solvent v)
    (h_shares : shares.val ≤ v.shares.val) :
    -- Statement
    operations.Vault.redeem v shares ⦃ (res, _v') =>
      match res with
      | .Ok _ => True
      | .Err _ => False ⦄ := by
  sorry

end Spec.RedeemSucceeds
