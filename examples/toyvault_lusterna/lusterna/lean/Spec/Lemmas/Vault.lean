import Extraction.Funs
import LusternaSpec

/-!
# `@[step]` theorems about the functions of `toyvault` that the vault operations call

Specifications of `mul_div_floor`, `From<VaultError>`, `is_blocked` (and its loop),
`is_solvent`, `convert_assets_to_shares`, `convert_shares_to_assets` and
`remove_assets`. The proofs of the properties in `Spec/VaultInvariants.lean`,
`Spec/NoDilution.lean`, `Spec/HoldersCanAlwaysExit.lean` and
`Spec/BlockedAddressCannotDeposit.lean` use them.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.Lemmas.Vault

/-- The conversion of a `VaultError` to an Anchor error always returns. -/
theorem from_ok (e : error.VaultError) :
    ∃ v, anchor_lang.error.Error.Insts.CoreConvertFromVaultError.from e = ok v := by
  cases e <;> simp [anchor_lang.error.Error.Insts.CoreConvertFromVaultError.from,
    anchor_lang.error.ERROR_CODE_OFFSET]

@[step]
theorem from_spec (e : error.VaultError) :
    anchor_lang.error.Error.Insts.CoreConvertFromVaultError.from e ⦃ _ => True ⦄ := by
  obtain ⟨v, hv⟩ := from_ok e
  simp [hv]

@[step]
theorem mul_div_floor_spec (a b c : U64) : math.mul_div_floor a b c ⦃ r =>
    (∀ x, r = .Ok x → c.val ≠ 0 ∧ x.val = a.val * b.val / c.val) ∧
    (c.val ≠ 0 → a.val * b.val / c.val ≤ U64.max → ∃ x, r = .Ok x) ⦄ := by
  unfold math.mul_div_floor
  step*
  have hp : product.val = a.val * b.val := by
    have : a.val * b.val < 2^128 := by
      have := a.hBounds; have := b.hBounds
      calc a.val * b.val < 2^64 * 2^64 := Nat.mul_lt_mul'' (by scalar_tac) (by scalar_tac)
        _ = 2^128 := by norm_num
    have ha : a.val < 340282366920938463463374607431768211456 := by scalar_tac
    have hb : b.val < 340282366920938463463374607431768211456 := by scalar_tac
    simp [product_post, i_post, i1_post, UScalar.cast_val_eq, Nat.mod_eq_of_lt ha,
      Nat.mod_eq_of_lt hb]
    exact Nat.mod_eq_of_lt (by simpa [U128.size, U128.numBits] using this)
  have hc : i2.val = c.val := by simp [i2_post]
  cases o with
  | none =>
    simp [core.option.Option.ok_or, core.result.Result.Insts.CoreOpsTry.branch,
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual,
      anchor_lang.error.Error.Insts.CoreConvertFromVaultError.from,
      anchor_lang.error.ERROR_CODE_OFFSET]
    simp_all
  | some z =>
    simp [core.option.Option.ok_or, core.result.Result.Insts.CoreOpsTry.branch]
    simp only [U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from, core.num.tryFromUScalar]
    simp at o_post
    obtain ⟨h1, h2, -⟩ := o_post
    split
    · rename_i hz
      simp
      refine ⟨by simpa [hc] using h1, ?_⟩
      rw [Nat.mod_eq_of_lt (by scalar_tac), h2, hp, hc]
    · rename_i hz
      simp [core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual,
        anchor_lang.error.Error.Insts.CoreConvertFromVaultError.from,
        anchor_lang.error.ERROR_CODE_OFFSET,
        math.mul_div_floor.closure.Insts.CoreOpsFunctionFnOnceTupleTryFromIntErrorVaultError.call_once]
      intro _
      rw [h2, hp, hc] at hz
      scalar_tac

