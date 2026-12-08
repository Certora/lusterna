import Extraction.Funs
import LusternaSpec
import Spec.Lemmas.Vault

/-!
Property 2, "No dilution": a successful `deposit` or `redeem` on a solvent
vault does not decrease the assets per share. Used by the prove stage.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.NoDilution

@[lusterna 2 "No dilution"]
theorem deposit_no_dilution
    -- Inputs
    (v : state.Vault) (address : solana_program.pubkey.Pubkey) (assets : U64)
    -- Preconditions
    (h_solvent : v.shares.val ≤ v.assets.val) :
    -- Statement
    operations.Vault.deposit v address assets ⦃ (res, v') =>
      match res with
      | .Ok _ => v.assets.val * v'.shares.val ≤ v'.assets.val * v.shares.val
      | .Err _ => True ⦄fail := by
  refine fspec_mono (Spec.Lemmas.Vault.deposit.fspec v address assets) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok m =>
    simp at h ⊢
    obtain ⟨hs, ha, -, -, -, -, -, hm⟩ := h
    rw [hs, ha]
    -- `A * m ≤ assets * S` suffices
    have key : v.assets.val * m.val ≤ assets.val * v.shares.val := by
      rcases hm with ⟨hSA, rfl⟩ | ⟨-, -, hm⟩
      · rw [congrArg UScalar.val hSA, Nat.mul_comm]
      · rw [hm, Nat.mul_comm]
        exact Nat.div_mul_le_self _ _
    nlinarith

@[lusterna 2 "No dilution"]
theorem redeem_no_dilution
    -- Inputs
    (v : state.Vault) (shares : U64)
    -- Preconditions
    (h_solvent : v.shares.val ≤ v.assets.val) :
    -- Statement
    operations.Vault.redeem v shares ⦃ (res, v') =>
      match res with
      | .Ok _ => v.assets.val * v'.shares.val ≤ v'.assets.val * v.shares.val
      | .Err _ => True ⦄fail := by
  refine fspec_mono (Spec.Lemmas.Vault.redeem.fspec v shares) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok p =>
    simp at h ⊢
    obtain ⟨hs, ha, -, -, -, -, hp⟩ := h
    -- `p * S ≤ shares * A` suffices
    have key : p.val * v.shares.val ≤ shares.val * v.assets.val := by
      rcases hp with ⟨hSA, rfl⟩ | ⟨-, -, hp⟩
      · rw [congrArg UScalar.val hSA]
      · rw [hp]
        exact Nat.div_mul_le_self _ _
    have h1 : v.assets.val * v'.shares.val + v.assets.val * shares.val =
        v.assets.val * v.shares.val := by rw [← Nat.mul_add, hs]
    have h2 : v'.assets.val * v.shares.val + p.val * v.shares.val =
        v.assets.val * v.shares.val := by rw [← Nat.add_mul, ha]
    nlinarith

end Spec.NoDilution
