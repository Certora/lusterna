import Extraction.Funs
import LusternaSpec
import Spec.Model.Operations
import Spec.Lemmas.Operations
import Spec.BlockedCannotDepositAux

/-!
# Blocked addresses cannot deposit (property 5)

After a successful `block(address)`, `deposit` fails for `address` and for
every address that was blocked before, and `block` leaves `admin`, `shares`
and `assets` unchanged. Uses the model `Vault.isBlocked` from
`Spec/Model/Operations.lean`.
-/

open Aeneas Aeneas.Std Result Lusterna.Spec
open toyvault Spec.Lemmas Spec.BlockedCannotDepositAux

namespace Spec.BlockedCannotDeposit

@[lusterna 5 "Blocked addresses cannot deposit"]
theorem block_then_deposit_fails
    -- Inputs
    (v : state.Vault) (address a : solana_program.pubkey.Pubkey) (assets : U64)
    -- Preconditions
    (h_a : a = address ∨ v.isBlocked a = true) :
    -- Statement
    (do
      let (r, v1) ← operations.Vault.block v address
      let (d, _v2) ← operations.Vault.deposit v1 a assets
      ok (r, d)) ⦃ (r, d) =>
      match r with
      | .Ok _ =>
        (match d with
         | .Ok _ => False
         | .Err _ => True)
      | .Err _ => True ⦄fail := by
  step with block.fspec
  cases r with
  | Err e =>
    step with deposit.fspec
    simp
  | Ok u =>
    obtain ⟨arr, i, rfl, hk, hi, harr⟩ := r_post
    have hb := isBlocked_after_block v address a arr i hk hi harr h_a
    step with deposit.fspec
    cases d with
    | Ok m => exact absurd (hb.symm.trans d_post.1) (by simp)
    | Err _ => simp

@[lusterna 5 "Blocked addresses cannot deposit"]
theorem block_keeps_totals
    -- Inputs
    (v : state.Vault) (address : solana_program.pubkey.Pubkey) :
    -- Statement
    operations.Vault.block v address ⦃ (r, v') =>
      match r with
      | .Ok _ => v'.admin = v.admin ∧ v'.shares = v.shares ∧ v'.assets = v.assets
      | .Err _ => True ⦄fail := by
  apply fspec_mono (block.fspec v address)
  rintro ⟨res, v'⟩ h
  cases res with
  | Ok _ =>
    obtain ⟨a, i, rfl, -⟩ := h
    exact ⟨rfl, rfl, rfl⟩
  | Err _ => trivial

end Spec.BlockedCannotDeposit
