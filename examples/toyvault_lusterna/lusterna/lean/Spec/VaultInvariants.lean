import Extraction.Funs
import LusternaSpec
import Spec.Lemmas.Vault

/-!
# Invariants of `state::Vault`

The invariants "Vault is solvent" (property 1) and "No assets without shares"
(property 3) of `state::Vault`, each as a base case for `Vault::new` and an
induction step for every mutating operation of the vault: `block`, `deposit`,
`redeem`, `add_rewards` and `slash`. `remove_assets` is a helper, covered by
`redeem` and `slash`. The proof stage proves these theorems.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault

namespace Spec.VaultInvariants

/-- Property 1: a vault never has more shares than assets. -/
def Solvent (v : state.Vault) : Prop :=
  v.shares.val ≤ v.assets.val

/-- Property 3: a vault without shares has no assets. -/
def NoAssetsWithoutShares (v : state.Vault) : Prop :=
  v.shares.val = 0 → v.assets.val = 0

/-! ## Property 1: Vault is solvent -/

@[lusterna 1 "Vault is solvent"]
theorem new_solvent
    -- Inputs
    (admin : solana_program.pubkey.Pubkey) :
    -- Statement
    operations.Vault.new admin ⦃ v => Solvent v ⦄fail := by
  unfold operations.Vault.new
  step*
  simp [Solvent]

@[lusterna 1 "Vault is solvent"]
theorem block_solvent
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
  step as ⟨res, v', h1, h2⟩
  cases res with
  | Ok _ => simp only [Solvent] at *; rw [h1, h2]; exact h_inv
  | Err _ => trivial

@[lusterna 1 "Vault is solvent"]
theorem deposit_solvent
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
  step as ⟨res, v', h1, h2⟩
  cases res with
  | Ok x =>
    obtain ⟨hs, ha, -, he, hne⟩ := h1 x rfl
    have hx : x.val ≤ assets.val := by
      by_cases h : v.shares.val = v.assets.val
      · rw [he h]
      · obtain ⟨hA, hx⟩ := hne h
        rw [hx]
        apply Nat.div_le_of_le_mul
        rw [Nat.mul_comm v.assets.val]
        exact Nat.mul_le_mul_left _ h_inv
    simp only [Solvent] at *
    omega
  | Err _ => trivial

@[lusterna 1 "Vault is solvent"]
theorem redeem_solvent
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
  step as ⟨res, v', h1, h2⟩
  cases res with
  | Ok x => exact (h1 x rfl).2.2.1
  | Err _ => trivial

@[lusterna 1 "Vault is solvent"]
theorem add_rewards_solvent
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
  step as ⟨res, v', h1, h2⟩
  cases res with
  | Ok u =>
    obtain ⟨hs, ha, -⟩ := h1 u rfl
    simp only [Solvent] at *
    rw [hs]; omega
  | Err _ => trivial

@[lusterna 1 "Vault is solvent"]
theorem slash_solvent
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
  step as ⟨res, v', h1, h2⟩
  cases res with
  | Ok u => exact (h1 u rfl).2.2
  | Err _ => trivial

/-! ## Property 3: No assets without shares -/

@[lusterna 3 "No assets without shares"]
theorem new_no_assets_without_shares
    -- Inputs
    (admin : solana_program.pubkey.Pubkey) :
    -- Statement
    operations.Vault.new admin ⦃ v => NoAssetsWithoutShares v ⦄fail := by
  unfold operations.Vault.new
  step*
  simp [NoAssetsWithoutShares]

@[lusterna 3 "No assets without shares"]
theorem block_no_assets_without_shares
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
  step as ⟨res, v', h1, h2⟩
  cases res with
  | Ok _ => simp only [NoAssetsWithoutShares] at *; rw [h1, h2]; exact h_inv
  | Err _ => trivial

@[lusterna 3 "No assets without shares"]
theorem deposit_no_assets_without_shares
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
  step as ⟨res, v', h1, h2⟩
  cases res with
  | Ok x =>
    obtain ⟨hs, -, hx0, -, -⟩ := h1 x rfl
    simp only [NoAssetsWithoutShares]
    intro h0; omega
  | Err _ => trivial

@[lusterna 3 "No assets without shares"]
theorem redeem_no_assets_without_shares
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
  step as ⟨res, v', h1, h2⟩
  cases res with
  | Ok x =>
    obtain ⟨hs, ha, -, he, hne⟩ := h1 x rfl
    simp only [NoAssetsWithoutShares]
    intro h0
    have hS : shares.val = v.shares.val := by omega
    have hx : x.val = v.assets.val := by
      by_cases h : v.shares.val = v.assets.val
      · rw [he h, hS, h]
      · obtain ⟨hS0, hx⟩ := hne h
        rw [hx, hS, Nat.mul_div_cancel_left _ (Nat.pos_of_ne_zero hS0)]
    omega
  | Err _ => trivial

@[lusterna 3 "No assets without shares"]
theorem add_rewards_no_assets_without_shares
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
  step as ⟨res, v', h1⟩
  cases res with
  | Ok u =>
    obtain ⟨hs, ha, h0⟩ := h1 u rfl
    simp only [NoAssetsWithoutShares] at *
    intro hz
    rw [hs] at hz
    have hA := h_inv hz
    -- Remaining goal: `v'.assets = 0`, with `v'.assets = v.assets + assets`,
    -- `v.assets = 0` and `0 < assets`: false. `add_rewards` on an empty vault
    -- gives it assets without shares.
    sorry
  | Err _ => trivial

@[lusterna 3 "No assets without shares"]
theorem slash_no_assets_without_shares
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
  step as ⟨res, v', h1, h2⟩
  cases res with
  | Ok u =>
    obtain ⟨ha, hs, -⟩ := h1 u rfl
    simp only [NoAssetsWithoutShares] at *
    intro h0
    rw [hs] at h0
    have := h_inv h0
    omega
  | Err _ => trivial

end Spec.VaultInvariants
