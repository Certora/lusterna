import Extraction.Funs
import LusternaSpec
import Spec.VaultIsSolvent
import Spec.Lemmas.Vault

/-!
# Redeem pays the pro rata assets (property 5)

The theorem that a successful `Vault::redeem(shares)` on a solvent vault with
shares returns `floor(shares * assets_before / shares_before)` assets, removes
exactly that amount from the vault's assets and exactly `shares` from its
shares. Uses `Solvent` from `Spec.VaultIsSolvent`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.VaultIsSolvent

namespace Spec.RedeemPaysProRata

@[lusterna 5 "Redeem pays the pro rata assets"]
theorem redeem_pays_pro_rata
    -- Inputs
    (v : state.Vault) (shares : U64)
    -- Preconditions
    (h_solvent : Solvent v)
    (h_has_shares : 0 < v.shares.val) :
    -- Statement
    state.Vault.redeem v shares ⦃ (res, v') =>
      match res with
      | .Ok paid =>
        paid.val = shares.val * v.assets.val / v.shares.val ∧
        v'.assets.val + paid.val = v.assets.val ∧
        v'.shares.val + shares.val = v.shares.val
      | .Err _ => True ⦄fail := by
  unfold state.Vault.redeem
  step*
  all_goals simp_all
  cases r2 <;> simp_all
  obtain ⟨h1, h2, _⟩ := r2_post
  cases r <;> cases o <;> simp_all
  rcases r_post with ⟨hsa, rfl⟩ | ⟨_, _, hy⟩
  · rw [← hsa, Nat.mul_div_cancel _ h_has_shares]
  · exact hy

end Spec.RedeemPaysProRata
