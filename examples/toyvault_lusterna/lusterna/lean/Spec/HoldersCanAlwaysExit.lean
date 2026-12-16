import Extraction.Funs
import LusternaSpec
import Spec.Lemmas.Vault

/-!
# Holders can always exit

Property 4: on a solvent vault with shares, `redeem(s)` for `0 < s <= shares`
does not fail, burns exactly `s` shares and removes exactly the returned
assets. The proof stage proves this theorem.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.HoldersCanAlwaysExit

@[lusterna 4 "Holders can always exit"]
theorem redeem_succeeds
    -- Inputs
    (v : state.Vault) (s : U64)
    -- Preconditions
    (h_solvent : v.shares.val ≤ v.assets.val)
    (h_shares : 0 < v.shares.val)
    (h_pos : 0 < s.val)
    (h_le : s.val ≤ v.shares.val) :
    -- Statement
    operations.Vault.redeem v s ⦃ (res, v') =>
      match res with
      | .Ok out =>
        v'.shares.val = v.shares.val - s.val ∧
        v'.assets.val + out.val = v.assets.val
      | .Err _ => False ⦄ := by
  -- The assets that `s` shares redeem for, and that removing them keeps the vault solvent
  have hmath : ∀ y : Nat,
      (v.shares.val = v.assets.val → y = s.val) →
      (v.shares.val ≠ v.assets.val → y = s.val * v.assets.val / v.shares.val) →
      y ≤ v.assets.val ∧ (v.shares.val - s.val) + y ≤ v.assets.val := by
    intro y he hne
    by_cases h : v.shares.val = v.assets.val
    · rw [he h]; omega
    · rw [hne h]
      obtain ⟨d, hd⟩ : ∃ d, v.assets.val = v.shares.val + d := ⟨_, (Nat.add_sub_cancel' h_solvent).symm⟩
      have hsplit : s.val * v.assets.val / v.shares.val = s.val + s.val * d / v.shares.val := by
        rw [hd, Nat.mul_add, Nat.add_comm, Nat.add_mul_div_right _ _ h_shares, Nat.add_comm]
      have hle : s.val * d / v.shares.val ≤ d := by
        apply Nat.div_le_of_le_mul
        exact Nat.mul_le_mul_right _ h_le
      rw [hsplit]
      omega
  unfold operations.Vault.redeem
  step as ⟨r, hr1, hr2⟩
  obtain ⟨y, rfl⟩ := hr2 (fun h => ⟨by omega, by
    have := (hmath (s.val * v.assets.val / v.shares.val) (fun e => absurd e h) (fun _ => rfl)).1
    scalar_tac⟩)
  obtain ⟨hy1, hy2⟩ := hr1 y rfl
  have hy : y.val ≤ v.assets.val ∧ (v.shares.val - s.val) + y.val ≤ v.assets.val :=
    hmath y.val hy1 (fun h => (hy2 h).2)
  simp only [core.result.Result.Insts.CoreOpsTry.branch, bind_ok]
  step as ⟨o, ho⟩
  cases o with
  | none => simp only at ho; omega
  | some s1 =>
    simp only at ho
    simp only [core.option.Option.ok_or_some, bind_ok]
    step as ⟨r2, v2, hp1, hp2⟩
    obtain ⟨u, rfl⟩ := hp2 hy.1 (by omega)
    obtain ⟨h1, h2, h3⟩ := hp1 u rfl
    simp only [bind_ok, WP.spec_ok]
    refine ⟨by rw [h2]; omega, by omega⟩

end Spec.HoldersCanAlwaysExit
