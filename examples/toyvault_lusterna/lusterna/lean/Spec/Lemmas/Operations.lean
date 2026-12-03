import Extraction.Funs
import LusternaSpec
import Spec.Lemmas.Core
import Spec.Model.Operations

/-!
# `⦄fail` theorems about the functions of `src/math.rs` and `src/operations.rs`

What each function returns when it returns `Ok`: `mul_div_floor`, the two
conversions, `remove_assets`, `deposit`, `redeem`, `add_rewards`, `slash` and
`block`. They use no `def` of a property file and are used by the proofs of
all properties.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.Lemmas

@[step]
theorem try_from_u128.fspec (x : U128) :
    U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from x ⦃ r => match r with
      | .Ok y => y.val = x.val
      | .Err _ => True ⦄fail := by
  simp only [U64.Insts.CoreConvertTryFromU128TryFromIntError.try_from, core.num.tryFromUScalar]
  split
  · simp only [fspec_ok]
    simp_scalar
  · simp

theorem u64_mul_lt (a b : U64) : a.val * b.val < 2^128 := by
  have ha : a.val < 2^64 := by scalar_tac
  have hb : b.val < 2^64 := by scalar_tac
  calc a.val * b.val < 2^64 * 2^64 := Nat.mul_lt_mul'' ha hb
    _ = 2^128 := by norm_num

@[step]
theorem mul_div_floor.fspec (a b c : U64) :
    math.mul_div_floor a b c ⦃ r => match r with
      | .Ok q => c.val ≠ 0 ∧ q.val = a.val * b.val / c.val
      | .Err _ => True ⦄fail := by
  unfold math.mul_div_floor
  step as ⟨i, hi⟩
  step as ⟨i1, hi1⟩
  step as ⟨product, hp⟩
  step as ⟨i2, hi2⟩
  step as ⟨o, ho⟩
  have hiv : i.val = a.val := by subst hi; simp_scalar
  have hi1v : i1.val = b.val := by subst hi1; simp_scalar
  have hi2v : i2.val = c.val := by subst hi2; simp_scalar
  have hpv : product.val = a.val * b.val := by
    subst hp
    have := u64_mul_lt a b
    simp_scalar [U128.wrapping_mul_val_eq]
  cases o with
  | none => (step* <;> simp_all)
  | some z =>
    step as ⟨r, hr⟩
    subst hr
    step as ⟨cf, hcf⟩
    subst hcf
    simp only
    step as ⟨r1, hr1⟩
    cases r1 with
    | Err e => (step* <;> simp_all)
    | Ok y =>
      step as ⟨r2, hr2⟩
      subst hr2
      step as ⟨cf, hcf⟩
      subst hcf
      simp only [fspec_ok]
      simp only at ho hr1
      refine ⟨by scalar_tac, ?_⟩
      rw [hr1, ho.2.1, hpv, hi2v]

@[step]
theorem convert_assets_to_shares.fspec (v : state.Vault) (assets : U64) :
    operations.Vault.convert_assets_to_shares v assets ⦃ r => match r with
      | .Ok q => (v.shares = v.assets ∧ q = assets) ∨
          (v.shares ≠ v.assets ∧ v.assets.val ≠ 0 ∧
            q.val = assets.val * v.shares.val / v.assets.val)
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.convert_assets_to_shares
  split
  · simp_all
  · step as ⟨r, hr⟩
    cases r <;> simp_all

@[step]
theorem convert_shares_to_assets.fspec (v : state.Vault) (shares : U64) :
    operations.Vault.convert_shares_to_assets v shares ⦃ r => match r with
      | .Ok q => (v.shares = v.assets ∧ q = shares) ∨
          (v.shares ≠ v.assets ∧ v.shares.val ≠ 0 ∧
            q.val = shares.val * v.assets.val / v.shares.val)
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.convert_shares_to_assets
  split
  · simp_all
  · step as ⟨r, hr⟩
    cases r <;> simp_all

