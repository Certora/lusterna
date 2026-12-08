import Extraction.Funs
import LusternaSpec
import Spec.Lemmas.Vault

/-!
Total-correctness lemmas for property 5, "Holders can always redeem": under
the conditions of the property, `mul_div_floor`, `convert_shares_to_assets`
and `remove_assets` return `Ok`. Used by `Spec.HoldersCanRedeem`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.HoldersCanRedeemAux

/-- `mul_div_floor a b c` returns `Ok (a * b / c)` when `c ≠ 0` and the quotient fits
in a `u64`. -/
theorem mul_div_floor.ok_spec (a b c : U64) (hc : c.val ≠ 0)
    (hq : a.val * b.val / c.val ≤ U64.max) :
    math.mul_div_floor a b c ⦃ r => ∃ q, r = .Ok q ∧ q.val = a.val * b.val / c.val ⦄ := by
  unfold math.mul_div_floor
  step as ⟨i, hi⟩
  step as ⟨i1, hi1⟩
  step as ⟨product, hp⟩
  step as ⟨i2, hi2⟩
  step as ⟨o, ho⟩
  have hprod : product.val = a.val * b.val := by
    have ha : a.val < 2 ^ 64 := by scalar_tac
    have hb : b.val < 2 ^ 64 := by scalar_tac
    have hab : a.val * b.val < 2 ^ 128 := by
      calc a.val * b.val < 2 ^ 64 * 2 ^ 64 := Nat.mul_lt_mul'' ha hb
        _ = 2 ^ 128 := by norm_num
    rw [hp, U128.wrapping_mul_val_eq, hi, hi1, U64.cast_U128_val_eq, U64.cast_U128_val_eq]
    exact Nat.mod_eq_of_lt (by simpa [U128.size, U128.numBits] using hab)
  have hi2v : i2.val = c.val := by rw [hi2, U64.cast_U128_val_eq]
  rcases o with _ | z
  · simp only at ho; omega
  · simp only at ho
    obtain ⟨-, hz, -⟩ := ho
    rw [hprod, hi2v] at hz
    simp only [core.option.Option.ok_or_some, core.result.Result.Insts.CoreOpsTry.branch]
    step with Spec.Lemmas.Vault.try_from_u128.spec as ⟨r1, h1, _h1⟩
    obtain ⟨y, rfl, hy⟩ := h1 (by rw [hz]; exact hq)
    simp only [core.result.Result.map_err_ok]
    simp
    rw [hy, hz]

/-- `convert_shares_to_assets` returns `Ok` when, for unequal shares and assets, the
shares are not zero and the converted amount fits in a `u64`. -/
theorem convert_shares_to_assets.ok_spec (v : state.Vault) (shares : U64)
    (h : v.shares ≠ v.assets →
      v.shares.val ≠ 0 ∧ shares.val * v.assets.val / v.shares.val ≤ U64.max) :
    operations.Vault.convert_shares_to_assets v shares ⦃ r =>
      ∃ q, r = .Ok q ∧ (v.shares = v.assets → q = shares) ∧
        (v.shares ≠ v.assets → q.val = shares.val * v.assets.val / v.shares.val) ⦄ := by
  unfold operations.Vault.convert_shares_to_assets
  split
  · simp_all
  · rename_i hne
    obtain ⟨h0, hle⟩ := h hne
    step with mul_div_floor.ok_spec as ⟨r, q, hr, hq⟩
    exact ⟨q, hr, fun h => absurd h hne, fun _ => hq⟩

/-- `remove_assets` returns `Ok` when the vault has the assets and stays solvent. -/
theorem remove_assets.ok_spec (v : state.Vault) (assets : U64)
    (h : v.shares.val + assets.val ≤ v.assets.val) :
    operations.Vault.remove_assets v assets ⦃ (res, _v') => res = .Ok () ⦄ := by
  unfold operations.Vault.remove_assets
  step as ⟨o, ho⟩
  rcases o with _ | z
  · simp only at ho; omega
  · simp only at ho
    simp only [core.option.Option.ok_or_some, core.result.Result.Insts.CoreOpsTry.branch]
    step with Spec.Lemmas.Vault.is_solvent.spec as ⟨b, hb⟩
    have : b = true := hb.mpr (by omega)
    simp [this]

end Spec.HoldersCanRedeemAux