@[step]
theorem is_blocked_loop_spec (a : Array solana_program.pubkey.Pubkey 8#usize)
  (address : solana_program.pubkey.Pubkey) (n : Std.Usize) (found : Bool)
  (i : Std.Usize) (hi : i.val ≤ 8)
  (hf : found = true ↔ ∃ k, k < i.val ∧ k < n.val ∧ a.val[k]? = some address) :
  operations.lusterna.is_blocked_lusterna_loop a address n found i ⦃ r =>
    r = true ↔ ∃ k, k < n.val ∧ k < 8 ∧ a.val[k]? = some address ⦄ := by
  unfold operations.lusterna.is_blocked_lusterna_loop
  apply loop.spec_decr_nat (fun p => 8 - p.2.val)
    (fun p => p.2.val ≤ 8 ∧ (p.1 = true ↔ ∃ k, k < p.2.val ∧ k < n.val ∧ a.val[k]? = some address))
  · rintro ⟨f, j⟩ ⟨hj, hfj⟩
    simp only at hj hfj
    unfold operations.lusterna.is_blocked_lusterna_loop.body
    simp only [state.MAX_BLOCKED]
    split
    · rename_i hjn
      split
      · rename_i hj8
        step*
        have hj8' : j.val < 8 := by scalar_tac
        have hjn' : j.val < n.val := by scalar_tac
        have hget : a.val[j.val]? = some p := by
          rw [p_post]; simp
        have hm : (j.val + 1) % Usize.size = j.val + 1 := by
          apply Nat.mod_eq_of_lt
          scalar_tac
        have hw : (j.wrapping_add 1#usize).val = j.val + 1 := by
          simp [hm]
        have key : (b = true ∨ f = true) ↔ ∃ k, k < j.val + 1 ∧ k < n.val ∧ a.val[k]? = some address := by
          rw [hfj, b_post]
          constructor
          · rintro (h | ⟨k, h1, h2, h3⟩)
            · exact ⟨j.val, by omega, hjn', by rw [hget, h]⟩
            · exact ⟨k, by omega, h2, h3⟩
          · rintro ⟨k, h1, h2, h3⟩
            by_cases hk : k = j.val
            · subst hk; left; rw [hget] at h3; exact Option.some.inj h3
            · right; exact ⟨k, by omega, h2, h3⟩
        by_cases hb : b = true
        · simp only [hb, ite_true, ite_false, Bool.false_eq_true, lift, bind_ok, WP.spec_ok, hw]
          refine ⟨by omega, ?_, by omega⟩
          exact iff_of_true trivial (key.mp (Or.inl hb))
        · simp only [hb, ite_true, ite_false, Bool.false_eq_true, lift, bind_ok, WP.spec_ok, hw]
          refine ⟨by omega, ?_, by omega⟩
          rw [← key]; simp [hb]
      · rename_i hj8
        have hj8' : 8 ≤ j.val := by scalar_tac
        simp only [WP.spec_ok]
        rw [hfj]
        constructor
        · rintro ⟨k, h1, h2, h3⟩; exact ⟨k, h2, by omega, h3⟩
        · rintro ⟨k, h1, h2, h3⟩; exact ⟨k, by omega, h1, h3⟩
    · rename_i hjn
      have hjn' : n.val ≤ j.val := by scalar_tac
      simp only [WP.spec_ok]
      rw [hfj]
      constructor
      · rintro ⟨k, h1, h2, h3⟩; exact ⟨k, h2, by omega, h3⟩
      · rintro ⟨k, h1, h2, h3⟩; exact ⟨k, by omega, h1, h3⟩
  · exact ⟨hi, hf⟩

@[step]
theorem is_blocked_spec (v : state.Vault) (address : solana_program.pubkey.Pubkey) :
    operations.Vault.is_blocked v address ⦃ r =>
      r = true ↔ ∃ k, k < (UScalar.cast .Usize v.num_blocked).val ∧ k < 8 ∧
        v.blocked.val[k]? = some address ⦄ := by
  unfold operations.Vault.is_blocked operations.lusterna.is_blocked_lusterna
  step*

@[step]
theorem is_solvent_spec (v : state.Vault) :
    operations.Vault.is_solvent v ⦃ b => b = true ↔ v.shares.val ≤ v.assets.val ⦄ := by
  unfold operations.Vault.is_solvent
  simp

@[step]
theorem convert_assets_to_shares_spec (v : state.Vault) (x : U64) :
    operations.Vault.convert_assets_to_shares v x ⦃ r =>
      (∀ y, r = .Ok y →
        (v.shares.val = v.assets.val → y.val = x.val) ∧
        (v.shares.val ≠ v.assets.val →
          v.assets.val ≠ 0 ∧ y.val = x.val * v.shares.val / v.assets.val)) ∧
      ((v.shares.val ≠ v.assets.val → v.assets.val ≠ 0 ∧
        x.val * v.shares.val / v.assets.val ≤ U64.max) → ∃ y, r = .Ok y) ⦄ := by
  unfold operations.Vault.convert_assets_to_shares
  split
  · rename_i h
    have h' : v.shares.val = v.assets.val := by rw [h]
    simp [h']
  · rename_i h
    have h' : v.shares.val ≠ v.assets.val := fun e => h (by scalar_tac)
    step as ⟨r, hr1, hr2⟩
    refine ⟨fun y hy => ⟨fun e => absurd e h', fun _ => hr1 y hy⟩, fun hpre => ?_⟩
    obtain ⟨hA, hle⟩ := hpre h'
    exact hr2 hA hle

@[step]
theorem convert_shares_to_assets_spec (v : state.Vault) (x : U64) :
    operations.Vault.convert_shares_to_assets v x ⦃ r =>
      (∀ y, r = .Ok y →
        (v.shares.val = v.assets.val → y.val = x.val) ∧
        (v.shares.val ≠ v.assets.val →
          v.shares.val ≠ 0 ∧ y.val = x.val * v.assets.val / v.shares.val)) ∧
      ((v.shares.val ≠ v.assets.val → v.shares.val ≠ 0 ∧
        x.val * v.assets.val / v.shares.val ≤ U64.max) → ∃ y, r = .Ok y) ⦄ := by
  unfold operations.Vault.convert_shares_to_assets
  split
  · rename_i h
    have h' : v.shares.val = v.assets.val := by rw [h]
    simp [h']
  · rename_i h
    have h' : v.shares.val ≠ v.assets.val := fun e => h (by scalar_tac)
    step as ⟨r, hr1, hr2⟩
    refine ⟨fun y hy => ⟨fun e => absurd e h', fun _ => hr1 y hy⟩, fun hpre => ?_⟩
    obtain ⟨hA, hle⟩ := hpre h'
    exact hr2 hA hle

@[step]
theorem remove_assets_spec (v : state.Vault) (x : U64) :
    operations.Vault.remove_assets v x ⦃ p =>
      (∀ u, p.1 = .Ok u →
        p.2.assets.val + x.val = v.assets.val ∧ p.2.shares = v.shares ∧
        p.2.shares.val ≤ p.2.assets.val) ∧
      (x.val ≤ v.assets.val → v.shares.val + x.val ≤ v.assets.val → ∃ u, p.1 = .Ok u) ⦄ := by
  unfold operations.Vault.remove_assets
  step*
  cases o with
  | none =>
    obtain ⟨w, hw⟩ := from_ok error.VaultError.MathOverflow
    simp [core.result.Result.Insts.CoreOpsTry.branch,
      core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual, hw]
    intro h; scalar_tac
  | some z =>
    simp only at o_post
    simp only [core.option.Option.ok_or_some, core.result.Result.Insts.CoreOpsTry.branch, bind_ok]
    step as ⟨b, hb⟩
    split
    · rename_i hbt
      simp only [WP.spec_ok]
      refine ⟨fun _ _ => ⟨by scalar_tac, trivial, hb.mp hbt⟩, fun _ _ => ⟨(), trivial⟩⟩
    · rename_i hbt
      step*

@[step]
theorem ok_or_spec {T E : Type} (o : Option T) (e : E) :
    core.option.Option.ok_or o e ⦃ r =>
      match o with
      | some v => r = .Ok v
      | none => r = .Err e ⦄ := by
  cases o <;> simp

/-- `?` on a `VaultError` returns an `Err`. -/
@[step]
theorem from_residual_vault_spec (T : Type) (r : core.result.Result Never error.VaultError) :
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual T
      anchor_lang.error.Error.Insts.CoreConvertFromVaultError r ⦃ out => ∃ e, out = .Err e ⦄ := by
  cases r with
  | Ok x => cases x
  | Err e =>
    obtain ⟨w, hw⟩ := from_ok e
    simp [core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual, hw]

/-- `?` on an Anchor error returns an `Err`. -/
@[step]
theorem from_residual_same_spec (T : Type)
    (r : core.result.Result Never anchor_lang.error.Error) :
    core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual T
      (core.convert.FromSame anchor_lang.error.Error) r ⦃ out => ∃ e, out = .Err e ⦄ := by
  cases r with
  | Ok x => cases x
  | Err e =>
    simp [core.result.Result.Insts.CoreOpsTry_traitFromResidualResult.from_residual,
      core.convert.FromSame]

/-- What a successful `deposit` does to `shares` and `assets`. -/
@[step]
theorem deposit_fspec (v : state.Vault) (address : solana_program.pubkey.Pubkey) (assets : U64) :
    operations.Vault.deposit v address assets ⦃ p =>
      ∀ x, p.1 = .Ok x →
        p.2.shares.val = v.shares.val + x.val ∧ p.2.assets.val = v.assets.val + assets.val ∧
        0 < x.val ∧
        (v.shares.val = v.assets.val → x.val = assets.val) ∧
        (v.shares.val ≠ v.assets.val →
          v.assets.val ≠ 0 ∧ x.val = assets.val * v.shares.val / v.assets.val) ⦄fail := by
  unfold operations.Vault.deposit
  step as ⟨b, hb⟩
  split
  · step*
  split
  swap
  · step*
  step as ⟨r, hr1, hr2⟩
  cases r with
  | Err e => simp only [core.result.Result.Insts.CoreOpsTry.branch, bind_ok]; step* <;> simp [*]
  | Ok y =>
    obtain ⟨hy1, hy2⟩ := hr1 y rfl
    simp only [core.result.Result.Insts.CoreOpsTry.branch, bind_ok]
    split
    swap
    · step*
    rename_i hy0
    step as ⟨o, ho⟩
    cases o with
    | none => simp only [core.option.Option.ok_or_none, core.result.Result.Insts.CoreOpsTry.branch, bind_ok]; step* <;> simp [*]
    | some s1 =>
      simp only at ho
      simp only [core.option.Option.ok_or_some, core.result.Result.Insts.CoreOpsTry.branch, bind_ok]
      step as ⟨o1, ho1⟩
      cases o1 with
      | none => simp only [core.option.Option.ok_or_none, core.result.Result.Insts.CoreOpsTry.branch, bind_ok]; step* <;> simp [*]
      | some a1 =>
        simp only at ho1
        simp only [core.option.Option.ok_or_some, core.result.Result.Insts.CoreOpsTry.branch, bind_ok, fspec_ok]
        rintro x hx
        simp only [core.result.Result.Ok.injEq] at hx
        subst hx
        refine ⟨ho.2.1, ho1.2.1, by scalar_tac, hy1, hy2⟩

/-- What a successful `redeem` does to `shares` and `assets`. -/
@[step]
theorem redeem_fspec (v : state.Vault) (s : U64) :
    operations.Vault.redeem v s ⦃ p =>
      ∀ x, p.1 = .Ok x →
        p.2.shares.val + s.val = v.shares.val ∧ p.2.assets.val + x.val = v.assets.val ∧
        p.2.shares.val ≤ p.2.assets.val ∧
        (v.shares.val = v.assets.val → x.val = s.val) ∧
        (v.shares.val ≠ v.assets.val →
          v.shares.val ≠ 0 ∧ x.val = s.val * v.assets.val / v.shares.val) ⦄fail := by
  unfold operations.Vault.redeem
  step as ⟨r, hr1, hr2⟩
  cases r with
  | Err e => simp only [core.result.Result.Insts.CoreOpsTry.branch, bind_ok]; step* <;> simp [*]
  | Ok y =>
    obtain ⟨hy1, hy2⟩ := hr1 y rfl
    simp only [core.result.Result.Insts.CoreOpsTry.branch, bind_ok]
    step as ⟨o, ho⟩
    cases o with
    | none => simp only [core.option.Option.ok_or_none, core.result.Result.Insts.CoreOpsTry.branch, bind_ok]; step* <;> simp [*]
    | some s1 =>
      simp only at ho
      simp only [core.option.Option.ok_or_some, core.result.Result.Insts.CoreOpsTry.branch, bind_ok]
      step as ⟨r2, self1, hp1, hp2⟩
      cases r2 with
      | Err e => simp only [bind_ok]; step* <;> simp [*]
      | Ok u =>
        obtain ⟨h1, h2, h3⟩ := hp1 u rfl
        simp only [bind_ok, fspec_ok]
        rintro x hx
        simp only [core.result.Result.Ok.injEq] at hx
        subst hx
        refine ⟨by rw [h2]; scalar_tac, by scalar_tac, h3, hy1, hy2⟩

/-- What a successful `add_rewards` does to `shares` and `assets`. -/
@[step]
theorem add_rewards_fspec (v : state.Vault) (assets : U64) :
    operations.Vault.add_rewards v assets ⦃ p =>
      ∀ u, p.1 = .Ok u →
        p.2.shares = v.shares ∧ p.2.assets.val = v.assets.val + assets.val ∧
        0 < assets.val ⦄fail := by
  unfold operations.Vault.add_rewards
  split
  swap
  · step*
  rename_i h0
  step as ⟨o, ho⟩
  cases o with
  | none => simp only [core.option.Option.ok_or_none, core.result.Result.Insts.CoreOpsTry.branch, bind_ok]; step* <;> simp [*]
  | some a1 =>
    simp only at ho
    simp only [core.option.Option.ok_or_some, core.result.Result.Insts.CoreOpsTry.branch, bind_ok, fspec_ok]
    intro _ _
    exact ⟨trivial, ho.2.1, by scalar_tac⟩

/-- `block` leaves `shares` and `assets` unchanged. -/
@[step]
theorem block_fspec (v : state.Vault) (address : solana_program.pubkey.Pubkey) :
    operations.Vault.block v address ⦃ p =>
      p.2.shares = v.shares ∧ p.2.assets = v.assets ⦄fail := by
  unfold operations.Vault.block
  step*
  simp only [state.MAX_BLOCKED] at *
  scalar_tac

end Spec.Lemmas.Vault

