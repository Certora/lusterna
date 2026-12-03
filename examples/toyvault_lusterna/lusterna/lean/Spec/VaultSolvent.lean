import Extraction.Funs
import LusternaSpec
import Spec.Lemmas.Operations

/-!
# Vault is solvent (property 1)

The invariant that a vault never has more shares than assets, by induction
over the functions that create or change a `Vault`: the base case `Vault::new`
and the steps `block`, `deposit`, `redeem`, `add_rewards` and `slash`.
`Solvent` is also used by `Spec/NoDilution.lean` and `Spec/RedeemSucceeds.lean`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.Lemmas

namespace Spec.VaultSolvent

/-- A vault is solvent if it has no more shares than assets. -/
def Solvent (v : state.Vault) : Prop :=
  v.shares.val ≤ v.assets.val

@[lusterna 1 "Vault is solvent"]
theorem new_solvent
    -- Inputs
    (admin : solana_program.pubkey.Pubkey) :
    -- Statement
    operations.Vault.new admin ⦃ v => Solvent v ⦄fail := by
  unfold operations.Vault.new
  step
  simp [Solvent]

@[lusterna 1 "Vault is solvent"]
theorem block_keeps_solvent
    -- State
    (v : state.Vault)
    -- Inputs
    (address : solana_program.pubkey.Pubkey)
    -- Induction hypothesis
    (h_inv : Solvent v) :
    -- Statement
    operations.Vault.block v address ⦃ (res, v') =>
      match res with
      | .Ok _ => Solvent v'
      | .Err _ => True ⦄fail := by
  apply fspec_mono (block.fspec v address)
  rintro ⟨res, v'⟩ h
  cases res with
  | Ok _ =>
    obtain ⟨a, i, rfl, -⟩ := h
    exact h_inv
  | Err _ => trivial

@[lusterna 1 "Vault is solvent"]
theorem deposit_keeps_solvent
    -- State
    (v : state.Vault)
    -- Inputs
    (address : solana_program.pubkey.Pubkey) (assets : U64)
    -- Induction hypothesis
    (h_inv : Solvent v) :
    -- Statement
    operations.Vault.deposit v address assets ⦃ (res, v') =>
      match res with
      | .Ok _ => Solvent v'
      | .Err _ => True ⦄fail := by
  apply fspec_mono (deposit.fspec v address assets)
  rintro ⟨res, v'⟩ h
  cases res with
  | Ok m =>
    obtain ⟨-, -, -, hm, hs, ha, -⟩ := h
    show v'.shares.val ≤ v'.assets.val
    simp only [Solvent] at *
    have : m.val ≤ assets.val := by
      rcases hm with ⟨-, rfl⟩ | ⟨-, hA, hq⟩
      · exact le_refl _
      · rw [hq]
        apply Nat.div_le_of_le_mul
        rw [Nat.mul_comm]
        exact Nat.mul_le_mul_right _ h_inv
    omega
  | Err _ => trivial

@[lusterna 1 "Vault is solvent"]
theorem redeem_keeps_solvent
    -- State
    (v : state.Vault)
    -- Inputs
    (shares : U64)
    -- Induction hypothesis
    (h_inv : Solvent v) :
    -- Statement
    operations.Vault.redeem v shares ⦃ (res, v') =>
      match res with
      | .Ok _ => Solvent v'
      | .Err _ => True ⦄fail := by
  apply fspec_mono (redeem.fspec v shares)
  rintro ⟨res, v'⟩ h
  cases res with
  | Ok _ => exact h.2.2.2.1
  | Err _ => trivial

@[lusterna 1 "Vault is solvent"]
theorem add_rewards_keeps_solvent
    -- State
    (v : state.Vault)
    -- Inputs
    (assets : U64)
    -- Induction hypothesis
    (h_inv : Solvent v) :
    -- Statement
    operations.Vault.add_rewards v assets ⦃ (res, v') =>
      match res with
      | .Ok _ => Solvent v'
      | .Err _ => True ⦄fail := by
  apply fspec_mono (add_rewards.fspec v assets)
  rintro ⟨res, v'⟩ h
  cases res with
  | Ok _ =>
    obtain ⟨hs, ha⟩ := h
    show v'.shares.val ≤ v'.assets.val
    simp only [Solvent] at *
    rw [hs, ha]; omega
  | Err _ => trivial

@[lusterna 1 "Vault is solvent"]
theorem slash_keeps_solvent
    -- State
    (v : state.Vault)
    -- Inputs
    (assets : U64)
    -- Induction hypothesis
    (h_inv : Solvent v) :
    -- Statement
    operations.Vault.slash v assets ⦃ (res, v') =>
      match res with
      | .Ok _ => Solvent v'
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.slash
  apply fspec_mono (remove_assets.fspec v assets)
  rintro ⟨res, v'⟩ h
  cases res with
  | Ok _ =>
    obtain ⟨a', rfl, -, h2⟩ := h
    exact h2
  | Err _ => trivial

end Spec.VaultSolvent
