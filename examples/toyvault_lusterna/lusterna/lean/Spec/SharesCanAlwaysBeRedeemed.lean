import Extraction.Funs
import LusternaSpec
import Spec.VaultIsSolvent

/-!
# Shares can always be redeemed (property 3)

The theorem that `Vault::redeem(shares)` on a solvent vault succeeds for every
`shares` up to the shares of the vault. Uses `Solvent` from
`Spec.VaultIsSolvent`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.VaultIsSolvent

namespace Spec.SharesCanAlwaysBeRedeemed

@[lusterna 3 "Shares can always be redeemed"]
theorem redeem_succeeds
    -- Inputs
    (v : state.Vault) (shares : U64)
    -- Preconditions
    (h_solvent : Solvent v)
    (h_shares : shares.val ≤ v.shares.val) :
    -- Statement
    state.Vault.redeem v shares ⦃ (res, _v') =>
      match res with
      | .Ok _ => True
      | .Err _ => False ⦄ := by
  sorry

end Spec.SharesCanAlwaysBeRedeemed
