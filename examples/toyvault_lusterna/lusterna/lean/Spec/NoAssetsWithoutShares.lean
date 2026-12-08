import Extraction.Funs
import LusternaSpec
import Spec.VaultInvariants
import Spec.Lemmas.Vault

/-!
The invariant "No assets without shares" of `state::Vault` (property 3): a base case for
`Vault::new` and an induction step for each mutating operation
(`block`, `deposit`, `redeem`, `add_rewards`, `slash`).
Used by the prove stage.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.VaultInvariants

namespace Spec.NoAssetsWithoutShares

@[lusterna 3 "No assets without shares"]
theorem new_establishes
    -- Inputs
    (admin : solana_program.pubkey.Pubkey) :
    -- Statement
    operations.Vault.new admin ⦃ v => NoAssetsWithoutShares v ⦄fail := by
  unfold operations.Vault.new
  step*
  simp [NoAssetsWithoutShares]

@[lusterna 3 "No assets without shares"]
theorem block_preserves
    -- State
    (v : state.Vault)
    -- Inputs
    (address : solana_program.pubkey.Pubkey)
    -- Induction hypothesis
    (h_inv : NoAssetsWithoutShares v) :
    -- Statement
    operations.Vault.block v address ⦃ (res, v') =>
      match res with
      | .Ok _ => NoAssetsWithoutShares v'
      | .Err _ => True ⦄fail := by
  refine fspec_mono (Spec.Lemmas.Vault.block.fspec v address) ?_
  rintro ⟨res, v'⟩ h
  cases res <;> simp_all [NoAssetsWithoutShares]

@[lusterna 3 "No assets without shares"]
theorem deposit_preserves
    -- State
    (v : state.Vault)
    -- Inputs
    (address : solana_program.pubkey.Pubkey) (assets : U64)
    -- Induction hypothesis
    (h_inv : NoAssetsWithoutShares v) :
    -- Statement
    operations.Vault.deposit v address assets ⦃ (res, v') =>
      match res with
      | .Ok _ => NoAssetsWithoutShares v'
      | .Err _ => True ⦄fail := by
  refine fspec_mono (Spec.Lemmas.Vault.deposit.fspec v address assets) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok m =>
    simp at h ⊢
    obtain ⟨hs, -, -, -, -, hm, -⟩ := h
    simp only [NoAssetsWithoutShares]
    omega

@[lusterna 3 "No assets without shares"]
theorem redeem_preserves
    -- State
    (v : state.Vault)
    -- Inputs
    (shares : U64)
    -- Induction hypothesis
    (h_inv : NoAssetsWithoutShares v) :
    -- Statement
    operations.Vault.redeem v shares ⦃ (res, v') =>
      match res with
      | .Ok _ => NoAssetsWithoutShares v'
      | .Err _ => True ⦄fail := by
  refine fspec_mono (Spec.Lemmas.Vault.redeem.fspec v shares) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok p =>
    simp at h ⊢
    obtain ⟨hs, ha, -, -, -, -, hp⟩ := h
    simp only [NoAssetsWithoutShares]
    intro h0
    rcases hp with ⟨hSA, rfl⟩ | ⟨-, hS0, hp⟩
    · have := congrArg UScalar.val hSA
      omega
    · have hsS : shares.val = v.shares.val := by omega
      rw [hsS, Nat.mul_div_cancel_left _ (Nat.pos_of_ne_zero hS0)] at hp
      omega

@[lusterna 3 "No assets without shares"]
theorem add_rewards_preserves
    -- State
    (v : state.Vault)
    -- Inputs
    (assets : U64)
    -- Induction hypothesis
    (h_inv : NoAssetsWithoutShares v) :
    -- Statement
    operations.Vault.add_rewards v assets ⦃ (res, v') =>
      match res with
      | .Ok _ => NoAssetsWithoutShares v'
      | .Err _ => True ⦄fail := by
  sorry

@[lusterna 3 "No assets without shares"]
theorem slash_preserves
    -- State
    (v : state.Vault)
    -- Inputs
    (assets : U64)
    -- Induction hypothesis
    (h_inv : NoAssetsWithoutShares v) :
    -- Statement
    operations.Vault.slash v assets ⦃ (res, v') =>
      match res with
      | .Ok _ => NoAssetsWithoutShares v'
      | .Err _ => True ⦄fail := by
  unfold operations.Vault.slash
  refine fspec_mono (Spec.Lemmas.Vault.remove_assets.fspec v assets) ?_
  rintro ⟨res, v'⟩ h
  cases res with
  | Err => trivial
  | Ok _ =>
    simp at h ⊢
    obtain ⟨ha, -, hs, -⟩ := h
    simp only [NoAssetsWithoutShares] at h_inv ⊢
    rw [hs]
    omega

end Spec.NoAssetsWithoutShares
