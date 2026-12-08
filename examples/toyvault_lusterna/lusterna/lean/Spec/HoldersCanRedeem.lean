import Extraction.Funs
import LusternaSpec
import Spec.HoldersCanRedeemAux

/-!
Property 5, "Holders can always redeem": on a vault with
`shares <= assets`, `redeem` of any `0 < shares <= vault.shares` neither
panics nor returns an error, whatever the blocklist holds. Used by the
prove stage.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.HoldersCanRedeem

@[lusterna 5 "Holders can always redeem"]
theorem redeem_succeeds
    -- Inputs
    (v : state.Vault) (shares : U64)
    -- Preconditions
    (h_solvent : v.shares.val ≤ v.assets.val)
    (h_pos : 0 < shares.val)
    (h_le : shares.val ≤ v.shares.val) :
    -- Statement
    operations.Vault.redeem v shares ⦃ (res, _v') =>
      match res with
      | .Ok _ => True
      | .Err _ => False ⦄ := by
  have hS0 : v.shares.val ≠ 0 := by omega
  have hA : v.assets.val ≤ U64.max := by scalar_tac
  -- the assets paid out are at most the vault's assets
  have hdiv : shares.val * v.assets.val / v.shares.val ≤ v.assets.val := by
    rw [Nat.mul_comm]
    exact Spec.Lemmas.Vault.mul_div_le_self _ _ _ h_le
  unfold operations.Vault.redeem
  step with Spec.HoldersCanRedeemAux.convert_shares_to_assets.ok_spec
    as ⟨r, q, hr, hq1, hq2⟩
  subst hr
  simp only [core.result.Result.Insts.CoreOpsTry.branch]
  step as ⟨o, ho⟩
  rcases o with _ | s'
  · simp only at ho; omega
  · simp only at ho
    simp only [core.option.Option.ok_or_some]
    have hpay : s'.val + q.val ≤ v.assets.val := by
      by_cases hSA : v.shares = v.assets
      · have := hq1 hSA
        subst this
        have := congrArg UScalar.val hSA
        omega
      · have := hq2 hSA
        have := Spec.Lemmas.Vault.redeem_bound shares.val v.shares.val v.assets.val h_le h_solvent
        omega
    step with Spec.HoldersCanRedeemAux.remove_assets.ok_spec as ⟨res, v', hres⟩
    subst hres
    simp

end Spec.HoldersCanRedeem