@[step]
theorem is_solvent.fspec (v : state.Vault) :
    operations.Vault.is_solvent v ⦃ b => (b = true ↔ v.shares.val ≤ v.assets.val) ⦄fail := by
  unfold operations.Vault.is_solvent
  simp only [fspec_ok, decide_eq_true_eq]
  scalar_tac

@[step]
theorem remove_assets.fspec (v : state.Vault) (assets : U64) :
    operations.Vault.remove_assets v assets ⦃ (r, v') => match r with
      | .Ok _ => ∃ a' : U64, v' = { v with assets := a' } ∧
          a'.val + assets.val = v.assets.val ∧ v.shares.val ≤ a'.val
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.remove_assets
  step as ⟨o, ho⟩
  cases o with
  | none => (step* <;> simp_all)
  | some z =>
    step as ⟨r, hr⟩
    subst hr
    step as ⟨cf, hcf⟩
    subst hcf
    simp only
    step as ⟨b, hb⟩
    split
    · simp only [fspec_ok]
      simp only at ho hb
      exact ⟨z, rfl, by scalar_tac, by simp_all⟩
    · (step* <;> simp_all)

/-- What `deposit` returns on `Ok`. -/
def DepositOk (v : state.Vault) (address : solana_program.pubkey.Pubkey) (assets : U64)
    (m : U64) (v' : state.Vault) : Prop :=
  v.isBlocked address = false ∧ 0 < assets.val ∧ 0 < m.val ∧
  ((v.shares = v.assets ∧ m = assets) ∨
    (v.shares ≠ v.assets ∧ v.assets.val ≠ 0 ∧
      m.val = assets.val * v.shares.val / v.assets.val)) ∧
  v'.shares.val = v.shares.val + m.val ∧ v'.assets.val = v.assets.val + assets.val ∧
  v'.admin = v.admin ∧ v'.blocked = v.blocked ∧ v'.num_blocked = v.num_blocked

@[step]
theorem deposit.fspec (v : state.Vault) (address : solana_program.pubkey.Pubkey) (assets : U64) :
    operations.Vault.deposit v address assets ⦃ (res, v') => match res with
      | .Ok m => DepositOk v address assets m v'
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.deposit
  step as ⟨b, hb⟩
  split
  · (step* <;> simp_all)
  · split
    · step as ⟨r, hr⟩
      cases r with
      | Err e => (step* <;> simp_all)
      | Ok m =>
        step as ⟨cf, hcf⟩
        subst hcf
        simp only
        split
        · step as ⟨o, ho⟩
          cases o with
          | none => (step* <;> simp_all)
          | some s' =>
            step as ⟨r1, hr1⟩
            subst hr1
            step as ⟨cf1, hcf1⟩
            subst hcf1
            simp only
            step as ⟨o1, ho1⟩
            cases o1 with
            | none => (step* <;> simp_all)
            | some a' =>
              step as ⟨r2, hr2⟩
              subst hr2
              step as ⟨cf2, hcf2⟩
              subst hcf2
              simp only [fspec_ok, DepositOk]
              simp only at ho ho1 hr
              refine ⟨by simp_all, by scalar_tac, by scalar_tac, hr, by scalar_tac, by scalar_tac,
                rfl, rfl, rfl⟩
        · (step* <;> simp_all)
    · (step* <;> simp_all)

/-- What `redeem` returns on `Ok`. -/
def RedeemOk (v : state.Vault) (shares : U64) (paid : U64) (v' : state.Vault) : Prop :=
  ((v.shares = v.assets ∧ paid = shares) ∨
    (v.shares ≠ v.assets ∧ v.shares.val ≠ 0 ∧
      paid.val = shares.val * v.assets.val / v.shares.val)) ∧
  v'.shares.val + shares.val = v.shares.val ∧ v'.assets.val + paid.val = v.assets.val ∧
  v'.shares.val ≤ v'.assets.val ∧
  v'.admin = v.admin ∧ v'.blocked = v.blocked ∧ v'.num_blocked = v.num_blocked

@[step]
theorem redeem.fspec (v : state.Vault) (shares : U64) :
    operations.Vault.redeem v shares ⦃ (res, v') => match res with
      | .Ok paid => RedeemOk v shares paid v'
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.redeem
  step as ⟨r, hr⟩
  cases r with
  | Err e => (step* <;> simp_all)
  | Ok p =>
    step as ⟨cf, hcf⟩
    subst hcf
    simp only
    step as ⟨o, ho⟩
    cases o with
    | none => (step* <;> simp_all)
    | some s' =>
      step as ⟨r1, hr1⟩
      subst hr1
      step as ⟨cf1, hcf1⟩
      subst hcf1
      simp only
      step
      cases r2 with
      | Err e => (step* <;> simp_all)
      | Ok u =>
        step as ⟨cf2, hcf2⟩
        subst hcf2
        simp only [fspec_ok, RedeemOk]
        simp only at ho hr r2_post
        obtain ⟨a', rfl, h1, h2⟩ := r2_post
        refine ⟨hr, by simp; scalar_tac, by simp; scalar_tac, by simp; scalar_tac, rfl, rfl, rfl⟩

@[step]
theorem add_rewards.fspec (v : state.Vault) (assets : U64) :
    operations.Vault.add_rewards v assets ⦃ (res, v') => match res with
      | .Ok _ => v'.shares = v.shares ∧ v'.assets.val = v.assets.val + assets.val
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.add_rewards
  split
  · step as ⟨o, ho⟩
    cases o with
    | none => (step* <;> simp_all)
    | some a' =>
      step as ⟨r, hr⟩
      subst hr
      step as ⟨cf, hcf⟩
      subst hcf
      simp only [fspec_ok]
      simp only at ho
      exact ⟨rfl, by scalar_tac⟩
  · (step* <;> simp_all)

theorem cast_usize_val (x : U64) :
    (UScalar.cast .Usize x).val = x.val % 2^System.Platform.numBits := by
  rw [UScalar.cast_val_eq]
  rfl

@[step]
theorem block.fspec (v : state.Vault) (address : solana_program.pubkey.Pubkey) :
    operations.Vault.block v address ⦃ (res, v') => match res with
      | .Ok _ => ∃ (a : Array solana_program.pubkey.Pubkey 8#usize) (i : U64),
          v' = { v with blocked := a, num_blocked := i } ∧
          (UScalar.cast .Usize v.num_blocked).val < 8 ∧
          (UScalar.cast .Usize i).val = (UScalar.cast .Usize v.num_blocked).val + 1 ∧
          a.val = v.blocked.val.set (UScalar.cast .Usize v.num_blocked).val address
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.block
  step as ⟨index, hindex⟩
  simp only [global_simps]
  split
  · step as ⟨a, ha⟩
    step as ⟨i, hi⟩
    simp only [fspec_ok]
    have hidx : index.val < 8 := by scalar_tac
    subst hindex
    refine ⟨a, i, rfl, hidx, ?_, by rw [ha]; simp⟩
    rw [cast_usize_val, cast_usize_val] at *
    have hiv : i.val = (v.num_blocked.val + 1) % 2^64 := by
      rw [hi, U64.wrapping_add_val_eq, UScalar.size_U64_eq]; simp
    have hb : v.num_blocked.val < 2^64 := by scalar_tac
    rw [hiv]
    have hN : 2^System.Platform.numBits = 4294967296 ∨ 2^System.Platform.numBits = 18446744073709551616 := by
      rcases System.Platform.numBits_eq with h' | h' <;> simp [h']
    generalize 2^System.Platform.numBits = N at *
    rcases hN with rfl | rfl <;> omega
  · (step* <;> simp_all)

end Spec.Lemmas
