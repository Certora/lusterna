import Extraction.Funs
import LusternaSpec
import Spec.Lemmas.Vault

/-!
# No dilution

Property 2: a successful `deposit` or `redeem` on a solvent vault does not
lower the assets per share. One theorem per function. The proof stage proves
these theorems.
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
  step as ⟨res, v', h1⟩
  cases res with
  | Ok x =>
    obtain ⟨hs, ha, -, he, hne⟩ := h1 x rfl
    -- `A * x ≤ assets * S`
    have hx : v.assets.val * x.val ≤ assets.val * v.shares.val := by
      by_cases h : v.shares.val = v.assets.val
      · rw [he h, h, Nat.mul_comm]
      · obtain ⟨hA, hx⟩ := hne h
        rw [hx]
        exact Nat.mul_div_le _ _
    rw [hs, ha, Nat.mul_add, Nat.add_mul, Nat.mul_comm v.assets.val v.shares.val]
    omega
  | Err _ => trivial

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
  step as ⟨res, v', h1⟩
  cases res with
  | Ok x =>
    obtain ⟨hs, ha, -, he, hne⟩ := h1 x rfl
    -- `x * S ≤ shares * A`
    have hx : x.val * v.shares.val ≤ shares.val * v.assets.val := by
      by_cases h : v.shares.val = v.assets.val
      · rw [he h, h]
      · obtain ⟨hS, hx⟩ := hne h
        rw [hx]
        exact Nat.div_mul_le_self _ _
    have e1 : v.assets.val * v.shares.val =
        v.assets.val * v'.shares.val + v.assets.val * shares.val := by
      rw [← hs, Nat.mul_add]
    have e2 : v.assets.val * v.shares.val =
        v'.assets.val * v.shares.val + x.val * v.shares.val := by
      rw [← ha, Nat.add_mul]
    rw [Nat.mul_comm v.assets.val shares.val] at e1
    omega
  | Err _ => trivial

end Spec.NoDilution
