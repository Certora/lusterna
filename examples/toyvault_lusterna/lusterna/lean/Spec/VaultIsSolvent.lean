import Extraction.Funs
import LusternaSpec
import Spec.VaultInvariants
import Spec.Lemmas.Vault

/-!
The invariant "Vault is solvent" of `state::Vault` (property 1): a base case for
`Vault::new` and an induction step for each mutating operation
(`block`, `deposit`, `redeem`, `add_rewards`, `slash`).
Used by the prove stage.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.VaultInvariants

namespace Spec.VaultIsSolvent

@[lusterna 1 "Vault is solvent"]
theorem new_establishes
    -- Inputs
    (admin : solana_program.pubkey.Pubkey) :
    -- Statement
    operations.Vault.new admin ⦃ v => Solvent v ⦄fail := by
  unfold operations.Vault.new
  step*
  simp [Solvent]

@[lusterna 1 "Vault is solvent"]
theorem block_preserves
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
  refine fspec_mono (Spec.Lemmas.Vault.block.fspec v address) ?_
  rintro ⟨res, v'⟩ h
  cases res <;> simp_all [Solvent]

@[lusterna 1 "Vault is solvent"]
theorem deposit_preserves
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
  refine fspec_mono (Spec.Lemmas.Vault.deposit.fspec v address assets) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok m =>
    simp at h ⊢
    obtain ⟨hs, ha, -, -, -, -, -, hm⟩ := h
    simp only [Solvent] at h_inv ⊢
    rcases hm with ⟨-, rfl⟩ | ⟨-, -, hm⟩
    · omega
    · have := Spec.Lemmas.Vault.mul_div_le_self assets.val v.shares.val v.assets.val h_inv
      omega

@[lusterna 1 "Vault is solvent"]
theorem redeem_preserves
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
  refine fspec_mono (Spec.Lemmas.Vault.redeem.fspec v shares) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok p => simp at h ⊢; exact h.2.2.1

@[lusterna 1 "Vault is solvent"]
theorem add_rewards_preserves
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
  refine fspec_mono (Spec.Lemmas.Vault.add_rewards.fspec v assets) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok _ =>
    simp at h ⊢
    simp only [Solvent] at h_inv ⊢
    rw [h.1]; omega

@[lusterna 1 "Vault is solvent"]
theorem slash_preserves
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
  refine fspec_mono (Spec.Lemmas.Vault.remove_assets.fspec v assets) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok _ => simp at h ⊢; exact h.2.1

end Spec.VaultIsSolvent
