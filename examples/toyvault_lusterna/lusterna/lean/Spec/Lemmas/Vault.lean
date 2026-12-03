import Extraction.Funs
import LusternaSpec

/-!
# `@[step]` theorems about the functions of `Vault` and `mul_div_floor`

`⦄fail` theorems about `math.mul_div_floor`, the conversions of `Vault`,
`Vault::is_solvent` and `Vault::remove_assets`, and about the library
functions that they call. The theorems of the properties 1, 2 and 5 use them.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.Lemmas.Vault

@[step]
theorem ok_or.fspec {T E : Type} (o : Option T) (e : E) :
    core.option.Option.ok_or o e ⦃ r =>
      match o with
      | some v => r = .Ok v
      | none => r = .Err e ⦄fail := by
  cases o <;> simp

@[step]
theorem from_residual.fspec (T : Type) {E F : Type} (inst : core.convert.From F E)
    (r : core.result.Result Never E) :
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual T inst r
      ⦃ out => ∃ v, out = .Err v ⦄fail := by
  cases r with
  | Ok x => cases x
  | Err e =>
    simp only [core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual]
    exact fspec_bind (fspec_true _) (fun v _ => by simp)

@[step]
theorem map_err.fspec {T E F O : Type} (fn : core.ops.function.FnOnce O E F)
    (x : core.result.Result T E) (o : O) :
    core.result.Result.map_err fn x o ⦃ r =>
      match r with
      | .Ok v => x = .Ok v
      | .Err _ => True ⦄fail := by
  cases x with
  | Ok v => simp
  | Err e =>
    simp only [core.result.Result.map_err_err]
    exact fspec_bind (fspec_true _) (fun v _ => by simp)

@[step]
theorem try_from_u128.fspec (x : U128) :
    U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from x ⦃ r =>
      match r with
      | .Ok y => y.val = x.val
      | .Err _ => True ⦄fail := by
  unfold U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from
  apply spec_fspec
  apply WP.spec_mono (core.num.tryFromUScalar.spec _ x)
  intro r ⟨h1, h2⟩
  by_cases h : x.val ≤ UScalar.max UScalarTy.U64
  · obtain ⟨y, rfl, hy⟩ := h1 h
    simpa using hy
  · rw [h2 h]; trivial

@[step]
theorem mul_div_floor.fspec (a b c : U64) :
    math.mul_div_floor a b c ⦃ r =>
      match r with
      | .Ok x => c.val ≠ 0 ∧ x.val = a.val * b.val / c.val
      | .Err _ => True ⦄fail := by
  unfold math.mul_div_floor
  step*
  simp only [fspec_ok]
  cases o with
  | none => simp_all
  | some z =>
    obtain ⟨hz0, hz, _⟩ := o_post
    subst r_post
    cases r2 with
    | Err e => simp_all
    | Ok w =>
      simp only at r2_post
      subst r2_post
      simp_all
      have ha : a.val < 2^64 := by scalar_tac
      have hb : b.val < 2^64 := by scalar_tac
      have hab : a.val * b.val < 2^64 * 2^64 := Nat.mul_lt_mul'' ha hb
      rw [Nat.mod_eq_of_lt (by simp [U128.size, U128.numBits]; omega)]

/-- A pro rata part of `x` is at most `x`. -/
theorem mul_div_le_self (x s a : Nat) (h : s ≤ a) : x * s / a ≤ x := by
  rcases Nat.eq_zero_or_pos a with ha | ha
  · simp [ha]
  · exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm a x]; exact Nat.mul_le_mul_left x h)

/-! The functions that build the errors of `VaultError`: no theorem needs their results. -/
#step_skip error.VaultError.name core.convert.IntoFrom.into
  U32.Insts.CoreConvertFromVaultError.from
  alloc.string.ToString.Blanket.to_string
  anchor_lang.error.Error.Insts.CoreConvertFromAnchorError.from

@[step]
theorem convert_assets_to_shares.fspec (v : state.Vault) (x : U64) :
    v.convert_assets_to_shares x ⦃ r =>
      match r with
      | .Ok y =>
        (v.shares.val = v.assets.val ∧ y = x) ∨
        (v.shares.val ≠ v.assets.val ∧ v.assets.val ≠ 0 ∧
          y.val = x.val * v.shares.val / v.assets.val)
      | .Err _ => True ⦄fail := by
  unfold state.Vault.convert_assets_to_shares
  split
  · rename_i h
    simp [h]
  · rename_i h
    step as ⟨r, hr⟩
    cases r with
    | Err e => simp
    | Ok y =>
      simp only at hr
      have : v.shares.val ≠ v.assets.val := fun h' => h (by scalar_tac)
      simp [this, hr]

@[step]
theorem convert_shares_to_assets.fspec (v : state.Vault) (x : U64) :
    v.convert_shares_to_assets x ⦃ r =>
      match r with
      | .Ok y =>
        (v.shares.val = v.assets.val ∧ y = x) ∨
        (v.shares.val ≠ v.assets.val ∧ v.shares.val ≠ 0 ∧
          y.val = x.val * v.assets.val / v.shares.val)
      | .Err _ => True ⦄fail := by
  unfold state.Vault.convert_shares_to_assets
  split
  · rename_i h
    simp [h]
  · rename_i h
    step as ⟨r, hr⟩
    cases r with
    | Err e => simp
    | Ok y =>
      simp only at hr
      have : v.shares.val ≠ v.assets.val := fun h' => h (by scalar_tac)
      simp [this, hr]

@[step]
theorem is_solvent.fspec (v : state.Vault) :
    v.is_solvent ⦃ b => (b = true ↔ v.shares.val ≤ v.assets.val) ⦄fail := by
  unfold state.Vault.is_solvent
  simp

@[step]
theorem remove_assets.fspec (v : state.Vault) (x : U64) :
    v.remove_assets x ⦃ (r, v') =>
      match r with
      | .Ok _ =>
        v'.shares = v.shares ∧ v'.assets.val + x.val = v.assets.val ∧
        v'.shares.val ≤ v'.assets.val
      | .Err _ => True ⦄fail := by
  unfold state.Vault.remove_assets
  step*
  all_goals (cases o <;> simp_all)

end Spec.Lemmas.Vault
