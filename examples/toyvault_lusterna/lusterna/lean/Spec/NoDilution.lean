import Extraction.Funs
import LusternaSpec
import Spec.VaultSolvent
import Spec.Lemmas.Operations

/-!
# No dilution (property 2)

If `deposit` or `redeem` succeeds on a solvent vault, the assets per share do
not decrease. Uses `Solvent` from `Spec/VaultSolvent.lean`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.VaultSolvent Spec.Lemmas

namespace Spec.NoDilution

@[lusterna 2 "No dilution"]
theorem deposit_no_dilution
    -- Inputs
    (v : state.Vault) (address : solana_program.pubkey.Pubkey) (assets : U64)
    -- Preconditions
    (h_solvent : Solvent v) :
    -- Statement
    operations.Vault.deposit v address assets ⦃ (res, v') =>
      match res with
      | .Ok _ => v.assets.val * v'.shares.val ≤ v'.assets.val * v.shares.val
      | .Err _ => True ⦄fail := by
  apply fspec_mono (deposit.fspec v address assets)
  rintro ⟨res, v'⟩ h
  cases res with
  | Ok m =>
    obtain ⟨-, -, -, hm, hs, ha, -⟩ := h
    show v.assets.val * v'.shares.val ≤ v'.assets.val * v.shares.val
    rw [hs, ha]
    rcases hm with ⟨heq, rfl⟩ | ⟨-, hA, hq⟩
    · rw [heq]; exact le_of_eq (by ring)
    · -- `A * m ≤ a * S` because `m = a * S / A`
      have hle : v.assets.val * m.val ≤ assets.val * v.shares.val := by
        rw [hq, Nat.mul_comm]; exact Nat.div_mul_le_self _ _
      nlinarith
  | Err _ => trivial

@[lusterna 2 "No dilution"]
theorem redeem_no_dilution
    -- Inputs
    (v : state.Vault) (shares : U64)
    -- Preconditions
    (h_solvent : Solvent v) :
    -- Statement
    operations.Vault.redeem v shares ⦃ (res, v') =>
      match res with
      | .Ok _ => v.assets.val * v'.shares.val ≤ v'.assets.val * v.shares.val
      | .Err _ => True ⦄fail := by
  apply fspec_mono (redeem.fspec v shares)
  rintro ⟨res, v'⟩ h
  cases res with
  | Ok p =>
    obtain ⟨hm, hs, ha, -⟩ := h
    show v.assets.val * v'.shares.val ≤ v'.assets.val * v.shares.val
    rcases hm with ⟨heq, rfl⟩ | ⟨-, hS, hq⟩
    · have : v'.shares.val = v'.assets.val := by rw [heq] at hs; omega
      rw [this, heq]; exact le_of_eq (Nat.mul_comm _ _)
    · -- `p * S ≤ s * A` because `p = s * A / S`
      have hle : p.val * v.shares.val ≤ shares.val * v.assets.val := by
        rw [hq]; exact Nat.div_mul_le_self _ _
      have e1 : v'.shares.val = v.shares.val - shares.val := by omega
      have e2 : v'.assets.val = v.assets.val - p.val := by omega
      have hsle : shares.val ≤ v.shares.val := by omega
      have hple : p.val ≤ v.assets.val := by omega
      rw [e1, e2, Nat.mul_sub, Nat.sub_mul]
      have : v.assets.val * shares.val ≥ p.val * v.shares.val := by rw [Nat.mul_comm]; exact hle
      have : v.assets.val * v.shares.val ≥ v.assets.val * shares.val := Nat.mul_le_mul_left _ hsle
      omega
  | Err _ => trivial

end Spec.NoDilution
