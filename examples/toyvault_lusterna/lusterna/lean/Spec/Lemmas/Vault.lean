import Extraction.Funs
import LusternaSpec

/-!
`@[step]` theorems about the functions of the crate that the theorems of
several properties call: `math::mul_div_floor`, `Vault::convert_*`,
`Vault::is_solvent` and `Vault::remove_assets`, and about the library
functions that they call. Used by the property files under `Spec/`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.Lemmas.Vault

/-- `from_residual` of a `Result` always gives an `Err`. -/
@[step]
theorem from_residual.fspec {T E F : Type} (inst : core.convert.From F E)
    (r : core.result.Result Never E) :
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual T inst r
      ⦃ out => ∃ v, out = .Err v ⦄fail := by
  cases r with
  | Ok x => cases x
  | Err e =>
    simp only [core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual]
    apply fspec_bind (fspec_true _)
    intro v _
    simp

/-- `Option::ok_or`. -/
@[step]
theorem ok_or.spec {T E : Type} (o : Option T) (e : E) :
    core.option.Option.ok_or o e ⦃ r =>
      match o with
      | some v => r = .Ok v
      | none => r = .Err e ⦄ := by
  cases o <;> simp

/-- `u64::try_from(u128)`. -/
@[step]
theorem try_from_u128.spec (x : U128) :
    U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from x ⦃ r =>
      (x.val ≤ U64.max → ∃ y, r = .Ok y ∧ y.val = x.val) ∧
      (¬ x.val ≤ U64.max → r = .Err ()) ⦄ := by
  unfold U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from
  step*

/-- `map_err` with the closure of `mul_div_floor` keeps `Ok`. -/
@[step]
theorem mul_div_floor.map_err.spec
    (r : core.result.Result U64 core.num.error.TryFromIntError) :
    core.result.Result.map_err
      math.mul_div_floor.closure.Insts.CoreOpsFunctionFnOnceTupleTryFromIntErrorVaultError r ()
      ⦃ r2 => match r with
        | .Ok v => r2 = .Ok v
        | .Err _ => r2 = .Err error.VaultError.MathOverflow ⦄ := by
  cases r <;> simp [core.result.Result.map_err,
    math.mul_div_floor.closure.Insts.CoreOpsFunctionFnOnceTupleTryFromIntErrorVaultError.call_once]

/-- If `mul_div_floor a b c` returns `Ok q`, then `c ≠ 0` and `q = a * b / c`. -/
@[step]
theorem mul_div_floor.fspec (a b c : U64) :
    math.mul_div_floor a b c ⦃ r =>
      ∀ q, r = .Ok q → c.val ≠ 0 ∧ q.val = a.val * b.val / c.val ⦄fail := by
  unfold math.mul_div_floor
  step*
  have hcf : cf = .Continue val := by assumption
  have hcf1 : cf1 = .Continue val1 := by assumption
  simp only [fspec_ok]
  intro q hq
  cases hq
  rcases o with _ | z
  · simp only at r_post
    subst r_post
    simp_all
  · simp only at o_post r_post
    subst r_post
    simp only [hcf, core.ops.control_flow.ControlFlow.Continue.injEq] at cf_post
    subst cf_post
    have hp : product.val = a.val * b.val := by
      have ha : a.val < 2 ^ 64 := by scalar_tac
      have hb : b.val < 2 ^ 64 := by scalar_tac
      have hab : a.val * b.val < 2 ^ 128 := by
        calc a.val * b.val < 2 ^ 64 * 2 ^ 64 := Nat.mul_lt_mul'' ha hb
          _ = 2 ^ 128 := by norm_num
      rw [product_post, U128.wrapping_mul_val_eq, i_post, i1_post,
        U64.cast_U128_val_eq, U64.cast_U128_val_eq]
      exact Nat.mod_eq_of_lt (by simpa [U128.size, U128.numBits] using hab)
    have hi2 : i2.val = c.val := by rw [i2_post, U64.cast_U128_val_eq]
    rcases r1 with y | e
    · simp only at r2_post
      subst r2_post
      simp only [hcf1, core.ops.control_flow.ControlFlow.Continue.injEq] at cf1_post
      subst cf1_post
      by_cases hle : val.val ≤ U64.max
      · obtain ⟨y', hy', hyv⟩ := r1_post hle
        simp only [core.result.Result.Ok.injEq] at hy'
        subst hy'
        refine ⟨?_, ?_⟩
        · rw [← hi2]; exact o_post.1
        · rw [hyv, o_post.2.1, hp, hi2]
      · have := r1_post1 hle
        simp at this
    · simp only at r2_post
      subst r2_post
      have h : cf1 = .Break (.Err error.VaultError.MathOverflow) := cf1_post
      rw [hcf1] at h
      cases h

