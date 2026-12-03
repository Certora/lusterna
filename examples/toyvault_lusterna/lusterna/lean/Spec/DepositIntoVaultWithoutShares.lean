import Extraction.Funs
import LusternaSpec
import Spec.VaultIsSolvent

/-!
# Deposit into a vault without shares (property 4)

The theorem that `Vault::deposit(assets)` on a solvent vault with no shares,
with `assets > 0` and `vault.assets + assets ≤ u64::MAX`, does not fail and
issues at least one share. Uses `Solvent` from `Spec.VaultIsSolvent`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.VaultIsSolvent

namespace Spec.DepositIntoVaultWithoutShares

@[lusterna 4 "Deposit into a vault without shares"]
theorem deposit_without_shares_issues_shares
    -- Inputs
    (v : state.Vault) (assets : U64)
    -- Preconditions
    (h_solvent : Solvent v)
    (h_no_shares : v.shares.val = 0)
    (h_assets_pos : 0 < assets.val)
    (h_no_overflow : v.assets.val + assets.val ≤ U64.max) :
    -- Statement
    state.Vault.deposit v assets ⦃ (res, _v') =>
      match res with
      | .Ok issued => 1 ≤ issued.val
      | .Err _ => False ⦄ := by
  sorry

end Spec.DepositIntoVaultWithoutShares
