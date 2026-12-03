import Extraction.Funs
import LusternaSpec
import Spec.VaultIsSolvent
import Spec.Lemmas.Vault
import Spec.NoDilutionAux

/-!
# No dilution (property 2)

Theorems that a successful `Vault::deposit` or `Vault::redeem` on a solvent
vault does not decrease the assets per share:
`assets_before * shares_after ≤ assets_after * shares_before`.
Uses `Solvent` from `Spec.VaultIsSolvent`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.VaultIsSolvent

namespace Spec.NoDilution

@[lusterna 2 "No dilution"]
theorem deposit_no_dilution
    -- Inputs
    (v : state.Vault) (assets : U64)
    -- Preconditions
    (h_solvent : Solvent v) :
    -- Statement
    state.Vault.deposit v assets ⦃ (res, v') =>
      match res with
      | .Ok _ => v.assets.val * v'.shares.val ≤ v'.assets.val * v.shares.val
      | .Err _ => True ⦄fail := by
  unfold state.Vault.deposit
  step*
  all_goals simp_all
  cases r <;> cases o <;> cases o1 <;> simp_all
  apply Spec.NoDilutionAux.deposit_ratio
  rcases r_post with ⟨hsa, rfl⟩ | ⟨_, _, hy⟩
  · rw [hsa, Nat.mul_comm]
  · rw [hy]
    exact Nat.mul_div_le _ _

@[lusterna 2 "No dilution"]
theorem redeem_no_dilution
    -- Inputs
    (v : state.Vault) (shares : U64)
    -- Preconditions
    (h_solvent : Solvent v) :
    -- Statement
    state.Vault.redeem v shares ⦃ (res, v') =>
      match res with
      | .Ok _ => v.assets.val * v'.shares.val ≤ v'.assets.val * v.shares.val
      | .Err _ => True ⦄fail := by
  unfold state.Vault.redeem
  step*
  all_goals simp_all
  cases r2 <;> simp_all
  obtain ⟨h1, h2, _⟩ := r2_post
  cases r <;> cases o <;> simp_all
  refine Spec.NoDilutionAux.redeem_ratio _ _ shares.val _ _ _ (by omega) h2 ?_
  rcases r_post with ⟨hsa, rfl⟩ | ⟨_, _, hy⟩
  · rw [hsa, Nat.mul_comm]
  · rw [hy]
    exact Nat.div_mul_le_self _ _

end Spec.NoDilution