/-- If `convert_assets_to_shares` returns `Ok q`, then `q = assets` while shares and
assets are equal, and `q = assets * shares / vault_assets` otherwise. -/
@[step]
theorem convert_assets_to_shares.fspec (v : state.Vault) (assets : U64) :
    operations.Vault.convert_assets_to_shares v assets ⦃ r =>
      ∀ q, r = .Ok q →
        (v.shares = v.assets ∧ q = assets) ∨
        (v.shares ≠ v.assets ∧ v.assets.val ≠ 0 ∧
          q.val = assets.val * v.shares.val / v.assets.val) ⦄fail := by
  unfold operations.Vault.convert_assets_to_shares
  split
  · simp_all
  · step as ⟨r, hr⟩
    rename_i hne q hq
    have := hr q hq
    right
    exact ⟨hne, this.1, this.2⟩

/-- If `convert_shares_to_assets` returns `Ok q`, then `q = shares` while shares and
assets are equal, and `q = shares * vault_assets / vault_shares` otherwise. -/
@[step]
theorem convert_shares_to_assets.fspec (v : state.Vault) (shares : U64) :
    operations.Vault.convert_shares_to_assets v shares ⦃ r =>
      ∀ q, r = .Ok q →
        (v.shares = v.assets ∧ q = shares) ∨
        (v.shares ≠ v.assets ∧ v.shares.val ≠ 0 ∧
          q.val = shares.val * v.assets.val / v.shares.val) ⦄fail := by
  unfold operations.Vault.convert_shares_to_assets
  split
  · simp_all
  · step as ⟨r, hr⟩
    rename_i hne q hq
    have := hr q hq
    right
    exact ⟨hne, this.1, this.2⟩

/-- `is_solvent` says whether `shares ≤ assets`. -/
@[step]
theorem is_solvent.spec (v : state.Vault) :
    operations.Vault.is_solvent v ⦃ b => (b = true ↔ v.shares.val ≤ v.assets.val) ⦄ := by
  unfold operations.Vault.is_solvent
  simp

#step_skip error.VaultError.name core.convert.IntoFrom.into
  U32.Insts.CoreConvertFromVaultError.from
  alloc.string.ToString.Blanket.to_string
  anchor_lang.error.Error.Insts.CoreConvertFromAnchorError.from

/-- If `remove_assets` succeeds, it took `assets` from `vault.assets`, the vault is
solvent afterwards, and the other fields are unchanged. -/
@[step]
theorem remove_assets.fspec (v : state.Vault) (assets : U64) :
    operations.Vault.remove_assets v assets ⦃ (res, v') =>
      match res with
      | .Ok _ =>
        v'.assets.val + assets.val = v.assets.val ∧ v'.shares.val ≤ v'.assets.val ∧
        v'.shares = v.shares ∧ v'.admin = v.admin ∧ v'.blocked = v.blocked ∧
        v'.num_blocked = v.num_blocked
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.remove_assets
  step*
  all_goals simp only [fspec_ok]
  all_goals (rcases o with _ | z <;> simp_all)

#step_skip operations.Vault.is_blocked

/-- `Result::branch`, in the form that the proofs below use: `Continue v` comes from
`Ok v`. -/
@[step]
theorem branch.cont_spec {T E : Type} (r : core.result.Result T E) :
    core.result.Result.Insts.CoreOpsTry.branch r ⦃ cf =>
      ∀ v, cf = .Continue v → r = .Ok v ⦄ := by
  cases r <;> simp [core.result.Result.Insts.CoreOpsTry.branch]

/-- `Option::ok_or`, in the form that the proofs below use: `Ok v` comes from
`some v`. -/
@[step]
theorem ok_or.ok_spec {T E : Type} (o : Option T) (e : E) :
    core.option.Option.ok_or o e ⦃ r => ∀ v, r = .Ok v → o = some v ⦄ := by
  cases o <;> simp

/-- If `deposit` succeeds with `minted`, it added `minted` to the shares and `assets` to
the assets, `minted` is the value of `convert_assets_to_shares`, and the other fields
are unchanged. -/
@[step]
theorem deposit.fspec (v : state.Vault) (address : solana_program.pubkey.Pubkey)
    (assets : U64) :
    operations.Vault.deposit v address assets ⦃ (res, v') =>
      match res with
      | .Ok m =>
        v'.shares.val = v.shares.val + m.val ∧ v'.assets.val = v.assets.val + assets.val ∧
        v'.admin = v.admin ∧ v'.blocked = v.blocked ∧ v'.num_blocked = v.num_blocked ∧
        0 < m.val ∧ 0 < assets.val ∧
        ((v.shares = v.assets ∧ m = assets) ∨
         (v.shares ≠ v.assets ∧ v.assets.val ≠ 0 ∧
           m.val = assets.val * v.shares.val / v.assets.val))
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.deposit
  step*
  all_goals simp only [fspec_ok]
  all_goals try trivial
  all_goals simp_all

/-- If `redeem` succeeds with `paid`, it took `shares` from the shares and `paid` from
the assets, the vault is solvent afterwards, `paid` is the value of
`convert_shares_to_assets`, and the other fields are unchanged. -/
@[step]
theorem redeem.fspec (v : state.Vault) (shares : U64) :
    operations.Vault.redeem v shares ⦃ (res, v') =>
      match res with
      | .Ok p =>
        v'.shares.val + shares.val = v.shares.val ∧ v'.assets.val + p.val = v.assets.val ∧
        v'.shares.val ≤ v'.assets.val ∧
        v'.admin = v.admin ∧ v'.blocked = v.blocked ∧ v'.num_blocked = v.num_blocked ∧
        ((v.shares = v.assets ∧ p = shares) ∨
         (v.shares ≠ v.assets ∧ v.shares.val ≠ 0 ∧
           p.val = shares.val * v.assets.val / v.shares.val))
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.redeem
  step*
  all_goals simp only [fspec_ok]
  all_goals simp_all
  scalar_tac

/-- If `block` succeeds, it leaves the shares and the assets unchanged. -/
@[step]
theorem block.fspec (v : state.Vault) (address : solana_program.pubkey.Pubkey) :
    operations.Vault.block v address ⦃ (res, v') =>
      match res with
      | .Ok _ => v'.shares = v.shares ∧ v'.assets = v.assets
      | .Err _ => True ⦄fail := by
  have hmax : (state.MAX_BLOCKED).val = 8 := by unfold state.MAX_BLOCKED; rfl
  unfold operations.Vault.block
  step*
  all_goals simp_all

/-- If `add_rewards` succeeds, it added `assets` to the assets and left the shares
unchanged. -/
@[step]
theorem add_rewards.fspec (v : state.Vault) (assets : U64) :
    operations.Vault.add_rewards v assets ⦃ (res, v') =>
      match res with
      | .Ok _ => v'.shares = v.shares ∧ v'.assets.val = v.assets.val + assets.val
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.add_rewards
  step*
  all_goals simp only [fspec_ok]
  all_goals try trivial
  all_goals simp_all

/-! ## Arithmetic of the conversions -/

/-- Converting at a rate `s / a ≤ 1` does not give more than the input. -/
theorem mul_div_le_self (x s a : Nat) (h : s ≤ a) : x * s / a ≤ x := by
  rcases Nat.eq_zero_or_pos a with ha | ha
  · simp [ha]
  · exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm a x]; exact Nat.mul_le_mul_left x h)

/-- Redeeming `x ≤ s` of `s` shares for `x * a / s` of `a ≥ s` assets leaves at least as
many assets as shares. -/
theorem redeem_bound (x s a : Nat) (hx : x ≤ s) (hs : s ≤ a) :
    x * a / s + s ≤ a + x := by
  rcases Nat.eq_zero_or_pos s with h0 | h0
  · subst h0; simp at hx; subst hx; simp
  · obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hs
    have : x * (s + d) / s ≤ x + d := by
      apply Nat.div_le_of_le_mul
      have : x * d ≤ s * d := Nat.mul_le_mul_right d hx
      nlinarith
    omega

end Spec.Lemmas.Vault
